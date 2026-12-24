"""Build the English and Chinese manuscripts and refresh the portable data."""
import argparse
from pathlib import Path
import csv
import json
import os
import re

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


def table(name):
    with (HERE/'data'/f'{name}.csv').open(encoding='utf-8') as stream:
        return list(csv.DictReader(stream))


def embedded():
    def field(row,key):
        return float(row[key])
    def small(v):
        return float(f'{v:.7g}')
    def sequence(v):
        return [small(z) for z in v]
    def discrete(rows,m):
        return next(r for r in rows if float(r['mass_eV'])==m and r.get('variant','primary')=='primary')
    source=json.loads((HERE/'data'/'mixture.json').read_text(encoding='utf-8'))
    sky=table('lens_points')
    growth=table('boss_points')
    out=dict(
        coeff=source['scale'],matrices=[a['matrix'] for a in source['examples']],
        probes=[field(i,'reading') for i in table('probes')],
        lens=[sequence([field(u,'ell_eff'),field(u,'data')/field(u,'cold'),
                        field(u,'sd')/field(u,'cold')]) for u in sky],
        growth=[sequence(field(u,k) for k in ('z','growth','err_growth')) for u in growth],
        models={}
    )
    thermal=table('thermal')
    for group,name,data,pred,powers,ex in [
        ('two','mixed_streams','mixed_power','mixed_points',['rel','transverse','parallel'],[19,20,21,22]),
        ('three','angular','angular_power','angular_points',['rel','along_x','along_z'],[18,19]),
        ('control','control','power_ratios','predictions',['P3_ratio'],[19,20,21,22,24,26])]:
        rows,lines,vector=table(name),table(data),table(pred)
        out['models'][group]={}
        for exp in ex:
            m=float(f'1e-{exp}')
            row=discrete(rows,m)
            values=discrete(vector,m)
            if group=='three':
                share=next(float(r['share']) for r in thermal if r['case']=='three' and
                           float(r['mass_eV'])==m and float(r['dec_eV'])==0. and r['cut']=='64')
            else:
                share=float(row.get('share',0.))
            curve=[sequence(field(r,k) for k in ['k_h',*powers]) for r in lines
                   if float(r['mass_eV'])==m and .029<=float(r['k_h'])<=16.]
            out['models'][group][str(exp)]=dict(share=small(1.e6*share),curve=curve,
                growth=sequence(field(values,f'B{i}') for i in (3,6,9)),
                lens=sequence(field(values,f'L{i+1}')/field(r,'cold') for i,r in enumerate(sky)),
                stats={k:small(field(row,k)) for k in ('band','sigma8','chi3','boss9','planck9','all_ref')})
    return out


def lab():
    dest=HERE/'explore.html'
    source=dest.read_text(encoding='utf-8')
    new=json.dumps(embedded(),ensure_ascii=False,separators=(',',':'),allow_nan=False)
    assert '<' not in new
    doc,n=re.subn(r'(?<=<script id="tables" type="application/json">).*?(?=</script>)',
                  lambda _:new,source,flags=re.S)
    if n!=1:
        raise ValueError('Expected one embedded data block')
    dest.write_text(doc,encoding='utf-8')
    print(dest.name,len(new),'embedded data bytes')


if __name__=='__main__':
    parser=argparse.ArgumentParser(description=__doc__)
    parser.add_argument('--lab',action='store_true',help='only refresh the offline experiment data')
    parser.add_argument('--pdf',action='store_true',help='only compile the two PDFs')
    opt=parser.parse_args()
    if opt.pdf or not opt.lab:
        papers()
    if opt.lab or not opt.pdf:
        lab()
