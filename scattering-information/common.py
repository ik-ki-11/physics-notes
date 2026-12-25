"""Shared file IO. All numerical work is offline."""
from pathlib import Path
import csv
import math
import numpy as np

ROOT = Path(__file__).resolve().parent
INPUTS = ROOT / "inputs"
DATA = ROOT / "data"


def read(name, folder=DATA):
    with (folder/(name+".csv")).open(newline="", encoding="utf-8") as f:
        return list(csv.DictReader(f))


def matrix(number):
    return np.loadtxt(INPUTS/f"opal{number}.csv", skiprows=1, delimiter=",")


def column(rows, name):
    return np.array([float(r[name]) for r in rows])


def pole_data():
    p = read("pole", INPUTS)
    labels = [r["name"] for r in p]
    avg = column(p, "estimate")
    err = column(p, "error")
    corr = np.eye(len(avg))
    corr[:9,:9] = matrix(31)
    return labels, avg, err[:,None]*err[None,:]*corr


def output(directory):
    directory.mkdir(parents=True, exist_ok=True)

    def scalar(v):
        if isinstance(v, (float, np.floating)):
            if not math.isfinite(v):
                raise ArithmeticError(v)
            return format(v, ".13g")
        return v

    def put(name, header, rows):
        cols = header.split()
        with (directory/(name+".csv")).open("w", newline="", encoding="utf-8") as f:
            writer = csv.writer(f, lineterminator="\n")
            writer.writerow(cols)
            lines = 0
            for row in rows:
                assert len(row)==len(cols), (name, row)
                writer.writerow(list(map(scalar, row)))
                lines += 1
        assert lines>0
        print(f"{name:22s}{lines:6d}", flush=True)
    return put
