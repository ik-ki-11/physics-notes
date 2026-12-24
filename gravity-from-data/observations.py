"""Read the pinned public BAO summaries. No cosmology or likelihood code is downloaded."""
from pathlib import Path
from dataclasses import dataclass
import csv
import hashlib
import os
import subprocess
import tempfile

import numpy as np

ROOT = Path(__file__).resolve().parent
OUT = ROOT / "data"
OUT.mkdir(exist_ok=True)
CACHE = Path(os.environ.get("GRAVITY_CACHE", "~/.cache/physics-notes/gravity-1")).expanduser()
COMMIT = "bb0c1c9009dc76d1391300e169e8df38fd1096db"
PREFIX = ("https://raw.githubusercontent.com/CobayaSampler/bao_data/"
          f"{COMMIT}/desi_bao_dr2/desi_gaussian_bao_ALL_GCcomb_")
DIGEST = {
    "mean": "9ac154ab583ce759c0f7eef3c978c7c70a6ead2d18774caceadf1a350a640585",
    "cov": "252a143274c8a07c78694c119617d36594f6d7965d00319ca611c6ffb886e509",
}


def sha(path):
    return hashlib.sha256(path.read_bytes()).hexdigest()


def source(kind):
    target = CACHE / f"desi-{kind}.txt"
    if not target.exists():
        if os.environ.get("GRAVITY_OFFLINE") == "1":
            raise FileNotFoundError(target)
        CACHE.mkdir(parents=True, exist_ok=True)
        with tempfile.TemporaryDirectory(dir=CACHE) as tmp:
            name = Path(tmp) / target.name
            url = PREFIX + kind + ".txt"
            subprocess.run(["curl", "--fail", "--silent", "--show-error", "--location",
                            "--proto", "=https", "--retry", "3", "--max-time", "80",
                            "--output", str(name), url], check=True)
            if sha(name) != DIGEST[kind]:
                raise ValueError("Unexpected public input. Check upstream file before use.")
            name.replace(target)
    if sha(target) != DIGEST[kind]:
        raise ValueError(f"Cache hash mismatch for {target}. Refusing to overwrite it.")
    return target


def save(name, fields, rows):
    def number(x):
        if isinstance(x, (float, np.floating)):
            if not np.isfinite(x):
                raise ValueError((name, x))
            return f"{x:.12g}"
        return str(x)
    with (OUT / name).open("w", encoding="utf-8", newline="") as f:
        w = csv.writer(f, lineterminator="\n")
        w.writerow(fields.split())
        for row in rows:
            if len(row) != len(fields.split()):
                raise ValueError((name, row))
            w.writerow([number(v) for v in row])


@dataclass
class BAO:
    z: np.ndarray
    y: np.ndarray
    kind: np.ndarray
    C: np.ndarray

    def index(self, kind):
        ii = np.flatnonzero(self.kind == kind)
        return ii[np.argsort(self.z[ii])]

    def subset(self, ii):
        return BAO(self.z[ii], self.y[ii], self.kind[ii], self.C[np.ix_(ii, ii)])


def numerical_digest(d):
    h = hashlib.sha256()
    for a in (d.z,d.y,d.C):
        h.update(np.asarray(a,dtype="<f8").tobytes())
    h.update(",".join(d.kind).encode("ascii"))
    return h.hexdigest()


def load():
    if os.environ.get("GRAVITY_TABLES","1")=="1":
        with (OUT/"readings.csv").open(encoding="utf-8") as f:
            rows = list(csv.DictReader(f))
        C = np.loadtxt(OUT/"covariance.csv",delimiter=",",skiprows=1)
        data = BAO(np.array([float(r["z"]) for r in rows]),
                   np.array([float(r["distance_over_rd"]) for r in rows]),
                   np.array([r["observable"] for r in rows]),C)
    else:
        z, y, k = np.loadtxt(source("mean"), dtype=str, unpack=True)
        C = np.loadtxt(source("cov"))
        data = BAO(z.astype(float), y.astype(float), np.char.replace(k, "_over_rs", ""), C)
    if numerical_digest(data) != "88542a5225cc65105882e36fed5b2fc2c6ab477d068ef6ab8ad78536c66bfe34":
        raise ValueError("Numerical input digest mismatch. Rebuild from the pinned source.")
    assert C.shape == (13, 13) and np.array_equal(C, C.T)
    assert np.isfinite(C).all() and np.isfinite(data.z + data.y).all()
    np.linalg.cholesky(C)
    M, H, V = map(data.index, ("DM", "DH", "DV"))
    assert len(H) == 6 and np.array_equal(data.z[H], data.z[M])
    assert len(V) == 1 and 0 < data.z[V[0]] < data.z[H[0]]
    return data


def export(data):
    save("readings.csv", "row z observable distance_over_rd sigma", [
        (i + 1, z, k, repr(float(y)), sd) for i, (z, k, y, sd) in enumerate(
            zip(data.z, data.kind, data.y, np.sqrt(np.diag(data.C))))])
    save("covariance.csv", " ".join(f"r{i + 1}" for i in range(len(data.y))), data.C)


if __name__ == "__main__":
    export(load())
    for k, digest in DIGEST.items():
        print(k, digest, PREFIX + k + ".txt")
