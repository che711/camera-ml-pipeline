"""What the stand expects from the model files. The same requirements are in README.md."""

from __future__ import annotations

from pathlib import Path

INPUT_SIZE = 320  # the picture is fitted into a square, the proportions are kept
PAD_COLOR = 114
OUTPUTS = 6  # raw arrays, the boxes are built by the code of the stand and the firmware
CLASSES = {"person": 0, "car": 2, "cat": 15, "dog": 16}  # the model keeps all 80, these are checked
ESPDL_MAX_BYTES = 3_900_000  # two model slots share 7.9 MB of flash


def check_size(espdl: Path) -> None:
    """Raise ValueError if the compressed model does not fit into its slot on the board."""
    size = espdl.stat().st_size
    if size > ESPDL_MAX_BYTES:
        raise ValueError(f"{espdl.name}: {size} bytes, the slot takes at most {ESPDL_MAX_BYTES}")
