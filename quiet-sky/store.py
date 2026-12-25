"""Small text interfaces for the two observers and the examiner."""
from pathlib import Path
import csv, hashlib, math
import numpy as np

HOME = Path(__file__).resolve().parent
RAW = HOME / "inputs"
TAB = HOME / "tables"


def scalar(x):
    if isinstance(x, (float, np.floating)):
        if not math.isfinite(x):
            raise ValueError(x)
        return f"{x:.13g}"
    return x


def emit(folder, name, header, rows):
    folder.mkdir(exist_ok=True, parents=True)
    fields = header.split()
    assert len(set(fields)) == len(fields)
    with (folder / (name + ".csv")).open("w", newline="", encoding="utf-8") as f:
        w = csv.writer(f, lineterminator="\n")
        w.writerow(fields)
        for row in rows:
            assert len(fields) == len(row), (name, row)
            w.writerow([scalar(x) for x in row])


def read(folder, name):
    with (folder / (name + ".csv")).open(encoding="utf-8") as f:
        return list(csv.DictReader(f))


def digest(path):
    return hashlib.sha256(path.read_bytes()).hexdigest()
