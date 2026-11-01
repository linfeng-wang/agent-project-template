"""Smoke tests: the package imports and the entry point runs."""

import pytest

import my_project


def test_package_has_version() -> None:
    assert my_project.__version__


def test_main_accepts_config(capsys: pytest.CaptureFixture[str]) -> None:
    assert my_project.main(["--config", "configs/template.yaml"]) == 0
    assert "configs/template.yaml" in capsys.readouterr().out
