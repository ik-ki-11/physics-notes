"""Build the standalone experiment and both editions offline with Typst. All distributed figures are outlined."""
from pathlib import Path
import csv
import json
import os
import re

HERE = Path(__file__).resolve().parent


def payload():
    """Portable plot data, with no browser requests or online libraries."""
    def read(name):
        with (HERE/'data'/name).open(encoding='utf-8',newline='') as src:
            yield from csv.DictReader(src)

    def number(x):
        return float(f'{float(x):.14g}')

    def mid(x):
        # Published enclosures have the form "[midpoint +/- radius]" or a decimal.
        return number(x.strip("[]").split()[0])

    main = [[number(row[c]) for c in ('u','E','P','Eg','Pg','Ephi','Er','Ec')]
            for row in read('expansion.csv') if float(row['u'])>=1.2]
    enclosures = json.loads((HERE/'data/intervals.json').read_text())[0]
    scales = {k:mid(enclosures['amplitudes'][k]) for k in
              ('direct_X2','dust_window_X2','matched_X2')}
    zeros = [mid(x) for x in enclosures['roots_in_u']['0']]
    mass = {}
    for row in read('mass_curves.csv'):
        if float(row['u'])>=1.25:
            mass.setdefault(row['mu'],[]).append([number(row[c]) for c in ('u','w','F','field')])
    limits = {f"{mid(v['mass']):g}":[mid(v[c]) for c in ('field_w','ratio','field','geometry')]
              for v in json.loads((HERE/'data/mass_bounds.json').read_text())}
    if set(limits)!=set(mass) or len(zeros)!=2:
        raise ValueError('Inconsistent curves and certificates.')
    optical = [[number(row[c]) for c in ('z','Csky','Cmatch','gap','rms1')]
               for row in read('optics.csv')]
    from ruler import round_response
    import numpy as np
    u = np.unique(np.r_[np.geomspace(1.16,6.,241),1.25,1.5,2.,3.,4.])
    jac = round_response(np.array([.8,1.45])/u[:,None])
    gains = np.sum(abs(np.linalg.inv(jac)),axis=2)
    sensitivity = [[number(t),number(db),number(du)] for t,(du,db) in zip(u,gains)]
    return dict(main=main,zeros=zeros,scales=scales,mass=mass,limits=limits,
                optical=optical,sensitivity=sensitivity)


def interactive():
    html = HERE/'explore.html'
    tag = '<script id="values" type="application/json">'
    raw = json.dumps(payload(),separators=(',',':'),allow_nan=False)
    raw = raw.replace('<',r'\u003c')
    doc = html.read_text(encoding='utf-8')
    updated,n = re.subn(re.escape(tag)+r'.*?</script>',lambda _:tag+raw+'</script>',doc,flags=re.S)
    if n!=1:
        raise ValueError('Expected one data block.')
    if doc!=updated:
        html.write_text(updated,encoding='utf-8')
    print(html.name,len(updated.encode()),"bytes")


def papers():
    import typst
    env = {"cjk":"NOTES_CJK_SANS","serif":"NOTES_CJK_SERIF","sans":"NOTES_LATIN_SANS",
           "mono":"NOTES_MONO"}
    opt = {k:os.environ[v] for k,v in env.items() if os.getenv(v)}
    for lang in ("zh","en"):
        dest = HERE/f"paper-{lang}.pdf"
        pdf = typst.compile(str(HERE/"paper.typ"),root=str(HERE),sys_inputs={"lang":lang,**opt},
                            timestamp=0)
        dest.write_bytes(pdf)
        print(dest.name,len(pdf),"bytes")


if __name__=="__main__":
    interactive()
    papers()
