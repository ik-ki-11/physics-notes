"""Recompute the study offline and compare with the archived CSV tables.

Default and --check never write to the repository. Pass --out WORKDIR to save
a new copy, or --write to refresh the bundled results after verification.
All paths to bundled inputs are relative to the source tree, not to the shell.
"""
import argparse
import csv
import math
import shutil
import tempfile
import time
from pathlib import Path
from common import DATA,INPUTS,output


def compute(dest):
    import bins, counting, couplings, design, frontier, inference, joint_spin, returning, spin, sparse
    from lineshape import Experiment
    out=output(dest)
    e=Experiment()
    f=e.response()
    bare=inference.energy(out,e,f)
    inference.high(out,e,f,bare)
    chosen=design.produce(out,e,f)
    inference.toys(out,e,f,chosen)
    spin.produce(out)
    bins.produce(out)
    couplings.produce(out)
    joint_spin.produce(out)
    counting.produce(out)
    returning.produce(out)
    frontier.produce(out)
    sparse.produce(out)


def compare(dest):
    names=lambda path:{x.name for x in path.glob("*.csv")}
    if names(dest)!=names(DATA):
        raise ValueError(sorted(names(dest)^names(DATA)))
    count=0
    # Exact fractions, labels, row sets and integers. Allow small floating
    # differences from BLAS / libm in iterative least-squares solutions.
    for name in sorted(names(dest)):
        with (dest/name).open(newline="",encoding="utf-8") as x, \
             (DATA/name).open(newline="",encoding="utf-8") as y:
            for i,(a,b) in enumerate(zip(csv.reader(x),csv.reader(y),strict=True),1):
                for j,(c,d) in enumerate(zip(a,b,strict=True),1):
                    count+=1
                    if c==d:
                        continue
                    try:
                        exact=("/" in c+d or (c.lstrip("-").isdigit() and d.lstrip("-").isdigit()))
                        if not exact and math.isclose(float(c),float(d),rel_tol=4.e-6,abs_tol=2.e-7):
                            continue
                    except ValueError:
                        pass
                    raise ValueError((name,i,j,c,d))
    print("Compared",len(names(dest)),"tables and",count,"cells.")


def main():
    if not __debug__:
        raise SystemExit("Run without -O. The checks rely on assertions.")
    t=time.perf_counter()
    ap=argparse.ArgumentParser(description=__doc__)
    g=ap.add_mutually_exclusive_group()
    g.add_argument("--check",action="store_true",help="default, recompute and compare")
    g.add_argument("--write",action="store_true",help="refresh bundled data after verification")
    g.add_argument("--out",type=Path,help="write a separate, empty output directory")
    a=ap.parse_args()
    from verify import check
    with tempfile.TemporaryDirectory() as tmp:
        folder=a.out if a.out else Path(tmp)
        if folder.exists() and any(folder.iterdir()):
            raise ValueError("Choose an empty output folder")
        compute(folder)
        check(folder)
        if a.write:
            DATA.mkdir(exist_ok=True)
            for item in sorted(folder.glob("*.csv")):
                shutil.copyfile(item,DATA/item.name)
        if not a.out:
            compare(folder)
    print("All checks passed in %.1f s."%(time.perf_counter()-t))


if __name__=="__main__":
    main()
