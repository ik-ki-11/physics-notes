"""Shared parameters and deterministic small tables. No observational inputs are implicit."""
import csv
import json
import os
from pathlib import Path

import numpy as np
from scipy import constants as si

HERE = Path(__file__).resolve().parent
OUT = HERE / 'data'
CACHE = Path(os.getenv('WAVE_CACHE', Path.home()/'.cache'/'physics-notes'/'matter-1')).expanduser().resolve()
# Planck 2018 VI, Table 2, TT,TE,EE+lowE (no four-point likelihood), posterior means.
H0 = 67.27
h = H0/100.
WB, WD, WNU = .02236, .1202, .0006451439
AS, NS, TAU = np.exp(3.045)*1.e-10, .9649, .0544
TCMB = 2.7255
HELIUM = .2454
MEAS_Z = np.array([.38,.51,.61])
MPC = si.parsec * 1e6
C = si.c/1000.                          # km/s
H100 = 1.e5/MPC                         # s^-1
H_EV = H100*h*si.hbar/si.eV
INV_MPC_EV = si.hbar*si.c/MPC/si.eV
RHO_H2 = 3*H100**2/(8*np.pi*si.G)      # kg/m^3
WPHOTON = 4*si.sigma*TCMB**4/si.c**3/RHO_H2
# Reference used ONLY for the original static-past universe and unit conversions.
OL_TABLE = .6834
OM = (WB+WD+WNU)/h**2
SOLAR = 1.3271244e20/si.G               # nominal solar GM divided by G
MPL_EV = np.sqrt(si.hbar*si.c/(8*np.pi*si.G))*si.c**2/si.eV


def save(name,header,rows):
    OUT.mkdir(exist_ok=True)
    fields = header.split()
    with (OUT/(name+'.csv')).open('w',newline='',encoding='utf-8') as stream:
        writer=csv.writer(stream,lineterminator='\n')
        writer.writerow(fields)
        for row in rows:
            if len(row)!=len(fields):
                raise ValueError((name,fields,row))
            cells=[]
            for val in row:
                if isinstance(val,(float,np.floating)):
                    if not np.isfinite(val):
                        raise ValueError((name,row))
                    val=f'{val:.15g}'
                cells.append(val)
            writer.writerow(cells)


def read(name):
    return np.genfromtxt(OUT/(name+'.csv'),delimiter=',',names=True,
                         dtype=None,encoding='utf-8',ndmin=1)


def dump(name,values):
    OUT.mkdir(exist_ok=True)
    raw=json.dumps(values,indent=2,allow_nan=False,sort_keys=True,
                   default=lambda x:x.tolist())+'\n'
    (OUT/(name+'.json')).write_text(raw,encoding='utf-8')


def load(name):
    return json.loads((OUT/(name+'.json')).read_text(encoding='utf-8'))
