"""Run calculations in dependency order, one process per stage.

The full path requires public data and the upstream Fortran executable.
They are fetched/compiled by a separate, explicit inputs.py --build call.
A checkout comes with the result tables, so 'python reproduce.py check'
needs neither a compiler nor a network connection.
"""
from pathlib import Path
import argparse
import os
import subprocess
import sys

HERE=Path(__file__).resolve().parent
CORE=['geometry','octahedron','beam','past','hot','certify','superpose','finite','combined','diagnose','balance','thermal','inverse','design','tomography']
SKY=['standard','survey','weight','streams','mixstreams','collapse','angular','information']
RELIC=['particles','mixrelic']


def run(names,verify=False):
    env=dict(os.environ,OPENBLAS_NUM_THREADS='1',VECLIB_MAXIMUM_THREADS='1',OMP_NUM_THREADS='1',
             MKL_NUM_THREADS='1',PYTHONDONTWRITEBYTECODE='1')
    for name in names:
        cmd=[sys.executable,'-u',name+'.py']
        if name=='standard' and verify:
            cmd+=['--verify']
        if name=='checks' and verify:
            cmd+=['--external']
        print('\n---',name,'---',flush=True)
        subprocess.run(cmd,cwd=HERE,env=env,check=True)


if __name__=='__main__':
    p=argparse.ArgumentParser(description=__doc__)
    p.add_argument('mode',choices=('core','sky','relic','all','check','paper'))
    p.add_argument('--verify',action='store_true',help='also call the Cobaya likelihood (optional)')
    opt=p.parse_args()
    run({'core':CORE,'sky':SKY,'relic':RELIC,
         'all':SKY[:2]+CORE+SKY[2:]+RELIC+['checks'],
         'check':['checks'],'paper':['figures','build']}[opt.mode],opt.verify)
