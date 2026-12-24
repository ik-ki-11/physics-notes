"""Generate the numerical appendix or compare it byte for byte. No network access."""
import argparse
import csv
import io
from pathlib import Path
import tempfile
import sys
import exact
import oscillators
import vertex
import spin_checks
import visibility
import design
import bootstrap
import numerical

HERE=Path(__file__).resolve().parent


def build(dest):
    dest.mkdir(exist_ok=True,parents=True)
    def put(name,header,rows):
        stream=io.StringIO()
        out=csv.writer(stream,lineterminator="\n")
        columns=header.split()
        out.writerow(columns)
        for row in rows:
            if len(columns)!=len(row):
                raise ValueError(name)
            out.writerow(row)
        (dest/(name+".csv")).write_bytes(stream.getvalue().encode("utf-8"))
        print(name,len(rows),flush=True)
    exact.produce(put)
    oscillators.produce(put)
    vertex.produce(put)
    spin_checks.produce(put)
    visibility.produce(put)
    design.produce(put)
    bootstrap.produce(put)
    numerical.produce(put)


def main():
    p=argparse.ArgumentParser(description=__doc__)
    p.add_argument("--check",action="store_true",help="use a temporary output and compare to committed CSVs")
    p.add_argument("--out",type=Path,default=HERE/"data")
    args=p.parse_args()
    if not __debug__:
        sys.exit("Run without -O. Exact checks must stay enabled.")
    if args.check:
        with tempfile.TemporaryDirectory() as tmp:
            test=Path(tmp)
            build(test)
            actual,expected=({p.name:p.read_bytes() for p in d.glob("*.csv")}
                             for d in (test,args.out))
            if actual!=expected:
                names=sorted(k for k in actual.keys()|expected.keys() if actual.get(k)!=expected.get(k))
                raise SystemExit("CSV mismatch in "+str(names))
        print("All tables match.")
    else:
        build(args.out)


if __name__=="__main__":
    main()
