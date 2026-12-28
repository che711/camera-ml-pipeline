import pytest

from pipeline import contract


def model(folder, size):
    path = folder / "model.espdl"
    with path.open("wb") as f:
        f.truncate(size)
    return path


def test_largest_model_fits(tmp_path):
    contract.check_size(model(tmp_path, contract.ESPDL_MAX_BYTES))


def test_too_large_model_is_refused(tmp_path):
    with pytest.raises(ValueError, match=r"model\.espdl: 3900001 bytes"):
        contract.check_size(model(tmp_path, contract.ESPDL_MAX_BYTES + 1))
