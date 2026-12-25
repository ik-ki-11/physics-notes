"""Recompute the illustrative fixed linear spectrum with CAMB.
The main fit reads the supplied numerical table and does not import CAMB.
"""
import numpy as np
from store import emit, RAW


def generate(folder):
    import camb

    h = 0.676
    omega_m = 0.31
    ob = 0.022
    par = camb.CAMBparams()
    par.set_cosmology(
        H0=100 * h,
        ombh2=ob,
        omch2=omega_m * h * h - ob,
        mnu=0.0,
        omk=0.0,
        num_massive_neutrinos=0,
        TCMB=2.7255,
        nnu=3.046,
    )
    par.InitPower.set_params(As=2.1e-9, ns=0.97)
    par.set_matter_power(redshifts=[0.0], kmax=2.0, nonlinear=False)
    par.WantCls = False
    res = camb.get_results(par)
    k, _, pk = res.get_matter_power_spectrum(minkh=0.0001, maxkh=0.8, npoints=2600)
    sig = float(res.get_sigma8()[0])
    rd = float(res.get_derived_params()["rdrag"])
    assert 140 < rd < 155 and 0.7 < sig < 1.0
    emit(folder, "shape", "k P_unit_sigma8", zip(k, pk[0] / sig**2))
    emit(
        folder,
        "template",
        "H0 om bh2 ns As nnu mnu TCMB sigma8 rd_Mpc CAMB",
        [[100 * h, omega_m, ob, 0.97, 2.1e-9, 3.046, 0, 2.7255, sig, rd, camb.__version__]],
    )
    print("sigma8", sig, "drag horizon [Mpc]", rd)


if __name__ == "__main__":
    from tempfile import TemporaryDirectory
    from pathlib import Path

    with TemporaryDirectory() as tmp:
        folder = Path(tmp)
        generate(folder)
        for k in ("shape", "template"):
            cols = (0, 1) if k == "shape" else tuple(range(10))

            def load(d):
                return np.loadtxt(d / (k + ".csv"), delimiter=",", skiprows=1, usecols=cols)

            np.testing.assert_allclose(load(folder), load(RAW), rtol=3e-5, atol=1e-12)
        print("Reference shape verified.")
