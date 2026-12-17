"""Genre packs: clinical in the repository, explicit only in the operator's private overlay."""

import hashlib
import re
from importlib import resources
from pathlib import Path

import pytest

from novelist.agents.genres import GenrePack, PackError, PackLibrary
from novelist.application.routing import Role
from novelist.config import Settings
from novelist.domain.content import (
    ContentProfile,
    Dialect,
    DialogueFormat,
    Form,
    Genre,
    HeatLevel,
    Lane,
    Rating,
)

# SHA-256 of explicit words, so this file lists none. A public pack that contains one of them was
# edited with text that belongs in the private overlay.
EXPLICIT_HASHES = frozenset(
    [
        "01f426577a90376b7802c98f146d88cb369366b471725148bcbcc3c3d9d0e205",
        "08672ee28ace3b9a3d6a8e0134cd02da16d70a64e555b72763016fc781596309",
        "0db4db92a946a157da26a8c23032886b674a23278660b48097a9de1f30fc84bf",
        "0f28c4960d96647e77e7ab6d13b85bd16c7ca56f45df802cdc763a5e5c0c7863",
        "13a465fc6616da8d2afacaf00a8276aa841662820f9337de127f815ee71cc55d",
        "143c3bc4db931e30cb8621117f4b349253949a559dfb9a3b22923cbfc0bbb955",
        "1f011bf481c286f6e632bddd7743316bd59e554075140a4eaf8f0c2c9f362e84",
        "31506a8448a761a448a08aa69d9116ea8a6cb1c6b3f4244b3043051f69c9cc3c",
        "33286bdfe0886d01d06824a3b41691ab79d47d4bab1ce25a979613775fe1e0ca",
        "3a9c8669eafcdb1ad35033489d74f6d1e66a119e3f70e4aee2dd40b4c1b8bf84",
        "3debb5747f9214aacb63bd05b1aabf830b97b7692070207dabfac4549b3d74ff",
        "4ae19158348463785bb8bbe51890203f49c92b83fa89b83ce09fd0b99d9cee03",
        "4dc9418555a26aa694ef4c4b4d02137070a537d7786d4b337245a54304e7824e",
        "520e59073dde5b2bc363fa07c6aeaeeb2212a7fc8ce5d9dae987d1721f372798",
        "522788b65f01ccc096a0e2f1147aeca5f4052ddd88059f3ec367ef14ae9f2183",
        "566f532d486c947709d3d0e6b7575af8380248db66dada211d58eb00ad585297",
        "594810adcbee20bd1d6f8e4cee51efdf1a235691e9d08fe96ce944d7fde34fd6",
        "665cb762e3bc03d078dea6bd624f49ac355ed3389d977f6e320792111961421d",
        "681239e9f16b7557397dc390398751bdce922b0b51d71fbca21aacd3999136e7",
        "6ac3c336e4094835293a3fed8a4b5fedde1b5e2626d9838fed50693bba00af0e",
        "796e43a5a8cdb73b92b5f59eb50610cea3efa8ce229cd7f0557983091b2b4552",
        "85266837dfc78c80e4c34070decff906a65838cd62e452787c051711b0c52a71",
        "90043f04edc24285dfab4963dc451330e80a9e9d64ad213df9fb007d1c0eab17",
        "93a742153f5c434d99422c1183c2470f2d2476af7ba56ca7a7ac3eb623651574",
        "94a2b576a9f577e9a44f8df953328c8fe5caaa973be11c33276faaeeb6b297ce",
        "97eb78ded73bb326952cbda87640e252ffe6bd0bb900605ce4fc4cf47177aab4",
        "99e367bcad7a502f3b7b2d0fe83ee65c16d44173e9425517c74d3c4c0f20fefb",
        "9ae315a94e428a7ee3b5e48adae6541965d93b86acf10ffa1c45b93b6fe577b4",
        "a479a4c85d373b84a471c45e9b26de72ef84f20c2dd8db772e192113ae9331b4",
        "ad505b0be8a49b89273e307106fa42133cbd804456724c5e7635bd953215d92a",
        "b690cdbe59f14b3be083db03237e04051abd85c4ffe35180723e9cb45cd3a519",
        "bd09fadd5491c1ee4b805486e62599c18f352e79dfe954c1a8200662a508ec52",
        "c2c3b68b48832afd9a4dbdd474c1b6c81c8baecdb71446f9947dac72dd0fe93d",
        "c473cbafd749ba3a085d15c24c4c9e0f0a1b47cce5ba109142e60ed83a2f0531",
        "d9ed03fa03bce3bc91c653553cc1c9ba39dcd803c48c45b524d230d8c83d9e9a",
        "dcb50ee3659fb74208645f29da8bf4c11f799cec04d259eeaace642d960e83db",
        "eeecc01f7d0f4b7f2d249b2d95a1d87cd52b3d0f0b9558fbc8fa6b56467f5dd9",
        "fca7b8218c0159dd8c3eec0b8fbf7005a78f5b81958bad9fcc0c394b5e573072",
    ]
)
TOKEN = re.compile(r"[A-Za-z\u0980-\u09ff]+")
PACKS = ("erotica_en.toml", "erotica_bn.toml")
SHAPED = (Role.ARCHITECT, Role.OUTLINER, Role.PLANNER, Role.NOVELIST, Role.EDITOR)


def public_text(name: str) -> str:
    return (resources.files("novelist.agents.genres") / name).read_text(encoding="utf-8")


def explicit_words(text: str, listed: frozenset[str] = EXPLICIT_HASHES) -> list[str]:
    return [
        token
        for token in TOKEN.findall(text)
        if hashlib.sha256(token.casefold().encode()).hexdigest() in listed
    ]


@pytest.mark.parametrize("name", PACKS)
def test_public_packs_contain_no_explicit_words(name: str) -> None:
    assert len(explicit_words(public_text(name))) == 0, f"explicit words in {name}"


def test_the_scan_finds_a_word_that_is_on_the_list() -> None:
    listed = frozenset({hashlib.sha256(b"harbor").hexdigest()})
    assert explicit_words("A quiet Harbor at dusk", listed) == ["Harbor"]
    assert explicit_words("A quiet quay at dusk", listed) == []
    assert EXPLICIT_HASHES  # the real list is not empty


@pytest.mark.parametrize("name", PACKS)
def test_every_public_pack_is_complete(name: str) -> None:
    pack = GenrePack.parse(public_text(name))
    assert set(pack.roles) == {r.value for r in SHAPED}
    assert set(pack.heat) == {h.value for h in HeatLevel}
    assert set(pack.forms) == {f.value for f in Form}
    assert set(pack.dialogue) == {d.value for d in DialogueFormat}
    assert set(pack.lanes) == {lane.value for lane in Lane}
    assert pack.lexicon == [] and pack.samples == []  # those are private


def test_each_language_has_its_dialects() -> None:
    assert set(GenrePack.parse(public_text("erotica_en.toml")).dialects) == {Dialect.EN.value}
    assert set(GenrePack.parse(public_text("erotica_bn.toml")).dialects) == {
        Dialect.BN_BD.value,
        Dialect.BN_KOLKATA.value,
    }


EXPLICIT = ContentProfile(
    genre=Genre.EROTICA,
    rating=Rating.EXPLICIT,
    form=Form.SERIAL,
    lanes=frozenset({Lane.HOUSEHOLD}),
    dialect=Dialect.BN_BD,
    dialogue_format=DialogueFormat.SCRIPT,
    min_age=21,
)


def test_a_literary_novel_and_an_unshaped_role_get_nothing() -> None:
    library = PackLibrary()
    assert library.addendum(ContentProfile(), "en", Role.NOVELIST) == ""
    for role in (Role.EXTRACTOR, Role.VALIDATOR, Role.SUMMARIZER, Role.IMPACT_CHECKER):
        assert library.addendum(EXPLICIT, "bn", role) == ""


def test_allowed_lanes_are_optional_and_the_rest_are_forbidden() -> None:
    text = PackLibrary().addendum(EXPLICIT, "bn", Role.PLANNER)
    allowed, _, refused = text.partition("Themes the author did not choose")
    assert "in-laws" in allowed and "never required" in allowed
    assert "partner swapping" in refused and "in-laws" not in refused


def test_every_prose_role_hears_the_dialogue_format_and_dialect_but_planners_do_not() -> None:
    library = PackLibrary()
    for role in (Role.NOVELIST, Role.EDITOR):
        text = library.addendum(EXPLICIT, "bn", role)
        assert "name- line" in text and "Bangladeshi" in text
    planner = library.addendum(EXPLICIT, "bn", Role.PLANNER)
    assert "name- line" not in planner and "Bangladeshi" not in planner
    assert "Heat levels" in planner and "Heat levels" not in library.addendum(
        EXPLICIT, "bn", Role.ARCHITECT
    )


def test_the_minimum_age_and_the_ages_instruction_are_stated() -> None:
    library = PackLibrary()
    assert "adult of 21 or more" in library.addendum(EXPLICIT, "en", Role.NOVELIST)
    assert "State every character's age" in library.addendum(EXPLICIT, "en", Role.ARCHITECT)
    assert "State every character's age" not in library.addendum(EXPLICIT, "en", Role.PLANNER)


def test_the_form_changes_the_guidance() -> None:
    library = PackLibrary()
    one_shot = EXPLICIT.model_copy(update={"form": Form.ONE_SHOT, "lanes": frozenset()})
    assert "one episode of a serial" in library.addendum(EXPLICIT, "en", Role.OUTLINER)
    assert "complete short story" in library.addendum(one_shot, "en", Role.OUTLINER)


def write_overlay(directory: Path, name: str, text: str) -> None:
    directory.mkdir(exist_ok=True)
    (directory / name).write_text(text, encoding="utf-8")


def test_a_private_overlay_is_added_after_the_public_text_and_only_where_it_belongs(
    tmp_path: Path,
) -> None:
    write_overlay(
        tmp_path,
        "erotica_bn.toml",
        'lexicon = ["PRIVATE_WORD"]\nsamples = ["PRIVATE_SAMPLE"]\n'
        '[roles]\nnovelist = "PRIVATE_NOTE"\n[dialects]\nbn_bd = "PRIVATE_DIALECT"\n',
    )
    library = PackLibrary(tmp_path)
    novelist = library.addendum(EXPLICIT, "bn", Role.NOVELIST)
    assert novelist.index("Write in Bangla script") < novelist.index("PRIVATE_NOTE")
    assert "PRIVATE_DIALECT" in novelist and "PRIVATE_WORD" in novelist
    assert "PRIVATE_SAMPLE" in novelist and "never copy their words" in novelist
    for role in (Role.ARCHITECT, Role.OUTLINER, Role.PLANNER):
        assert "PRIVATE" not in library.addendum(EXPLICIT, role=role, language="bn")
    assert "PRIVATE" not in library.addendum(EXPLICIT, "en", Role.NOVELIST)  # another language
    assert "PRIVATE" not in PackLibrary().addendum(EXPLICIT, "bn", Role.NOVELIST)  # no overlay


def test_a_missing_overlay_directory_or_file_is_the_public_pack(tmp_path: Path) -> None:
    public = PackLibrary().addendum(EXPLICIT, "en", Role.NOVELIST)
    assert PackLibrary(tmp_path).addendum(EXPLICIT, "en", Role.NOVELIST) == public
    assert PackLibrary(tmp_path / "absent").addendum(EXPLICIT, "en", Role.NOVELIST) == public


@pytest.mark.parametrize("text", ["not toml [", "unknown_table = 1\n", "[roles]\narchitect = 3\n"])
def test_a_broken_overlay_is_an_error_that_does_not_echo_it(tmp_path: Path, text: str) -> None:
    write_overlay(tmp_path, "erotica_en.toml", text.replace("unknown_table", "SECRET_FIELD"))
    with pytest.raises(PackError) as raised:
        PackLibrary(tmp_path)
    assert (
        "SECRET_FIELD" not in str(raised.value) and raised.value.code == "config.genre_pack_invalid"
    )


def test_the_private_directory_is_a_setting_and_is_kept_out_of_git() -> None:
    assert Settings(genre_packs_dir=Path("/x")).genre_packs_dir == Path("/x")
    ignored = Path(".gitignore").read_text()
    assert "/genre-packs/" in ignored and "*.private.toml" in ignored
