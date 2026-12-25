"""A listener with no access to the generator. Run on the anonymised JSON.

The only physical promises used for the rank test are a common orthogonal
one-frame update and orthonormal linear sensors whose transposes are the taps.
The graph uses first external transfer. No ring or spatial order is assumed.
"""
from pathlib import Path
from collections import deque
import json
import sys
import numpy as np


def read(path):
    x = json.loads(Path(path).read_text(encoding="utf-8"))
    if not {"ports", "echo"} <= x.keys():
        raise ValueError(
            "Expected a free echo log. Controlled logs have their own readers."
        )
    names = x["ports"]
    R = np.array(x["echo"], dtype=float)
    assert R.shape[1:] == (len(names), len(names))
    assert np.allclose(R[0], np.eye(len(names)))
    return names, R


def graph(R, threshold=1.0e-10):
    """Earliest nonzero transfer to another port. Use undirected support."""
    for t, a in enumerate(R[1:], 1):
        b = np.maximum(abs(a), abs(a.T)) > threshold
        np.fill_diagonal(b, False)
        if b.any():
            return t, [tuple(map(int, np.flatnonzero(row))) for row in b]
    raise ValueError("No external response in record")


def distances(G, i):
    """Distances are counts of graph edges. Unreachable ports have value -1."""
    seen = [-1] * len(G)
    seen[i] = 0
    work = deque([i])
    while work:
        u = work.popleft()
        for v in G[u]:
            if seen[v] < 0:
                seen[v] = seen[u] + 1
                work.append(v)
    return seen


def components(G):
    remaining = set(range(len(G)))
    out = []
    while remaining:
        d = distances(G, min(remaining))
        block = [i for i, a in enumerate(d) if a >= 0]
        remaining.difference_update(block)
        out.append(block)
    return out


def loops(G):
    """A cycle is oriented only for display. Its reverse means the same."""
    if not all(len(b) == 2 for b in G):
        return []
    out = []
    for block in components(G):
        u = min(block)
        seq = [u, min(G[u])]
        while len(seq) < len(block):
            (nxt,) = set(G[seq[-1]]) - {seq[-2]}
            seq.append(nxt)
        assert seq[0] in G[seq[-1]] and sorted(seq) == block
        out.append(seq)
    return out


def gram(R, frames):
    # K_ij is the cross-covariance of readings i and j under unit
    # covariance at t=0. It also equals the Gram block of the sensor rows.
    return np.block(
        [[R[i - j] if i >= j else R[j - i].T for j in range(frames)] for i in range(frames)]
    )


def train(R, length, sigma=0.0, tol=1.0e-10):
    """Least mean-square one-step predictor under isotropic initial states.

    Return a prediction of the noiseless next readings. The optional past
    readout errors have diagonal covariance sigma squared. For sigma=0 a
    vanishing remainder tests closure for all states, not only training data.
    """
    assert 1 <= length < len(R)
    m = len(R[0])
    K = gram(R, length + 1)
    G, cross = K[:-m, :-m], K[-m:, :-m]
    u, V = np.linalg.eigh(G)
    assert u[0] > -2.0e-9
    keep = u > tol
    A = ((cross @ V[:, keep]) / (u[keep] + sigma**2)) @ V[:, keep].T
    residual = np.eye(m) - A @ cross.T
    return A, max(0.0, np.trace(residual) / m), int(keep.sum())


def infer(R, tol=1.0e-10, maximum=16):
    """Find first rank plateau within the available history."""
    last = 0
    for length in range(1, min(len(R), maximum + 1) + 1):
        v = np.linalg.eigvalsh(gram(R, length))
        rank = np.count_nonzero(v > tol)
        if rank == last:
            return length - 1, int(rank)
        last = rank
    return None, int(last)


def stencil(R):
    """Try a two-delay symmetric wave law. Reject it if any frame fails."""
    for t in range(1, (len(R) - 1) // 2 + 1):
        A = 2 * R[t]
        if not np.any(abs(A - np.diag(A.diagonal())) > 1.0e-11):
            continue
        err = R[2 * t :] + R[: -2 * t] - A @ R[t:-t]
        # This is an echo identity check only. A global law also needs
        # a state-independent row-space test or an analytic derivation.
        if np.max(abs(err)) < 1.0e-10:
            return t, A
    return 0, None


def inspect(path):
    names, R = read(path)
    t, G = graph(R)
    L, rank = infer(R)
    simple, _ = stencil(R)
    cycles = ["–".join(names[i] for i in seq) for seq in loops(G)]
    return dict(
        record=Path(path).stem,
        sites=len(G),
        first=t,
        degrees=sorted(set(map(len, G))),
        sizes=[len(c) for c in components(G)],
        cycles=cycles,
        memory=L,
        rank=rank,
        simple_delay=simple or None,
    )


if __name__ == "__main__":
    files = sys.argv[1:] or sorted(
        p
        for p in (Path(__file__).parent / "inputs").glob("*.json")
        if p.stem not in {"switch", "joint"}
    )
    for f in files:
        print(json.dumps(inspect(f), ensure_ascii=False))
