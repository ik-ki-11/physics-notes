"""Regenerate all numerical tables, with an independent forward audit."""
from pathlib import Path
import argparse
import math
from tempfile import TemporaryDirectory
import csv
import time

import study,fit,continuation,weights,blind,intervals,analyzers,shared,phase,envelope,addition,instrument,message,audit,certificate,fraction,witness


def compute(folder):
    start=time.monotonic()
    def put(name,header,rows):
        study.writer(folder)(name,header,rows)
        print(f"{time.monotonic()-start:5.1f}s  {name}",flush=True)
    p=fit.produce(put)
    continuation.produce(put,p)
    weights.produce(put)
    shared.produce(put)
    envelope.produce(put)
    blind.produce(put)
    addition.produce(put)
    instrument.produce(put)
    message.produce(put)
    fraction.produce(put)
    witness.produce(put)
    intervals.verify(put)
    analyzers.produce(put)
    phase.produce(put)
    r=audit.checks(folder)
    print(len(r),"independent numerical comparisons passed.")
    certificate.run(folder)


def compare(folder):
    def tables(path):
        return {x.name for x in path.glob("*.csv")}
    assert tables(folder)==tables(study.DATA),tables(folder)^tables(study.DATA)
    for name in sorted(tables(folder)):
        a=folder/name
        b=study.DATA/name
        if a.read_bytes()==b.read_bytes():
            continue
        with a.open(encoding="utf-8") as x,b.open(encoding="utf-8") as y:
            for i,(r,s) in enumerate(zip(csv.reader(x),csv.reader(y),strict=True),1):
                for j,(v,w) in enumerate(zip(r,s,strict=True),1):
                    if v==w:
                        continue
                    try:
                        # Nonlinear fitting may stop at slightly different
                        # final digits on different BLAS implementations.
                        fitted=name.split(".")[0] in {
                            "fit","spins","starts","profile","fixed","fixed_bins",
                            "continuation","fixed_scan","covariance","complex_fit",
                            "exchange","scan","angular","holdout"}
                        a1,b1=(3.e-5,2.e-6) if fitted else (3.e-8,1.e-8)
                        if math.isclose(float(v),float(w),rel_tol=a1,abs_tol=b1):
                            continue
                    except ValueError:
                        pass
                    raise AssertionError((name,i,j,v,w))
    print(len(tables(folder)),"tables match.")


if __name__=="__main__":
    if not __debug__:
        raise RuntimeError("Run with assertions enabled.")
    p=argparse.ArgumentParser(description=__doc__)
    g=p.add_mutually_exclusive_group()
    g.add_argument("--write",action="store_true",help="regenerate data/*.csv")
    g.add_argument("--check",action="store_true",help="compare without changing files (default)")
    args=p.parse_args()
    if args.write:
        compute(study.DATA)
    else:
        with TemporaryDirectory() as t:
            compute(Path(t))
            compare(Path(t))
