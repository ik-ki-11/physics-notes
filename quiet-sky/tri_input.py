"""Rebuild the BOSS and Patchy bispectrum summary from pinned public data.

Read only the 8196 relevant text files as streams. Nothing is extracted
or executed. Use of this second BOSS product is separate from the
power-spectrum likelihood.
"""
import numpy as np
import hashlib, tarfile, io, re, subprocess
from pathlib import Path
from store import RAW, emit, read

COMMIT = "f42142b0c36bddc96ae270457016451e0429c0d4"
URL = "https://codeload.github.com/oliverphilcox/Spectra-Without-Windows/tar.gz/" + COMMIT
PREFIX = "Spectra-Without-Windows-" + COMMIT + "/bk/data/"
TAGS = ("ngc_z1", "sgc_z1", "ngc_z3", "sgc_z3")


def build(file, folder):
    raw = {}
    values = {}
    tri = None
    with tarfile.open(file, "r|gz") as archive:
        for obj in archive:
            if not obj.isfile() or not obj.name.startswith(PREFIX):
                continue
            key = obj.name[len(PREFIX) :]
            match = re.fullmatch(
                r"(boss|patchy)/bk_(boss|patchy)(\d*)_([ns]gc_z[13])_fkp.txt", key
            )
            if match is None:
                continue
            source, alias, num, tag = match.groups()
            assert source == alias and obj.size < 20000
            index = int(num) if num else 0
            assert (source == "boss" and not num) or (
                source == "patchy" and 1 <= index <= 2048
            )
            buf = archive.extractfile(obj).read()
            raw[key] = hashlib.sha256(buf).hexdigest()
            B = np.loadtxt(io.BytesIO(buf))
            assert B.shape == (62, 6) and np.isfinite(B).all()
            if tri is None:
                tri = B[:, :3]
            assert np.array_equal(tri, B[:, :3]) and (tag, index) not in values
            values[tag, index] = B[:, 3] * 1.0e-9
    assert len(raw) == len(values) == 4 * 2049
    manifest = []
    data = dict(k=tri)
    obs = []
    for tag in TAGS:
        Y = np.array([values[tag, j] for j in range(2049)])
        data[tag + "_observed"] = Y[0]
        for k, sub in enumerate((Y[1:1025], Y[1025:])):
            data[tag + "_mean" + str(k)] = np.mean(sub, axis=0)
            data[tag + "_cov" + str(k)] = np.cov(sub, rowvar=False)
        keys = sorted(q for q in raw if q.endswith("_" + tag + "_fkp.txt"))
        text = "".join(raw[k] + "  " + k + "\n" for k in keys)
        manifest.append(
            [COMMIT, tag, len(keys), hashlib.sha256(text.encode("ascii")).hexdigest()]
        )
        obs.extend([[tag, *abc, d] for abc, d in zip(tri, Y[0])])
    emit(folder, "triangle_source", "commit tag files sha256_of_manifest", manifest)
    emit(folder, "triangles", "tag k1 k2 k3 B0_in_billions", obs)
    np.savez_compressed(folder / "triangles.npz", **data)


def verify(folder):
    for k in ("triangle_source.csv", "triangles.csv"):
        assert (folder / k).read_bytes() == (RAW / k).read_bytes()
    with np.load(folder / "triangles.npz", allow_pickle=False) as a, np.load(
        RAW / "triangles.npz", allow_pickle=False
    ) as b:
        assert sorted(a.files) == sorted(b.files)
        for k in a.files:
            np.testing.assert_allclose(a[k], b[k], rtol=3.0e-12, atol=3.0e-13)


if __name__ == "__main__":
    from tempfile import TemporaryDirectory
    import argparse

    if not __debug__:
        raise RuntimeError("Assertions required")
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--archive", type=Path, required=True)
    file = parser.parse_args().archive
    if not file.exists():
        file.parent.mkdir(parents=True, exist_ok=True)
        with TemporaryDirectory(dir=file.parent) as t:
            part = Path(t) / "new"
            subprocess.run(
                [
                    "curl",
                    "--fail",
                    "--location",
                    "--show-error",
                    "--silent",
                    "--proto",
                    "=https",
                    "--proto-redir",
                    "=https",
                    "--retry",
                    "2",
                    "--max-time",
                    "300",
                    "-o",
                    str(part),
                    URL,
                ],
                check=True,
            )
            with TemporaryDirectory() as tmp:
                build(part, Path(tmp))
                verify(Path(tmp))
            part.replace(file)
    else:
        with TemporaryDirectory() as tmp:
            build(file, Path(tmp))
            verify(Path(tmp))
    print("All 8,196 bispectrum files and compressed inputs verified.")
