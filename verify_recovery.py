"""Independent finite checks for exact denominator and ticket metric recovery.

Run with python -I -S -B verify_recovery.py. Standard library only.
All readings use integers or fractions. No lattice package or Lean imports.
"""

from fractions import Fraction as F
from itertools import product
from math import gcd, isqrt, lcm, prod


def check(ok, detail):
    if not ok:
        raise ArithmeticError(detail)


def reject(function, *args, **kwargs):
    try:
        function(*args, **kwargs)
    except ValueError:
        return
    raise ArithmeticError(("accepted incompatible observation", function.__name__, args))


def primitive(roots, blocks=None, *, exhaustive=False):
    roots = tuple(roots)
    if any(type(p) not in (int, F) or p < 0 for p in roots):
        raise ValueError("expected exact nonnegative rational roots")
    B = lcm(*(p.denominator for p in roots))
    c = tuple(p.numerator * (B // p.denominator) for p in roots)
    u = B - sum(c)
    if u < 0 or (exhaustive and u):
        raise ValueError("capacity")
    # Each marked block is a set of label indices, in increasing metric order.
    expected = tuple({i for i, t in enumerate(c) if t == h} for h in sorted(set(c)))
    if blocks is not None and blocks != expected:
        raise ValueError("marked blocks")
    return B, c, u


def scale(c, reading):
    """Solve c*k = reading. None means every positive scale works."""
    if type(c) is not int or c < 0 or type(reading) not in (int, F) or reading % 1:
        raise ValueError("expected integral counts and an exact integral reading")
    if c == 0 and reading == 0:
        return None
    if c == 0 or reading <= 0 or reading % c:
        raise ValueError("incompatible reading")
    return int(reading // c)


def joint_scale(*candidates):
    """Intersect the results of several compatible individual readings."""
    if any(k is not None and (type(k) is not int or k < 1) for k in candidates):
        raise ValueError("expected a positive integral scale")
    fixed = set(candidates) - {None}
    if len(fixed) > 1:
        raise ValueError("conflicting scales")
    return next(iter(fixed), None)


def block_scale(c, width, Q):
    """Q is the squared quotient covolume. Width one tests an axis."""
    if type(width) is not int or width < 1 or type(Q) not in (int, F) or Q < 1 or Q % 1:
        raise ValueError("expected positive integral data")
    lo, hi = 1, int(Q)
    while lo < hi:
        mid = (lo + hi) // 2
        if mid**width < Q:
            lo = mid + 1
        else:
            hi = mid
    if lo**width != Q:
        raise ValueError("not a perfect block power")
    return scale(c, lo - 1)


def population_checks():
    # Generate counts first, without using any divisibility criterion.
    observed = {}
    for M in range(1, 13):
        for h in product(range(M + 1), repeat=3):
            U = M - sum(h)
            if U >= 0:
                roots = tuple(F(t, M) for t in h)
                observed.setdefault(roots, {})[M] = (h, U)
    for roots, experiments in observed.items():
        B, c, u = primitive(roots)
        check(gcd(B, *c) == 1, ("primitive", roots))
        predicted = {k*B: (tuple(k*a for a in c), k*u) for k in range(1, 12//B + 1)}
        check(predicted == experiments, ("population family", roots))
        for M, (h, U) in experiments.items():
            k = M // B
            check(gcd(M, *h) == k, ("scale", M, h))
            check(scale(u, U) == (k if u else None), ("unlabelled", M, h))
            for t in set(h):
                i = h.index(t)
                Q = prod(1 + x for x in h if x == t)
                for width, reading in ((1, 1 + t), (h.count(t), Q)):
                    recovered = block_scale(c[i], width, reading)
                    check(recovered == (k if t else None), ("metric", M, h, i, width))
    print(f"Populations 1 to 12: {sum(map(len, observed.values()))} disjoint count triples, "
          f"{len(observed)} root triples. All scales, counts and ticket readings agree.")


def boundary_checks():
    zero = (0, 0)
    check(primitive(zero, ({0, 1},)) == (1, zero, 1), "silent labels")
    check(block_scale(0, 2, 1) is None and scale(1, 17) == 17, "all zero roots")
    check(primitive(()) == (1, (), 1), "unlabelled only")
    reject(primitive, zero, exhaustive=True)
    reject(primitive, zero, ({0}, {1}))
    reject(primitive, (F(-1, 7),))
    reject(primitive, (0.25,))
    reject(primitive, (True,))
    reject(primitive, (F(2, 5),)*3)
    mixed = (F(1, 4), F(1, 6), F(1, 6))
    check(primitive(mixed, ({1, 2}, {0})) == (12, (3, 2, 2), 5), "lcm")
    reject(primitive, mixed, ({0}, {1, 2}))
    reject(primitive, mixed, ({0, 1, 2},))
    reject(primitive, mixed, exhaustive=True)
    reject(scale, 12, 6)
    reject(scale, 43, 44)
    reject(scale, 43, F(87, 2))
    reject(scale, 43, 0)
    reject(scale, 0, 1)
    for bad in (True, 1.0, F(3, 2)):
        reject(joint_scale, 1, bad)
        reject(scale, bad, 3)
        reject(scale, 1, bad)
        reject(block_scale, 0, bad, 1)
        reject(block_scale, 0, 2, bad)
    reject(block_scale, 0, 2, 4)
    reject(block_scale, 1, 2, 1)
    reject(block_scale, 1, 2, 8)
    reject(block_scale, 1, 2, F(9, 4))
    reject(block_scale, 2, 2, 4)
    reject(block_scale, 2, 1, 2)
    reject(block_scale, 2, 1, 0)
    reject(block_scale, 2, 0, 1)
    k = 10**50 + 1
    check(block_scale(2, 3, (1 + 2*k)**3) == k, "large block")
    reject(block_scale, 2, 3, (1 + 2*k)**3 - 1)
    # Seven and fourteen tickets have identical roots and stages.
    roots = (F(1, 7),) + (F(2, 7),)*3
    B, c, u = primitive(roots, ({0}, {1, 2, 3}), exhaustive=True)
    check((B, c, u) == (7, (1, 2, 2, 2), 0) and scale(u, 0) is None, "exhaustive")
    check({B*block_scale(t, 1, 5) for t in c} == {14, 28}, "unmarked length")
    check(block_scale(2, 3, 27) == 1, "second quotient")
    reject(block_scale, 2, 3, 2*27)  # cumulative determinant
    # A cumulative determinant can also pass both tests at the wrong scale.
    B, c, _ = primitive((F(1, 5), F(2, 5), F(2, 5)), exhaustive=True)
    diagonal = tuple(1 + 8*t for t in c)
    previous, cumulative = diagonal[0], prod(diagonal)
    Q = F(cumulative, previous)
    check((B, diagonal, Q) == (5, (9, 17, 17), 289), "second quotient by ratio")
    correct = block_scale(c[1], 2, Q)
    wrong = block_scale(c[1], 2, cumulative)
    check((correct, wrong) == (8, 25), "cumulative perfect power")
    reject(joint_scale, block_scale(c[0], 1, previous), wrong)
    print("Capacity, marks, exact powers and divisibility checked. "
          "An unmarked squared length 5 fits both 14 and 28 tickets.")
    print(f"Gram diagonal {diagonal}: Q={Q} gives k={correct}. "
          f"Misreading the cumulative determinant {cumulative} gives k={wrong}.")


def root(q):
    if type(q) not in (int, F) or not 0 <= q <= 1:
        raise ValueError("expected an exact probability")
    p = F(isqrt(q.numerator), isqrt(q.denominator))
    if p*p != q:
        raise ValueError("irrational root")
    return p


def sieve_candidate(x, y):
    """Use only the excess constraint and disjointness, before graph tests."""
    B, (r, d), _ = primitive((x, y))
    if x == y:
        return None
    return B * scale(r - d, 1)


def graph_checks():
    positive = tied = 0
    rows = {}
    previous = 0
    for N in range(3, 101):
        # Enumerate oriented edges by divisibility, without the row formulas.
        edges = [(i, j) for i in range(1, N+1) for j in range(1, N+1)
                 if i != j and (i % j == 0 or j % i == 0)]
        L = len(edges)
        check(L > previous, ("degree sum growth", N))
        previous = L
        check(L == 2*sum(N//a - 1 for a in range(1, N+1)), ("degree sum", N))
        for n in range(3, N+1, 2):
            origins = [i for i, j in edges if j == n and (i == 1 or i > n)]
            R = sum(i % 2 for i in origins)
            D = len(origins) - R
            x, y = (root(F(t*t, L*L)) for t in (R, D))
            rows[N, n] = L, R, D, x, y
            check(R + D == N//n and R - D == (N//n) % 2, ("counts", N, n))
            check((x == y) == (N//n == 2*R), ("equal roots", N, n))
            candidate = sieve_candidate(x, y)
            if x > y:
                check(candidate == 1/(x-y) == L, ("positive gap", N, n))
                positive += 1
            else:
                check(candidate is None and x == y and R == D, ("zero gap", N, n))
                tied += 1
    print(f"Cutoffs 3 to 100, every live odd arrival from 3: {positive} reciprocal recoveries, "
          f"{tied} zero gaps.")
    return rows


def tied_graph_checks(rows):
    """Compare the arithmetic criterion to all observed ties through 100."""
    actual = {}
    for (N, n), (L, R, D, x, y) in rows.items():
        if x == y:
            check(x > 0, ("live tie", N, n))
            actual.setdefault((n, x), []).append((N, (1 + R)*(1 + D)))
    # Include a zero reading and positive fractions having no observed witness.
    for n in range(3, 32, 2):
        for b in range(2, 51):
            for a in range(0, min(3, b//2) + 1):
                actual.setdefault((n, F(a, b)), [])
    # Count by multiplier, separately from the edge enumeration and the
    # sum by smaller endpoint. For d >= 2 there are N//d edges (i, d*i).
    mass = {N: 2*sum(N//d for d in range(2, N+1)) for N in range(3, 101)}
    for (n, p), observed in actual.items():
        a, b = p.numerator, p.denominator
        expected = []
        for N in range(n, 101):
            k, residue = divmod(mass[N], b)
            if not residue and k > 0 and N//n == 2*a*k:
                expected.append((N, (1 + a*k)**2))
        check(expected == observed, ("graph criterion", n, p, expected, observed))
        check(len({Q for _, Q in observed}) == len(observed), ("ticket collision", n, p))
        for N, Q in observed:
            check(b*block_scale(a, 2, Q) == mass[N], ("tied metric", n, p, Q))
    print(f"Graph criterion through cutoff 100: {len(actual)} arrival/root pairs, "
          f"{sum(not xs for xs in actual.values())} without a match in range.")

    # Reproduce the small proof bounds independently of the 100-cutoff scan.
    # k=e*s makes b*k even, and N >= w*s. The first m terms imply
    # (sum(w//d) - b*e/2)*s <= m. Only use this when the coefficient is positive.
    for n, b, m, answer in ((3, 23, 6, [(12, 9)]),
                            (5, 46, 10, [(12, 4), (20, 9)]),
                            (5, 44, 10, [])):
        e = 2//gcd(2, b)
        w = 2*n*e
        slope = sum(w//d for d in range(1, m+1)) - b*e//2
        check(0 < m <= w and slope > 0, ("prefix bound", n, b))
        bound = m//slope
        matches = []
        for s in range(1, bound+1):
            k = e*s
            for N in range(w*s, w*s + n):
                L = 2*sum(N//d - 1 for d in range(1, N+1))
                if L == b*k:
                    matches.append((N, (1+k)**2))
        check(matches == answer == actual[n, F(1, b)], ("cutoffs", n, b))
        print(f"Arrival {n}, tie 1/{b}: k={e}*s, 1 <= s <= {bound}, (N, Q)={matches}.")


def sieve_examples(rows):
    L, _, _, R7, D7 = rows[12, 7]
    _, _, _, R5, D5 = rows[12, 5]
    marks = D7, R7, R5, D5
    check(marks == (0,) + (F(1, 46),)*3, "marked roots")
    B, c, u = primitive(marks, ({0}, {1, 2, 3}))
    check((B, c, u) == (L, (0, 1, 1, 1), 43), "marked family")
    check(block_scale(c[1], 1, 2) == sieve_candidate(R7, D7)//B == 1, "arrival 7")
    check(joint_scale(block_scale(c[0], 1, 1), block_scale(c[1], 3, 27),
                      scale(u, 86)) == 2, "double population")
    reject(joint_scale, block_scale(c[1], 1, 2), scale(u, 86))
    print("N=12, D7 R7 R5 D5: B=46, c=(0, 1, 1, 1), u=43. "
          "Squared length 2 or the gap at 7 selects 46.")
    L, R, D, x, y = rows[12, 3]
    check((x, y) == (F(1, 23),)*2, "arrival 3")
    B, c, u = primitive((x, y))
    Q = (1 + R)*(1 + D)
    check((B, c, u, Q) == (23, (1, 1), 21, 9), "primitive pair")
    check(B*block_scale(c[0], 2, Q) == L == 46, "original graph")
    matches = [N for (N, n), row in rows.items() if n == 3 and row[3:] == (x, y)]
    check(matches == [12], "arrival 3 cutoffs through 100")
    print("N=12, arrival 3: equal roots 1/23. Squared quotient covolume 9 selects 46. "
          "Only cutoff 12 matches through 100.")
    check(rows[12, 5] == (46, 1, 1, F(1, 46), F(1, 46)), "first graph")
    check(rows[20, 5] == (92, 2, 2, R5, D5), "second graph")
    reject(sieve_candidate, 0, F(1, 46))
    reject(sieve_candidate, F(3, 8), F(1, 8))  # reciprocal 4 fails integrality
    check(sieve_candidate(F(1, 44), F(1, 44)) is None, "excess alone accepts a tie")
    reject(root, F(1, 2))
    check(sieve_candidate(F(1, 5), 0) == 5, "odd mass passes the excess test")
    print("Arrival 5 alone: N=12 and 20 both give roots 1/46 with masses 46 and 92. "
          "An odd candidate 5 cannot be a degree sum.")


if __name__ == "__main__":
    population_checks()
    boundary_checks()
    graph_rows = graph_checks()
    sieve_examples(graph_rows)
    tied_graph_checks(graph_rows)
    print("All checks passed.")
