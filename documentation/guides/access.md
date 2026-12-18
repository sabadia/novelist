# People, tokens and pairing

Novelist has no user accounts and no passwords. Access is a **token**: a secret string that starts with
`nvl_`. Whoever holds it can do what its **role** allows, on the novels it was **granted**. You make tokens
for yourself, your collaborators and your devices, and you can revoke any of them at once.

This guide is for the person who runs the server (the **owner**). What each role may do, route by route, is in
[Roles and permissions](../reference/roles.md).

## Roles

| Role | Can |
|---|---|
| `viewer` | Read: novels, outline, prose, revisions, canon, jobs and their events, and download exports that exist |
| `editor` | Everything a viewer can, and write: edit the bible, outline and prose, start, steer and cancel jobs (including making an export), read spend and settings, create novels |
| `owner` | Everything an editor can, and delete novels, change a novel's spending cap and tiers, manage tokens and the server's configuration (providers, models, limits), see the worker and the audit trail |

A token has a **role**, the most it can do, and a set of **grants**, the novels it can reach, each with a role
of its own. On a novel its power is the **lower** of its own role and the grant's. An `owner` token reaches
every novel and needs no grants. A novel a token cannot reach is answered `404`, exactly as if it did not
exist, so the existence of other people's novels is never revealed.

## The first token

The first token is made on the server itself, directly on the database, because there is nobody to ask yet:

```sh
novelist admin token create me --role owner
# with Compose:  docker compose exec api novelist admin token create me --role owner
```

```text
nvl_…        (the secret: printed once)
```

Save it. Only a SHA-256 digest is stored, so it cannot be shown again. The same command is how you recover
when no token works; it needs shell access to the server, so protect that.

## Making tokens for other people

=== "App"

    **Admin → Access → New token.** Give it a name (what it is for: "Asha's laptop"), a role, an optional
    number of days after which it stops working, and, if the server allows explicit novels, whether it
    may see and write them. The secret is shown **once** in a dialog; copy it then. The list shows each token's
    role, expiry, how many novels it reaches, and whether it is revoked. Grant novels to a token afterwards with its
    **Novels** button (the new-token and pairing forms take a name, role, expiry and the explicit-novel switch, not
    novels: an `owner` token reaches every novel, an editor or viewer needs grants). **Revoke** stops a token
    working at once and cannot be undone; it is not offered for the token you are signed in with.

=== "Command line"

    ```sh
    novelist token create "Asha (reviewer)" --role viewer --novel NOVEL_ID:viewer --expires-in-days 90
    novelist token list
    novelist token show TOKEN_ID
    novelist token grant TOKEN_ID NOVEL_ID --role editor     # reach another novel, or change how far
    novelist token ungrant TOKEN_ID NOVEL_ID
    novelist token revoke TOKEN_ID                           # at once, even for open streams
    ```

    `--novel` is repeatable and takes `NOVEL_ID` (which grants `editor`; the token's own role still caps it) or `NOVEL_ID:role`. A listing never
    shows secrets:

    ```text
    01a284c6-f8c2-7ea8-ac07-7a8407c9fe0d  owner  docs-owner
    01a284cb-32be-7936-9f37-38fd5aa006f4  viewer  Asha (reviewer)
    ```

=== "REST"

    ```sh
    curl -s -X POST $API/v1/tokens -H "Authorization: Bearer $OWNER" -H 'Content-Type: application/json' \
      -d '{"name": "Asha (reviewer)", "role": "viewer", "expires_in_days": 90,
           "grants": [{"novel_id": "NOVEL_ID", "role": "viewer"}]}'
    ```

    The answer carries the secret in `token`, once. `GET /v1/tokens`, `GET /v1/tokens/{id}`,
    `DELETE /v1/tokens/{id}`, `PUT` and `DELETE /v1/tokens/{id}/grants/{novel_id}`: see the
    [REST reference](../reference/api.md#tokens).

A revoked, expired or unknown token all get the same `401` (`auth.invalid_token`), so a stolen token's state
is not revealed either. An editor token cannot create tokens; only an owner can.

## Pairing a phone or another computer

A 47-character token is awkward to type on a phone. Make a **pairing code** and give that instead. It stands
for a token you describe now (name, role, expiry, grants); **nothing exists until the code is redeemed**.

=== "App"

    **Admin → Access → Pair a device.** Describe the token as above (name, role, expiry, explicit-novel switch; to
    include novel grants in the code, use the command line or the API instead). The app shows the code (ten letters and
    digits, like `K7M2P-9QXDT`) and a QR code that holds the server address and the code. On the other
    device, choose **Pairing code** on the sign-in screen, enter the server address and the code.
    (The QR holds a `novelist://pair?server=…&code=…` link; the app does not open such links yet, so type or
    paste the code.)

=== "Command line"

    ```sh
    novelist token pair "Asha's phone" --role editor --novel NOVEL_ID:editor
    ```

    ```text
    EJPXB-NQDG3
    ```

    On the other machine, which only needs the server address:

    ```sh
    export NOVELIST_API_URL=https://novelist.example
    novelist pair            # asks for the code with a hidden prompt, or reads it from standard input
    ```

    ```text
    saved to ~/.config/novelist/credentials.json
    ```

=== "REST"

    ```sh
    curl -s -X POST $API/v1/pairing-codes -H "Authorization: Bearer $OWNER" -H 'Content-Type: application/json' \
      -d '{"name": "Asha'"'"'s phone", "role": "editor"}'
    # {"code": "STSGP-CCXWR", "expires_at": "2026-12-17T16:27:31Z", "name": "…", "role": "editor"}

    curl -s -X POST $API/v1/pair/redeem -H 'Content-Type: application/json' -d '{"code": "STSGP-CCXWR"}'
    # a token, shown once (no token needed to redeem)
    ```

The code works **once**, within **ten minutes**, and is stored only as a digest. A wrong, used or expired code
is one and the same `401` (`pair.invalid_code`), and counts against the failed-sign-in limit of the caller's
address, so it cannot be guessed by trying. A code carries about 50 bits of randomness: do not paste it where
others can read it, and revoke the token if someone else redeemed it (`novelist token list --json` shows
`created_at`).

## Tokens for an outside LLM agent

An LLM agent such as Claude Code, Codex or Hermes can drive Novelist itself, doing the work that
Novelist's own agents do. Give it an **agent token**:

```sh
novelist token create "Claude Code" --role owner --agent
```

An agent token can do what its role allows, except start or steer Novelist's own agents or change the
models they use; those answer `403` with `auth.agent_forbidden`. A token an agent token makes is also an
agent token, and it manages agent tokens only, so it can never revoke yours. See
[ADR 0013](../adr/0013-external-agents.md).

## Explicit novels need the owner's consent

When the server allows adult fiction (`NOVELIST_ADULT_CONTENT=true`), a token still cannot see or write an
explicit novel until you allow it, per token:

```sh
novelist token adult-content TOKEN_ID            # allow;  --withdraw takes it back
```

In the app it is the switch in **Admin → Access**. Without consent an explicit novel is hidden from the token
(`404`), whatever it was granted. Details: [Adult fiction](adult-fiction.md).

## Where a client keeps its token

| Client | Where | Notes |
|---|---|---|
| Command line | `~/.config/novelist/credentials.json` (mode 600), or `NOVELIST_API_TOKEN`, or a file named by `NOVELIST_API_TOKEN_FILE` | `novelist login` writes it; it refuses a file others can read; no command takes a token as an argument |
| App (desktop, phone) | The operating system's secure storage | If that fails the app says so and keeps the token in memory for the session |
| App (browser) | Remembered only if you choose **Remember me on this device**; off by default in a browser | The stored token is only lightly protected there; leave it off on a shared computer |

`novelist logout` (or **Sign out** in the app) forgets it on that device; it does not revoke the token.
Revoke a lost device's token from **Admin → Access** or `novelist token revoke`.

## Limits that protect the server

Each caller (a token, or an address when none is sent) may make `NOVELIST_RATE_LIMIT_PER_MINUTE` requests a
minute (default 600; `0` turns it off), and an address that makes `NOVELIST_AUTH_FAILURES_PER_MINUTE` failed
sign-ins (default 30) is refused for the rest of that minute. Both answer `429` with `Retry-After`; health
checks are not counted. An owner can change the rate limit at runtime under **Admin → Limits** or with
`novelist limits set`. Counters live in the API process, so with several API processes each counts alone.

## Good practice

- Give each person and each device **its own token**, named for what it is, so you can revoke one.
- Give collaborators the lowest role they need and a **grant per novel**; use an expiry for temporary access.
- Keep owner tokens few. An owner token can read every manuscript and every setting except the provider keys
  (those are write-only).
- Treat the server's shell as the root of trust: anyone who can run `novelist admin token create` there can
  make an owner token.
- Serve the API over HTTPS if it leaves your machine: [Exposing the API](operating.md#exposing-the-api).
