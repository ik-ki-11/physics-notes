"""One entry point for computation, verification and optional document rendering."""
from pathlib import Path
import argparse
import os
import subprocess
import sys

ROOT=Path(__file__).resolve().parent


def run():
    cli=argparse.ArgumentParser(description=__doc__)
    cli.add_argument("--source",choices=["bundled","cache","fetch"],default="bundled",
                     help="Exact included numeric tables, hash-checked local files, or download if missing")
    cli.add_argument("--check",action="store_true",help="Validate the supplied results without refitting")
    cli.add_argument("--render",action="store_true",help="Include bilingual plots and PDFs")
    args=cli.parse_args()
    if not __debug__:
        raise RuntimeError("Reproduction requires a Python interpreter without -O.")
    env=os.environ.copy()
    env.update(GRAVITY_TABLES="1" if args.source=="bundled" else "0",
               GRAVITY_OFFLINE="0" if args.source=="fetch" else "1",
               PYTHONDONTWRITEBYTECODE="1",PYTHONUNBUFFERED="1",
               OPENBLAS_NUM_THREADS="1",VECLIB_MAXIMUM_THREADS="1",OMP_NUM_THREADS="1",
               MKL_NUM_THREADS="1",NUMEXPR_NUM_THREADS="1")
    def invoke(script,*rest):
        print("\n",script,*rest,flush=True)
        subprocess.run([sys.executable,str(ROOT/script),*rest],env=env,cwd=ROOT,check=True)

    if not args.check:
        for script in ("observations","order","quartets","inference","sensitivity",
                       "twins","dynamics","information","metric","directions","angular","curvature"):
            invoke(script+".py")
        invoke("build.py","--only","offline")
        if args.render:
            invoke("figures.py")
            invoke("build.py","--only","papers")
    invoke("verify.py",*(["--documents"] if args.render else []))
    print("\nAll requested checks passed.")


if __name__=="__main__":
    run()
