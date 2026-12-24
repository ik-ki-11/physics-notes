"""Build the English and Chinese manuscripts."""
from pathlib import Path
import argparse
import csv
import json
import os

HERE=Path(__file__).resolve().parent


def papers():
    import typst
    env={"cjk":"NOTES_CJK_SANS","serif":"NOTES_CJK_SERIF","sans":"NOTES_LATIN_SANS",
         "mono":"NOTES_MONO"}
    opt={k:os.environ[v] for k,v in env.items() if os.getenv(v)}
    for lang in ('zh','en'):
        dest=HERE/f'paper-{lang}.pdf'
        try:
            pdf,warnings=typst.compile_with_warnings(str(HERE/'paper.typ'),root=str(HERE),
                sys_inputs={'lang':lang,**opt},timestamp=0)
        except typst.TypstError as e:
            print(getattr(e,'diagnostic',str(e)))
            raise SystemExit(1) from e
        if warnings:
            print(lang,len(warnings),'warnings')
            for warn in warnings[:4]:
                print(getattr(warn,'diagnostic',str(warn)))
        dest.write_bytes(pdf)
        print(dest.name,len(pdf),'bytes')



def rows(name):
    with (HERE/"data"/(name+".csv")).open(encoding="utf-8") as stream:
        return list(csv.DictReader(stream))


def angular_data():
    from fractions import Fraction
    checks = rows("angular")
    labels = [k for k in checks[0] if k.startswith("f") and k[1:].isdigit()]
    hidden = {}
    for row in rows("stability"):
        vector = [float(Fraction(row[key])) for key in labels]
        hidden[row["tests"]+"_"+row["target"][1:]] = vector
    return {
        "labels": [k[1:] for k in labels],
        "probes": [[r["kind"] != "extra", *(labels.index(r[key])
                     for key in ("axis_2", "diagonal", "axis_1"))] for r in checks],
        "examples": hidden,
    }


def tables():
    best = next(r for r in rows("models") if r["sample"]=="all" and r["model"]=="free")
    return {
        "angular": angular_data(),
        "fit": {k:float(best[k]) for k in ("p","n","b","L")},
        "slices": [[float(r[k]) for k in ("n","p","Q","lower384","upper384")] for r in rows("slices")],
        "ranks": [[int(r[k]) for k in ("degree","columns","null_iso","null_all")] for r in rows("ranks")],
    }


def offline():
    page = HERE/"explore.html"
    start = '<script id="tables" type="application/json">'
    head,tail = page.read_text(encoding="utf-8").split(start)
    _,body = tail.split("</script>",1)
    text = json.dumps(tables(),separators=(",",":"),allow_nan=False)
    page.write_text(head+start+text+"</script>"+body,encoding="utf-8")
    print("explore.html updated")


if __name__ == "__main__":
    p = argparse.ArgumentParser()
    p.add_argument("--only",choices=["offline","papers","both"],default="both")
    task = p.parse_args().only
    if task!="papers":
        offline()
    if task!="offline":
        papers()
