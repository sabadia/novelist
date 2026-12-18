"""OAuth sign-in, so the web connectors of claude.ai and ChatGPT can reach ``/mcp``.

Those chats cannot be given a token. They sign a person in with OAuth 2.1 (authorization code with
PKCE, a client that registers itself, discovery documents), and Novelist has no accounts, so the
person proves who they are with an **owner token** on a consent page and chooses what the chat may
reach. The access token the chat then gets is an ordinary short-lived Novelist **agent token**
(``ADR 0013``), so ``/mcp`` and the API need no new rule: an agent token cannot start Novelist's
own agents, however it was made.

It is off unless ``NOVELIST_PUBLIC_URL`` is set. The protocol endpoints come from the MCP SDK; this
module is the storage, the tokens and the consent step.
"""

from __future__ import annotations

import datetime as dt
import html
import secrets
from typing import Any
from urllib.parse import urlsplit

from mcp.server.auth.provider import (
    AccessToken,
    AuthorizationCode,
    AuthorizationParams,
    OAuthAuthorizationServerProvider,
    RefreshToken,
    RegistrationError,
    TokenError,
    construct_redirect_uri,
)
from mcp.server.auth.routes import (
    build_resource_metadata_url,
    create_auth_routes,
    create_protected_resource_routes,
)
from mcp.server.auth.settings import ClientRegistrationOptions, RevocationOptions
from mcp.shared.auth import OAuthClientInformationFull, OAuthToken
from pydantic import AnyHttpUrl, AnyUrl, ConfigDict, TypeAdapter
from sqlalchemy.ext.asyncio import AsyncSession, async_sessionmaker
from starlette.requests import Request
from starlette.responses import HTMLResponse, RedirectResponse, Response
from starlette.routing import Route

from novelist.adapters.db.oauth import OAuthStore
from novelist.adapters.db.repositories import SqlUnitOfWork
from novelist.domain.auth import Role, TokenRecord, digest, looks_like_a_token, new_token
from novelist.domain.ids import new_id

SCOPE = "novelist"
ACCESS_LIFETIME = dt.timedelta(hours=1)
REFRESH_LIFETIME = dt.timedelta(days=30)
REQUEST_LIFETIME = dt.timedelta(minutes=15)
TICKET_LIFETIME = dt.timedelta(minutes=10)
CODE_LIFETIME = dt.timedelta(minutes=5)
MAX_CLIENTS = 500
NAME_PREFIX = "OAuth: "
_PAGE_HEADERS = {
    "Cache-Control": "no-store",
    "Referrer-Policy": "no-referrer",
    "X-Frame-Options": "DENY",
    "Content-Security-Policy": (
        "default-src 'none'; style-src 'unsafe-inline'; frame-ancestors 'none'"
    ),
}


def _id(client: OAuthClientInformationFull) -> str:
    if client.client_id is None:
        raise TokenError("invalid_client", "the client has no id")
    return client.client_id


def _now() -> dt.datetime:
    return dt.datetime.now(dt.UTC)


class NovelistOAuth(OAuthAuthorizationServerProvider[AuthorizationCode, RefreshToken, AccessToken]):
    def __init__(self, app: Any, public_url: str) -> None:
        self._app = app
        self.public_url = public_url.rstrip("/")

    @property
    def sessions(self) -> async_sessionmaker[AsyncSession]:
        """The app's database sessions, read when needed: they exist once the app has started."""
        return self._app.state.sessions

    @property
    def store(self) -> OAuthStore:
        return OAuthStore(self.sessions)

    # --- clients ---------------------------------------------------------------------------

    async def get_client(self, client_id: str) -> OAuthClientInformationFull | None:
        info = await self.store.client(client_id)
        return None if info is None else OAuthClientInformationFull.model_validate(info)

    async def register_client(self, client_info: OAuthClientInformationFull) -> None:
        if client_info.client_id is None:
            raise RegistrationError("invalid_client_metadata", "no client id")
        if await self.store.count_clients() >= MAX_CLIENTS:
            raise RegistrationError("invalid_client_metadata", "too many clients are registered")
        await self.store.save_client(
            client_info.client_id, client_info.model_dump(mode="json", exclude_none=True)
        )

    # --- the sign-in -----------------------------------------------------------------------

    async def authorize(
        self, client: OAuthClientInformationFull, params: AuthorizationParams
    ) -> str:
        """Keep what the client asked for and send the person to the consent page."""
        request = secrets.token_urlsafe(32)
        await self.store.put(
            "request",
            request,
            client_id=_id(client),
            data={
                "redirect_uri": str(params.redirect_uri),
                "explicit": params.redirect_uri_provided_explicitly,
                "state": params.state,
                "code_challenge": params.code_challenge,
                "scopes": params.scopes or [SCOPE],
                "resource": None if params.resource is None else str(params.resource),
            },
            expires_at=_now() + REQUEST_LIFETIME,
        )
        return f"{self.public_url}/oauth/consent?request={request}"

    async def load_authorization_code(
        self, client: OAuthClientInformationFull, authorization_code: str
    ) -> AuthorizationCode | None:
        found = await self.store.peek("code", authorization_code, now=_now())
        if found is None or found[0] != _id(client):
            return None
        data = found[1]
        return AuthorizationCode(
            code=authorization_code,
            scopes=data["scopes"],
            expires_at=data["exp"],
            client_id=_id(client),
            code_challenge=data["code_challenge"],
            redirect_uri=AnyUrl(data["redirect_uri"]),
            redirect_uri_provided_explicitly=data["explicit"],
            resource=data.get("resource"),
        )

    async def exchange_authorization_code(
        self, client: OAuthClientInformationFull, authorization_code: AuthorizationCode
    ) -> OAuthToken:
        taken = await self.store.take("code", authorization_code.code, now=_now())
        if taken is None or taken[0] != _id(client):
            raise TokenError("invalid_grant", "the authorization code is not valid")
        data = taken[1]
        return await self._issue(
            client,
            novels=data["novels"],
            adult=data["adult"],
            scopes=data["scopes"],
        )

    # --- tokens ----------------------------------------------------------------------------

    async def _issue(
        self,
        client: OAuthClientInformationFull,
        *,
        novels: list[str],
        adult: bool,
        scopes: list[str],
    ) -> OAuthToken:
        """A short-lived agent token for the client, and the refresh token that makes the next."""
        now = _now()
        secret, token_digest = new_token()
        record = TokenRecord(
            id=new_id(),
            name=(NAME_PREFIX + (client.client_name or _id(client)))[:80],
            role=Role.EDITOR,
            expires_at=now + ACCESS_LIFETIME,
            grants={novel: Role.EDITOR for novel in novels},
            adult_content_at=now if adult else None,
            agent=True,
        )
        async with SqlUnitOfWork(self.sessions) as uow:
            await uow.tokens.create(record, token_digest)
            await uow.commit()
        refresh = secrets.token_urlsafe(32)
        expires = now + REFRESH_LIFETIME
        await self.store.put(
            "refresh",
            refresh,
            client_id=_id(client),
            data={
                "token_id": record.id,
                "adult": adult,
                "scopes": scopes,
                "exp": int(expires.timestamp()),
            },
            expires_at=expires,
        )
        return OAuthToken(
            access_token=secret,
            token_type="Bearer",  # noqa: S106 - the kind of token, not a secret
            expires_in=int(ACCESS_LIFETIME.total_seconds()),
            refresh_token=refresh,
            scope=" ".join(scopes),
        )

    async def load_refresh_token(
        self, client: OAuthClientInformationFull, refresh_token: str
    ) -> RefreshToken | None:
        found = await self.store.peek("refresh", refresh_token, now=_now())
        if found is None or found[0] != _id(client):
            return None
        return RefreshToken(
            token=refresh_token,
            client_id=_id(client),
            scopes=found[1]["scopes"],
            expires_at=found[1]["exp"],
        )

    async def exchange_refresh_token(
        self,
        client: OAuthClientInformationFull,
        refresh_token: RefreshToken,
        scopes: list[str],
    ) -> OAuthToken:
        """A refresh token is used once. The new access token reaches what the old one did,
        including the novels the chat created meanwhile."""
        taken = await self.store.take("refresh", refresh_token.token, now=_now())
        if taken is None or taken[0] != _id(client):
            raise TokenError("invalid_grant", "the refresh token is not valid")
        data = taken[1]
        async with SqlUnitOfWork(self.sessions) as uow:
            previous = await uow.tokens.get(data["token_id"])
            if previous is not None:
                await uow.tokens.revoke(previous.id)
            await uow.commit()
        reaches = [] if previous is None else list(previous.grants)
        return await self._issue(
            client, novels=reaches, adult=data["adult"], scopes=scopes or data["scopes"]
        )

    async def load_access_token(self, token: str) -> AccessToken | None:
        if not looks_like_a_token(token):
            return None
        async with SqlUnitOfWork(self.sessions) as uow:
            record = await uow.tokens.find(digest(token))
        if (
            record is None
            or not record.usable(_now())
            or not record.agent
            or not record.name.startswith(NAME_PREFIX)
            or record.expires_at is None
        ):
            return None
        client_id = await self.store.client_of_token(record.id)
        if client_id is None:
            return None
        return AccessToken(
            token=token,
            client_id=client_id,
            scopes=[SCOPE],
            expires_at=int(record.expires_at.timestamp()),
        )

    async def revoke_token(self, token: AccessToken | RefreshToken) -> None:
        if isinstance(token, AccessToken):
            async with SqlUnitOfWork(self.sessions) as uow:
                found = await uow.tokens.find(digest(token.token))
                if found is not None:
                    await uow.tokens.revoke(found.id)
                await uow.commit()
            return
        taken = await self.store.take("refresh", token.token, now=_now())
        if taken is not None:
            async with SqlUnitOfWork(self.sessions) as uow:
                await uow.tokens.revoke(taken[1]["token_id"])
                await uow.commit()


# --- the consent page ---------------------------------------------------------------------

_STYLE = (
    "body{font:16px/1.5 system-ui,sans-serif;max-width:34rem;margin:3rem auto;padding:0 1rem;"
    "color:#1a1a1a}h1{font-size:1.4rem}"
    "input[type=password]{width:100%;padding:.5rem;margin:.5rem 0}"
    "button{padding:.5rem 1rem;font:inherit;margin-right:.5rem}.note{color:#555;font-size:.9rem}"
    ".err{color:#a00}label{display:block;margin:.3rem 0}"
)


def _page(title: str, body: str, status: int = 200) -> HTMLResponse:
    text = (
        f"<!doctype html><html lang=en><meta charset=utf-8><meta name=viewport "
        f"content='width=device-width,initial-scale=1'><title>{html.escape(title)}</title>"
        f"<style>{_STYLE}</style><h1>{html.escape(title)}</h1>{body}</html>"
    )
    return HTMLResponse(text, status_code=status, headers=_PAGE_HEADERS)


def _host(uri: str) -> str:
    parts = urlsplit(uri)
    return parts.netloc or parts.scheme


class Consent:
    """The two pages a person sees: prove who you are, then choose what the chat may reach."""

    def __init__(self, provider: NovelistOAuth, adult_allowed: Any) -> None:
        self.provider = provider
        self.adult_allowed = adult_allowed

    async def _request(self, secret: str) -> tuple[str, dict[str, Any]] | None:
        return await self.provider.store.peek("request", secret, now=_now())

    async def _client_name(self, client_id: str) -> str:
        info = await self.provider.store.client(client_id) or {}
        return str(info.get("client_name") or "An application")

    def _sign_in(self, request: str, client_name: str, redirect: str, *, error: str = "") -> str:
        return (
            f"<p><b>{html.escape(client_name)}</b> asks to use your Novelist. It will return to "
            f"<b>{html.escape(_host(redirect))}</b>.</p>"
            "<p>It can write, edit and read novels as an agent. It can never start Novelist's own "
            "agents, change models or see your keys. To go on, show it is you with your Novelist "
            "<b>owner token</b>.</p>"
            + (f"<p class=err>{html.escape(error)}</p>" if error else "")
            + f"<form method=post action='/oauth/consent'><input type=hidden name=request "
            f"value='{html.escape(request, quote=True)}'>"
            "<label>Owner token<input type=password name=owner_token autocomplete=off required>"
            "</label><button type=submit>Continue</button></form>"
            "<p class=note>The token is checked once and not kept.</p>"
        )

    async def show(self, request: Request) -> Response:
        secret = request.query_params.get("request", "")
        found = await self._request(secret)
        if found is None:
            return _page(
                "This sign-in has expired", "<p>Start again from the application.</p>", 400
            )
        client_id, data = found
        name = await self._client_name(client_id)
        return _page("Connect to Novelist", self._sign_in(secret, name, data["redirect_uri"]))

    async def verify(self, request: Request) -> Response:
        form = await request.form()
        secret, token = str(form.get("request", "")), str(form.get("owner_token", ""))
        found = await self._request(secret)
        if found is None:
            return _page(
                "This sign-in has expired", "<p>Start again from the application.</p>", 400
            )
        client_id, data = found
        name = await self._client_name(client_id)
        record = None
        novels: list[Any] = []
        hidden: frozenset[str] = frozenset()
        if looks_like_a_token(token):
            async with SqlUnitOfWork(self.provider.sessions) as uow:
                record = await uow.tokens.find(digest(token))
                if record is not None:
                    novels = await uow.manuscript.list_novels(limit=200)
                    if record.adult_content_at is None:  # explicit novels stay out of its reach
                        hidden = frozenset(await uow.manuscript.explicit_novels())
        usable = record is not None and record.usable(_now())
        if not usable or record is None or record.role is not Role.OWNER or record.agent:
            return _page(
                "Connect to Novelist",
                self._sign_in(
                    secret, name, data["redirect_uri"], error="That is not an owner token."
                ),
                401,
            )
        ticket = secrets.token_urlsafe(32)
        await self.provider.store.put(
            "ticket",
            ticket,
            client_id=client_id,
            data={"request": secret, "owner": record.id},
            expires_at=_now() + TICKET_LIFETIME,
        )
        boxes = (
            "".join(
                f"<label><input type=checkbox name=novel value='{html.escape(n.id, quote=True)}'> "
                f"{html.escape(n.title)}</label>"
                for n in novels
                if n.id not in hidden
            )
            or "<p class=note>You have no novels yet. It can still create its own.</p>"
        )
        adult = (
            "<label><input type=checkbox name=adult value=1> Let it see and write explicit "
            "novels</label>"
            if self.adult_allowed()
            else ""
        )
        body = (
            f"<p>Allow <b>{html.escape(name)}</b> to work on:</p>"
            f"<form method=post action='/oauth/consent/approve'>"
            f"<input type=hidden name=request value='{html.escape(secret, quote=True)}'>"
            f"<input type=hidden name=ticket value='{html.escape(ticket, quote=True)}'>"
            f"{boxes}<p class=note>It can always create novels of its own and work on those.</p>"
            f"{adult}<p><button name=decision value=allow type=submit>Allow</button>"
            "<button name=decision value=deny type=submit>Cancel</button></p></form>"
        )
        return _page("What may it reach?", body)

    async def approve(self, request: Request) -> Response:
        form = await request.form()
        secret, ticket = str(form.get("request", "")), str(form.get("ticket", ""))
        now = _now()
        used = await self.provider.store.take("ticket", ticket, now=now)
        found = await self.provider.store.take("request", secret, now=now)
        if used is None or found is None or used[1]["request"] != secret or used[0] != found[0]:
            return _page(
                "This sign-in has expired", "<p>Start again from the application.</p>", 400
            )
        client_id, data = found
        redirect = data["redirect_uri"]
        state = data.get("state")
        if form.get("decision") != "allow":
            return self._redirect(
                construct_redirect_uri(redirect, error="access_denied", state=state)
            )
        chosen = [str(v) for v in form.getlist("novel")]
        async with SqlUnitOfWork(self.provider.sessions) as uow:
            owner = await uow.tokens.get(used[1]["owner"])
            allowed = (
                {n.id for n in await uow.manuscript.list_novels(only=chosen, limit=200)}
                if chosen
                else set()
            )
            hidden = frozenset(await uow.manuscript.explicit_novels())
        adult = bool(form.get("adult")) and self.adult_allowed()
        if owner is None or not owner.usable(now):
            return _page(
                "This sign-in has expired", "<p>Start again from the application.</p>", 400
            )
        if owner.adult_content_at is None:
            allowed -= hidden
            adult = False
        code = secrets.token_urlsafe(32)
        expires = now + CODE_LIFETIME
        await self.provider.store.put(
            "code",
            code,
            client_id=client_id,
            data={
                **{k: data[k] for k in ("redirect_uri", "explicit", "code_challenge", "scopes")},
                "resource": data.get("resource"),
                "novels": sorted(allowed),
                "adult": adult,
                "exp": int(expires.timestamp()),
            },
            expires_at=expires,
        )
        return self._redirect(construct_redirect_uri(redirect, code=code, state=state))

    @staticmethod
    def _redirect(url: str) -> Response:
        return RedirectResponse(url, status_code=302, headers=_PAGE_HEADERS)


def install(app: Any, public_url: str) -> str:
    """Add the sign-in to ``app``. Returns the address of the protected-resource document that a
    401 from ``/mcp`` points at."""
    provider = NovelistOAuth(app, public_url)
    consent = Consent(provider, lambda: bool(app.state.adult_content()))
    # A client compares the issuer letter for letter, so a bare host keeps no added slash.
    url = TypeAdapter(AnyHttpUrl, config=ConfigDict(url_preserve_empty_path=True)).validate_python
    issuer = url(public_url.rstrip("/"))
    resource = url(public_url.rstrip("/") + "/mcp")
    routes = [
        *create_auth_routes(
            provider,
            issuer,
            client_registration_options=ClientRegistrationOptions(
                enabled=True, valid_scopes=[SCOPE], default_scopes=[SCOPE]
            ),
            revocation_options=RevocationOptions(enabled=True),
        ),
        *create_protected_resource_routes(
            resource, [issuer], scopes_supported=[SCOPE], resource_name="Novelist"
        ),
        Route("/oauth/consent", consent.show, methods=["GET"]),
        Route("/oauth/consent", consent.verify, methods=["POST"]),
        Route("/oauth/consent/approve", consent.approve, methods=["POST"]),
    ]
    # The same document at the plain path too: ChatGPT looks there before it reads a 401's header.
    document = next(
        r for r in routes if getattr(r, "path", "").startswith("/.well-known/oauth-protected")
    )
    routes.append(
        Route(
            "/.well-known/oauth-protected-resource", document.endpoint, methods=["GET", "OPTIONS"]
        )
    )
    app.router.routes.extend(routes)
    return str(build_resource_metadata_url(resource))
