"""Solve the combined blind puzzle and make a prediction.

Allowed inputs are anonymous free echoes and the measurements after two
specified controls, plus one extra odd-time exposure. We know the class
of machines (two oriented cycles, common ordered anchors), NOT the
labelling of those anchors or any hidden matching. All forecasts are made
before receiving any data with continuous rotation.
"""
import json
from pathlib import Path
import numpy as np
from listener import read, graph, loops
from switch_reader import recover


def alignments(free):
    a, b = loops(graph(free)[1])
    if len(a) != len(b):
        raise ValueError("need two equally long cycles")
    for seq in [b, b[::-1]]:
        for start in range(len(b)):
            shifted = seq[start:] + seq[:start]
            yield np.array([k for pair in zip(a, shifted) for k in pair])


def candidates(folder):
    names, free = read(folder / "plum.json")
    doc = json.loads((folder / "joint.json").read_text(encoding="utf-8"))
    k, h = doc["spacing"], doc["stride"]
    fired = np.array([int(x in doc["launch"]) for x in names])
    frame = np.rint(2 * np.array(doc["extra"])).astype(int)
    chosen = [names.index(c) for c in doc["receivers"]]
    if doc["extra_tick"] != k:
        raise ValueError("wrong time for the extra exposure")
    for order in alignments(free):
        expected = np.roll(fired[order], 1) + np.roll(fired[order], -1)
        odd = np.array_equal(expected[np.argsort(order)[chosen]], frame)
        x, y = (
            np.array(doc[key])[:, order, :, :][:, :, :, order] for key in ("exchange", "turn")
        )
        try:
            pairing = recover(x, y, k, h)
            inverse = recover(x, -y, k, h)
            if not np.array_equal(np.argsort(pairing), inverse):
                pairing = None
        except ValueError:
            pairing = None
        yield "".join(names[j] for j in order), order, pairing, odd


def predict(order, pairing, theta, length=72):
    """In each lane's own coordinates. Output shape [time, receiver, source]."""
    m = len(order)
    n = len(pairing)
    a = np.zeros((2, n, m))
    a[:, :: n // m, :] = np.eye(m)[order] / 2
    b = a.copy()
    inverse = np.argsort(pairing)
    c, s = np.cos(theta), np.sin(theta)

    def travel(z):
        return np.stack((np.roll(z[0], 1, axis=0), np.roll(z[1], -1, axis=0)))

    result = []
    for t in range(length + 1):
        y = (a[:, :: n // m] + b[:, :: n // m]).sum(axis=0) / 2
        result.append(y[np.argsort(order)])
        a, b = travel(c * a - s * b[:, pairing]), travel(s * a[:, inverse] + c * b)
    return np.array(result)


def solve(folder):
    ans = [r for r in candidates(folder) if r[2] is not None and r[3]]
    if len(ans) != 1:
        raise ValueError("no unique solution")
    return ans[0][:3]


if __name__ == "__main__":
    t = Path(__file__).parent / "inputs"
    code, order, pi = solve(t)
    print("Anchor order:", code)
    print("B partners of the A slots in this convention:", *pi)
    print("Forecast after 36 ticks with a five-degree turn at every tick.")
    print("Tap A, read A through L:", np.round(predict(order, pi, np.pi / 36)[36, :, 0], 6))
