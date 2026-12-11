from build_docs import configuration_reference

from novelist.config import Settings


def test_configuration_reference_lists_every_setting() -> None:
    page = configuration_reference()
    for name in Settings.model_fields:
        assert f"`NOVELIST_{name.upper()}`" in page


def test_configuration_reference_hides_secret_defaults() -> None:
    assert "novelist:novelist" not in configuration_reference()
