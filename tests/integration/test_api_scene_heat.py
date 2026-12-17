"""A scene's planned heat over the API: read in the outline, set by an editor, cleared with null."""

# ruff: noqa: F811 (the imported fixtures are used by name)
import pytest

from tests.integration.test_api_manuscript import client, token, world  # noqa: F401

pytestmark = pytest.mark.integration


def scene_url(world) -> str:
    n, s = world["novel"]["id"], world["scene"]["id"]
    return f"/v1/novels/{n}/scenes/{s}"


async def current_version(client, world) -> str:
    return (await client.get(scene_url(world), headers=world["owner"])).headers["etag"]


async def test_a_new_scene_has_no_heat_and_the_outline_says_so(client, world) -> None:
    assert world["scene"]["heat"] is None
    outline = (
        await client.get(f"/v1/novels/{world['novel']['id']}/outline", headers=world["viewer"])
    ).json()
    assert [s["heat"] for c in outline["chapters"] for s in c["scenes"]] == [None]


async def test_a_scene_can_be_created_with_a_heat_level(client, world) -> None:
    n, chapter = world["novel"]["id"], world["chapter"]["id"]
    made = await client.post(
        f"/v1/novels/{n}/chapters/{chapter}/scenes",
        json={"brief": "Hot", "heat": 3},
        headers=world["owner"],
    )
    assert made.status_code == 201 and made.json()["heat"] == 3


async def test_an_editor_sets_and_clears_the_heat_and_a_brief_edit_leaves_it_alone(
    client, world
) -> None:
    url = scene_url(world)
    editor = world["editor"]
    set_ = await client.patch(
        url, json={"heat": 4}, headers=editor | {"If-Match": await current_version(client, world)}
    )
    assert set_.status_code == 200 and set_.json()["heat"] == 4
    brief_only = await client.patch(
        url,
        json={"brief": "A new brief"},
        headers=editor | {"If-Match": await current_version(client, world)},
    )
    assert brief_only.json()["brief"] == "A new brief" and brief_only.json()["heat"] == 4
    cleared = await client.patch(
        url,
        json={"heat": None},
        headers=editor | {"If-Match": await current_version(client, world)},
    )
    assert cleared.status_code == 200 and cleared.json()["heat"] is None
    assert cleared.json()["brief"] == "A new brief"


@pytest.mark.parametrize("heat", [-1, 5, 2.5, "hot"])
async def test_a_heat_outside_zero_to_four_is_refused(client, world, heat) -> None:
    r = await client.patch(
        scene_url(world),
        json={"heat": heat},
        headers=world["editor"] | {"If-Match": await current_version(client, world)},
    )
    assert r.status_code == 422


async def test_a_viewer_cannot_change_the_heat(client, world) -> None:
    r = await client.patch(
        scene_url(world),
        json={"heat": 2},
        headers=world["viewer"] | {"If-Match": await current_version(client, world)},
    )
    assert r.status_code == 403
