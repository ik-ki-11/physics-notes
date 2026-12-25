"""A reversible toy world. Only this side of the experiment knows the wiring.

Rows are independent trials. Each site carries two real amplitudes for each
of two travel directions. A local rotation followed by a permutation preserves
the sum of their squares. A port reads their sum divided by two.
"""
from dataclasses import dataclass
from math import cos, sin, pi
import json
from pathlib import Path
import numpy as np

ROOT = Path(__file__).resolve().parent
DATA = ROOT / "data"
INPUT = ROOT / "inputs"
# Position of each letter, A through L, counted in station spacings.
SECRET = (0, 7, 9, 3, 5, 11, 1, 4, 10, 6, 2, 8)
THETA = pi / 36


@dataclass(frozen=True)
class World:
    n: int = 36
    jump: int = 1
    theta: float = 0.0

    def __post_init__(self):
        assert 0 < self.jump < self.n and self.n > 2

    def tick(self, z, reverse=False):
        """Rotate then route. Inverse operations in reverse order for rewind."""
        a, b = z[..., 0, :], z[..., 1, :]
        c, s = cos(self.theta), sin(self.theta)

        def route(v, k):
            return np.stack(
                (np.roll(v[..., 0, :], k, axis=-1), np.roll(v[..., 1, :], -k, axis=-1)), axis=-2
            )

        if reverse:
            a, b = route(a, -1), route(b, -self.jump)
            return np.stack((c * a + s * b, -s * a + c * b), axis=-2)
        return np.stack((route(c * a - s * b, 1), route(s * a + c * b, self.jump)), axis=-2)

    def strike(self, ports, amplitudes):
        """Transpose of the sensor map. A unit tap has squared norm one."""
        data = np.asarray(amplitudes, float)
        z = np.zeros((*data.shape[:-1], 2, 2, self.n))
        z[..., list(ports)] = data[..., None, None, :] / 2
        return z

    @staticmethod
    def read(z, ports):
        return np.sum(z[..., list(ports)], axis=(-2, -3)) / 2

    def trace(self, z, ports, steps, stride=1):
        out = []
        for t in range(steps * stride + 1):
            if not t % stride:
                out.append(self.read(z, ports))
            if t < steps * stride:
                z = self.tick(z)
        return np.array(out)

    def echoes(self, ports, steps, stride=1):
        """Each column of R[t] is the response to one port at time zero."""
        z = self.strike(ports, np.eye(len(ports)))
        return self.trace(z, ports, steps, stride).transpose(0, 2, 1)

    def dense(self):
        """Only for the small independent audits."""
        size = 4 * self.n
        trials = np.eye(size).reshape(size, 2, 2, self.n)
        return self.tick(trials).reshape(size, size).T


def ports(order=SECRET, spacing=3):
    return [spacing * j for j in order]


def twin_state(z, jump):
    """Relabel the second species. The map need not respect co-location."""
    perm = np.arange(z.shape[-1]) * jump % z.shape[-1]
    assert len(set(perm)) == z.shape[-1]
    y = z.copy()
    y[..., 1, perm] = z[..., 1, :]
    return y


def records(folder):
    """Write all the observer gets. No coordinates, interval, laws or species."""
    folder.mkdir(parents=True, exist_ok=True)
    P = ports()
    # A separate instrument with a different clock in each run.
    for name, h, jump, theta in [
        ("amber", 1, 1, 0.0),
        ("plum", 2, 13, 0.0),
        ("jade", 3, 13, 0.0),
        ("blue", 6, 1, 0.0),
        ("copper", 3, 13, THETA),
    ]:
        r = World(36, jump, theta).echoes(P, 16, h)
        obj = {"ports": list("ABCDEFGHIJKL"), "echo": r.tolist()}
        (folder / (name + ".json")).write_text(
            json.dumps(obj, separators=(",", ":")) + chr(10), encoding="utf-8"
        )
    # The sixth run has more ports. Give each a scrambled integer label.
    n = 36
    perm = np.random.default_rng(535).permutation(n)
    r = World(n, 13).echoes(perm, 6)
    obj = {"ports": [f"P{i:02}" for i in range(n)], "echo": r.tolist()}
    (folder / "slate.json").write_text(
        json.dumps(obj, separators=(",", ":")) + chr(10), encoding="utf-8"
    )


if __name__ == "__main__":
    records(INPUT)
