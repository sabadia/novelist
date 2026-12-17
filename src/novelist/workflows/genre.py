"""The craft guidance a novel's genre adds to a role's instructions."""

from __future__ import annotations

from novelist.application.routing import Role
from novelist.domain.manuscript import Novel
from novelist.workflows.services import Services


def addendum(services: Services, novel: Novel, role: Role) -> str:
    """Empty for a literary novel, and for a role the guidance does not shape."""
    return services.packs.addendum(novel.content, novel.language, role)
