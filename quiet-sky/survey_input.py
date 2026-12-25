"""Reconstruct the small BOSS analysis input from the authors' public files.

Source, conventions and credit:
https://fbeutler.github.io/hub/deconv_paper.html
https://arxiv.org/pdf/2106.06324#page=31
https://github.com/fbeutler/pk_tools/blob/master/pk_tools.py
Only the release data files are read. The author's Python code is not run.
"""
from pathlib import Path
from io import StringIO
from concurrent.futures import ThreadPoolExecutor
import argparse, subprocess, os
import numpy as np
from store import emit, digest, read, RAW

BASE = "https://fbeutler.github.io/hub/"
sets = ("NGC_z1", "SGC_z1", "NGC_z3", "SGC_z3")


def names(tag):
    key = "BOSS_DR12_" + tag
    mid = key + "_V6C_1_1_1_1_1_"
    return dict(
        P="ps1D_" + key + "_COMPnbar_TSC_700_700_700_400_renorm.dat",
        W="W_" + mid + "10_200_2000_averaged_v1.matrix.gz",
        M="M_" + mid + "1200_2000.matrix.gz",
        C="C_2048_" + mid + "10_200_200_prerecon.matrix.gz",
    )


def download(cache):
    cache.mkdir(exist_ok=True, parents=True)
    ref = {r["file"]: r["sha256"] for r in read(RAW, "manifest")}

    def file(f):
        p = cache / f
        if not p.is_file():
            part = cache / (f + ".part")
            subprocess.run(
                [
                    "curl",
                    "--fail",
                    "--show-error",
                    "--silent",
                    "--location",
                    "--proto",
                    "=https",
                    "--proto-redir",
                    "=https",
                    "--retry",
                    "3",
                    "--max-time",
                    "120",
                    "--output",
                    str(part),
                    BASE + f,
                ],
                check=True,
            )
            if digest(part) != ref[f]:
                raise ValueError("Source digest changed: " + f)
            part.replace(p)
        if digest(p) != ref[f]:
            raise ValueError("Unexpected source: " + f)

    with ThreadPoolExecutor(3) as pool:
        list(pool.map(file, [f for tag in sets for f in names(tag).values()]))


def average(file):
    header, body = file.read_text(encoding="ascii").split("### header ###")[1:]
    assert "Omega_m = 0.31" in header
    values = np.loadtxt(StringIO(body))
    assert values.shape == (400, 13)
    assert np.allclose(values[:, 0], (np.arange(400) + 0.5) / 1000)
    blocks = values.reshape(40, 10, 13)
    modes = blocks[:, :, -1]
    assert np.all(modes.sum(axis=1) > 0)
    out = (blocks * modes[:, :, None]).sum(axis=1) / modes.sum(axis=1)[:, None]
    return out[:, 1], out[:, [2, 6, 10]].T, modes.sum(axis=1).astype(int)


def rebuild(cache, folder):
    manifest = []
    obs = []
    data = {}
    # k bins retained for tests in this project, [0.01,0.18).
    # Keep the entire theory side, with 400 bins in each even multipole.
    bands = np.arange(1, 18)
    selection = np.concatenate([40 * l + bands for l in [0, 2, 4]])
    for tag in sets:
        files = names(tag)
        for k, f in files.items():
            fn = cache / f
            manifest.append([tag, k, f, fn.stat().st_size, digest(fn)])
        k, p, n = average(cache / files["P"])
        M, W, C = (np.loadtxt(cache / files[x]) for x in ("M", "W", "C"))
        assert M.shape == (2000, 1200) and W.shape == (200, 2000) and C.shape == (200, 200)
        assert np.isfinite(M).all() and np.isfinite(W).all() and np.allclose(C, C.T)
        response = W[selection] @ M
        cov = C[np.ix_(selection, selection)]
        np.linalg.cholesky(cov)
        # Direct association test, using a smooth mock theory vector.
        q = np.linspace(0.0005, 0.3995, 400)
        test = np.concatenate([np.exp(-k0 * q) * np.cos(64 * q) for k0 in (5, 15, 25)])
        assert abs(response @ test - (W @ (M @ test))[selection]).max() < 2.0e-13
        for i in bands:
            obs.append(
                [
                    tag,
                    i,
                    (i + 0.5) / 100,
                    k[i],
                    n[i],
                    *p[:, i],
                    *np.sqrt(np.diag(C)[i + np.array([0, 80, 160])]),
                ]
            )
        data[tag + "_WM"] = response
        data[tag + "_cov"] = cov
        data[tag + "_P"] = p[:, bands].reshape(-1)
    emit(folder, "manifest", "cap kind file bytes sha256", manifest)
    emit(folder, "multipoles", "cap bin k k_eff modes P0 P2 P4 sigma0 sigma2 sigma4", obs)
    np.savez_compressed(folder / "survey.npz", **data)


def verify(folder):
    for name in ("manifest.csv", "multipoles.csv"):
        assert (folder / name).read_bytes() == (RAW / name).read_bytes()
    with np.load(RAW / "survey.npz", allow_pickle=False) as a, np.load(
        folder / "survey.npz", allow_pickle=False
    ) as b:
        assert sorted(a.files) == sorted(b.files)
        for key in a.files:
            np.testing.assert_allclose(a[key], b[key], rtol=1e-12, atol=1e-13)


if __name__ == "__main__":
    from tempfile import TemporaryDirectory

    if not __debug__:
        raise RuntimeError("Assertions are required.")
    p = argparse.ArgumentParser(description=__doc__)
    p.add_argument(
        "--cache", type=Path, required=True, help="Separate cache for 16 public products"
    )
    a = p.parse_args()
    download(a.cache)
    with TemporaryDirectory() as d:
        rebuild(a.cache, Path(d))
        verify(Path(d))
    print("All 16 source files and four cap response matrices verified.")
