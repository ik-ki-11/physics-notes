"""Download pinned public inputs. Data files stay in WAVE_CACHE.

Run 'python inputs.py --build' to compile the upstream Fortran program
after reviewing its sources. No automatic package manager or shell profile.
"""
import argparse
from hashlib import sha256
from pathlib import Path
import os
import shutil
import subprocess
import tarfile
import tempfile

from common import CACHE

AX='9f9a9a077c644081f804214b60456040b4681214'
BOSS='bb0c1c9009dc76d1391300e169e8df38fd1096db'
PLANCK='621f4c5db33b08f4d28527e3459a922476f49618'
FILES={
    'ax':('Ra-yne/AxiECAMB',AX,
          'e7264bccfd469ffc3f1fef935b1e7a17a05df5e091db0ccbf66083e42da23e88'),
    'bao_data':('CobayaSampler/bao_data',BOSS,
                '27601b9f8f99a1274f3f443ea01917078b366ec11eb5992e4a328f55ee474dc5'),
    'planck_supp_data_and_covmats':('CobayaSampler/planck_supp_data_and_covmats',PLANCK,
                                   '94e6a7b8a6c3f76b3b4b32bb16a4b3f5c8b59d4ed8006a23edefda26c7fea60f')
}
AXDIR=CACHE/('AxiECAMB-'+AX)
BOSSDIR=CACHE/('bao_data-'+BOSS)
PLDIR=CACHE/('planck_supp_data_and_covmats-'+PLANCK)/'lensing'/'2018'
STEM='smicadx12_Dec5_ftl_mv2_ndclpp_p_teb_consext8'
FLAGS='-O3 -fopenmp -ffpe-summary=none -fallow-argument-mismatch -ffree-line-length-none'


def unpack(name):
    repo,commit,digest=FILES[name]
    url='https://codeload.github.com/'+repo+'/tar.gz/'+commit
    dest=repo.split('/')[-1]+'-'+commit
    archive=CACHE/(name+'.tar.gz')
    CACHE.mkdir(parents=True,exist_ok=True)
    if not archive.exists():
        with tempfile.TemporaryDirectory(dir=CACHE) as tmp:
            p=Path(tmp)/'upstream.tar.gz'
            subprocess.run(['curl','--proto','=https','--retry','3','-fsSL',url,'-o',str(p)],check=True)
            if sha256(p.read_bytes()).hexdigest()!=digest:
                raise RuntimeError('Archive changed. Check the pinned revision and contents: '+url)
            p.replace(archive)
    if sha256(archive.read_bytes()).hexdigest()!=digest:
        raise RuntimeError('Unexpected archive digest: '+str(archive))
    with tarfile.open(archive,'r:gz') as source:
        for obj in source:
            if not obj.isfile() or not obj.name.startswith(dest+'/'):
                continue
            rel=obj.name[len(dest)+1:]
            if name=='bao_data' and rel not in ('sdss_DR12Consensus_final.dat',
                                                'final_consensus_covtot_dM_Hz_fsig.txt'):
                continue
            if name=='planck_supp_data_and_covmats' and not rel.startswith('lensing/2018/'+STEM):
                continue
            source.extract(obj,CACHE,filter='data')
    print('Verified',repo,commit)


def build():
    fc=os.environ.get('FC','gfortran')
    if not shutil.which(fc):
        raise RuntimeError('Install GNU Fortran or set FC to the compiler path.')
    subprocess.run(['make','-B','-j1','F90C='+fc,'FFLAGS='+FLAGS,'camb'],cwd=AXDIR,check=True)


if __name__=='__main__':
    parser=argparse.ArgumentParser(description=__doc__)
    parser.add_argument('--build',action='store_true',help='compile the pinned AxiECAMB checkout')
    args=parser.parse_args()
    for tag in FILES:
        unpack(tag)
    if args.build:
        build()
