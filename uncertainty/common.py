"""Tiny I/O helpers for four essays. The working directory is immaterial."""

import csv
from pathlib import Path

HERE = Path(__file__).resolve().parent
TABLES = HERE / "tables"


def table(folder, name, headers, rows):
    keys = headers.split()
    folder.mkdir(parents=True, exist_ok=True)
    with (folder / (name + ".csv")).open("w", encoding="utf-8", newline="") as f:
        out = csv.writer(f, lineterminator="\n")
        out.writerow(keys)
        for row in rows:
            assert len(row) == len(keys)
            out.writerow([format(x, ".12f") if isinstance(x, float) else x for x in row])


def read(name, folder=TABLES):
    with (folder / (name + ".csv")).open(encoding="utf-8", newline="") as f:
        return list(csv.DictReader(f))
