---
posttype: post
slug: "on-curve-security"
title: "A 152-bit coincidence, 2⁹⁰ trials, and the supercomputers that couldn't"
date:   2026-12-07 00:00:00
categories: [cryptography, secp256k1, ecdsa, elliptic-curves, discrete-log, security, glv, secg, verification]
coverimage: /img/posts/quasicrystal.jpg
covertitle: "Quasicrystal lattice, by [Lin Kayser](https://commons.wikimedia.org/wiki/File:Rendering_of_quasicrystal_lattice_structure.jpg) (CC BY-SA 4.0)"
---
Buried in the x-coordinate of the half-generator of secp256k1, the curve that signs most of the world's cryptocurrency, is a 152-bit string that reappears, verbatim, inside the half-generators of secp160k1, secp192k1 and secp224k1; secp224k1 and secp256k1 share the whole abscissa. It is exactly the kind of coincidence an esoteric-computing habit cannot leave alone: if someone *chose* that constant, could they do anything with it?

Greg Maxwell first noticed the secp256k1 case, which was later catalogued across all four curves, and I've set it out formally [in a companion write-up](https://gist.github.com/HarryR/f21f6c8dbb4ad64bc59f48fe49b0d9ac). This piece is the narrative companion: less field arithmetic, more one number, `2⁹⁰`, and what reaching it would have cost on the actual supercomputers of the late 1990s, when these parameters were standardized. It runs alongside an independent, harmonious treatment by Rick Mark: [*Concealment, not security*](https://rickmark.me/blog/concealment-not-security-free-generator/).

A freely chosen generator of a prime-order group is not a discrete-log trapdoor. Discrete log is self-reducible, so one generator is exactly as hard as any other, and the real question is assurance, not hardness: not whether the constant weakens the curve, but whether anyone can confirm it was not chosen to hide something. The structure still invites a full tour, which this piece takes: the GLV endomorphism, the Eisenstein lattice the order splits into, the cyclotomic towers, and a working ECDSA key-recovery built on all of it. It goes a long way and then stops, and the chosen constant adds nothing to the attack.

The opposite case makes the distinction concrete: a construction where a withheld constant genuinely *is* a trapdoor. An RSA modulus `N = pq`, used as a group of unknown order, underlies the Rivest–Shamir–Wagner time-lock puzzle and the Wesolowski and Pietrzak verifiable delay functions. Security rests on no one knowing the order `(p−1)(q−1)`: whoever holds the factorization reduces the delay exponent modulo that order and skips the sequential work the function exists to impose. The whole scheme depends on that secret being gone, and nobody can prove it is. RSA Security says the challenge moduli were generated on an air-gapped machine and the drive destroyed, but that is an attestation, not a proof. Beacon and VDF designers treat RSA-2048 as safe only in practice for this reason, and prefer class groups of imaginary quadratic fields, whose order is unknown to everyone by construction from a public seed.

That is the axis the shared constant sits on. A withheld secret can be a real trapdoor that no one is able to audit; a freely chosen generator is public structure, provably no secret at all. The open question for secp256k1 is only which of the two its generator is, and nothing in the published procedure lets a reader check. The remedy is the one the beacon designers reached from the other side: prefer what can be verified, a rigidly derived generator or a public-seed group, over what has to be taken on trust.

## The machines of the era

The SEC 2 parameters were published in September 2000; ECDSA entered ANSI X9.62 in 1998–99 and FIPS 186-2 in 2000. So the relevant window is roughly 1995–2000, and the compute of that period was modest by any later standard. The leaders, from the [TOP500](https://top500.org/lists/top500/list/1995/06) lists:

| List | No. 1 system | Architecture | Procs | Rmax (Linpack) |
| --- | --- | --- | --- | --- |
| 1995 | Numerical Wind Tunnel, Fujitsu | vector-parallel | 140 | 170 GFlop/s |
| 1996 | [SR2201/1024, Hitachi](https://top500.org/lists/top500/list/1996/06) | MPP (HARP-1E RISC) | 1,024 | 220 GFlop/s |
| Jun 1997 | [ASCI Red, Intel](https://top500.org/lists/top500/list/1997/06) | MPP, Pentium Pro 200 MHz | 7,264 | 1,068 GFlop/s |
| Nov 1998 | [ASCI Red (upgraded)](https://top500.org/lists/top500/1998/11) | MPP, Pentium Pro | 9,152 | 1,338 GFlop/s |
| Jun 2000 | ASCI Red (final) | MPP | 9,632 | 2,379 GFlop/s |

The period spans an architectural handover. The early leaders were vector-parallel machines, Fujitsu's Numerical Wind Tunnel and VPP line, Hitachi's S-3800, giving way to distributed-memory MPP: the Intel Paragon (the i860 machine), Cray's T3D and then T3E (DEC Alpha), IBM's SP2 (POWER2 / RS6000), and Thinking Machines' CM-5. ASCI Red broke one teraflop in 1997, built entirely from commodity Pentium Pro parts, architecturally the successor to the i860 Paragon, and the No. 1 machine for four straight years.

The ceiling that matters here: a single flagship ran from \~170 GFlop/s in 1995 to \~2.4 TFlop/s in 2000, and the entire TOP500 aggregate was a few TFlop/s mid-decade, reaching \~10 TFlop/s by 1998. That is the budget any era construction had to fit inside.

## Asymptotic costs

Put numbers on the discrete log itself, for a group of order n ≈ 2^N. For a single target — recover one scalar:

| Method | Compute (group ops) | Memory |
| --- | --- | --- |
| BSGS | √n = 2^(N/2) | √n = 2^(N/2) |
| Pollard rho | √n = 2^(N/2) | O(1) |
| rho + GLV/negation | √n / √6 | O(1) |
| Preprocessing, 1 target | build n^(2/3); online n^(1/3) | n^(1/3) |

Everything is √n in compute; the split is memory. BSGS (Shanks) needs √n stored points, Pollard's rho matches its compute with negligible state, which is why rho is what actually runs, and why the GLV √6 (≈2.45×) is the only structural speedup, a constant. Preprocessing is the non-uniform regime, the lens Bernstein and Lange pressed for shared curves, the tradeoff pinned by Corrigan-Gibbs and Kogan: advice S and online T trade as **S·T² = n**, balanced at S = T = n^(1/3), but *building* the table costs about n/T = n^(2/3). For one target that loses, since n^(2/3) > √n. It only pays across many targets sharing one fixed generator, where it wins once **M ≳ n^(1/6)** and each key then falls in n^(1/3) rather than √n.

Concretely across the demonstration band:

| N | rho √n | DP-table build n^(2/3) | balanced mem / online n^(1/3) | multi-target crossover n^(1/6) |
| --- | --- | --- | --- | --- |
| 60 | 2^30 | 2^40 | 2^20 | \~2^10 targets |
| 70 | 2^35 | 2^46.7 | 2^23.3 | \~2^11.7 |
| 80 | 2^40 | 2^53 | 2^26.7 | \~2^13.3 |

At N = 60 this is all runnable live: rho finishes in seconds with kilobytes of state, and a few-CPU-hour DP build (≈2^40, a few-MB table) then cracks target after target in 2^20 each, bending the curve from √n toward n^(1/3) and demonstrating the crossover directly. The point for this piece is in what the columns do *not* contain: no term depends on the generator's coordinates. N (the bit length) and the GLV-ness of the curve set every cost; the chosen abscissa, B, and the prefix/suffix enter nowhere.

These are `j = 0` curves with complex multiplication by the Eisenstein integers, which is where any advantage would have to live and what gives the GLV endomorphism its cube-root symmetry. The full lattice treatment, Katherine Stange's elliptic nets and the Gauss–Conway topograph included, is in the [companion write-up](https://gist.github.com/HarryR/f21f6c8dbb4ad64bc59f48fe49b0d9ac), and I won't re-derive it here.

The result that matters here is a negative one. The cube-root symmetry is a single rung and does not recurse (`v₃(n−1) = 1`, no `μ₉`, no cube root of `λ` in the CM field `Q(√−3)`), so GLV buys a `√6` constant and never an exponent. And every test I ran for a *footprint* of this structure in the constant itself, whether its power-residue character, its machine-word limbs, its continued-fraction (topograph) path, a `Φ₉` factor over `GF(2)`, returned a generic field element whose only distinction is being small. The algebra belongs to the curve; the chosen abscissa is inert inside it.

## Brute force would be out of reach

The one non-generic feature of `x(G/2)` is its magnitude: 166 bits in a 256-bit field, i.e. 90 leading zero bits. Reaching an abscissa that short *by search* is a **candidate count**, not a cost any clever filter reduces. A short-abscissa point has density about `2⁻⁹⁰` among all points, so finding one, with a known scalar (which is what a construction needs), takes on the order of `2⁹⁰` trials. The GLV endomorphism hands you three abscissae per point instead of one, a factor of 3, not an exponent; batch inversion and a hardware distinguished-point filter (even the i860's packed compare) lower the *cost per trial*, never the *number* of trials. Density sets the depth, and density does not move.

Measured against the hardware above, the gap is enormous. An elliptic-curve candidate test is a point addition plus an amortized affine normalization, tens of field multiplications, so a whole ASCI-Red-class machine runs on the order of `10⁸–10⁹` candidate tests per second, and a full machine-year is about `2⁵⁵`.

That is about `2³⁵` machine-years, longer than the universe has existed, on the fastest single machine of the day. Commandeering the entire TOP500 for years reaches perhaps `2⁵⁸–2⁶⁰`, still `2³⁰`-fold short. By Moore extrapolation `2⁹⁰` of this work only becomes reachable around the mid-twenty-first century. So the 166-bit abscissa was not *reached* by any search available in 1995–2000 or for decades after. It was *chosen*, in one operation (pick `x`, decompress). And the cross-curve coincidence settles it: producing the *same* 166-bit integer on secp224k1 by independent search is matching one value in a `2²²⁴` range, unreachable by any means; only choosing the constant once and deriving both generators from it yields it.

It is worth remembering what a search like that would be up against. Almost everything the discrete log here leans on was pure mathematics long before anyone sent a key over a wire: Galois on finite fields, Gauss on binary quadratic forms and class groups, Eisenstein on `Z[ω]`, Kronecker, Weber and Hilbert on complex multiplication, Minkowski on lattices, Hasse, Weil and Tate on curves over finite fields. These `j = 0` curves have CM by the Eisenstein integers, discriminant `−3`, the hexagonal lattice, which is one of the most heavily worked objects in the whole subject. The only stand-in for the compute nobody had would be an algebraic shortcut that collapses the search, and for one to be hiding in that lattice it would have had to escape every name above, in the ground they worked hardest. Not impossible, just a low enough base rate that I will treat the constant as what it looks like: placed by hand.

## A positive result, and the advantage ledger

Embedding a constant proves only that an arbitrary choice can be made. The real test is whether the structure *does* anything, so here is the strongest attack everything above supports, assembled and run end to end:

1. **Harvest.** ECDSA publishes `r = x([k]G) mod n`, so every signature hands over the nonce point `R` by decompressing `r`. This is the one place the representation-dependent x-coordinate enters public data.
2. **Solve.** Recover `k = log_G R`, accelerated by the GLV endomorphism and, if paid for, a fixed-`G` distinguished-point / preprocessing table.
3. **Finish.** `d = r⁻¹(s·k − z) mod n`. One modular inversion.

On a toy prime-order GLV curve this runs cleanly: an honest signer with a random nonce publishes `(r,s)`; from `r` alone the attacker decompresses the nonce point, solves the discrete log, reconstructs `d`, and it matches the real private key. The mechanism is real, not hypothetical. But the ledger is the point: what each ingredient actually buys, and what the chosen constant contributes:

| Ingredient | Effect on the hard step (solve `k`) | Source |
| --- | --- | --- |
| ECDSA `r`-hinge | hands you `R` for free | the scheme — any generator |
| GLV endomorphism | √6 ≈ 2.45× speedup | curve is `j=0` — any generator on it |
| fixed-`G` preprocessing | `S·T² = n`, `n^(1/3)` online | standardization — any fixed generator |
| **chosen abscissa / `B` / framing** | **×1 — nothing** | **—** |

The last row is the one that matters. Run the chain against a uniformly random generator of the same curve and every step costs identically: the discrete log in step 2 depends only on `n` and the generic algorithms, never on `G`'s coordinates. The `√6` comes from the curve being GLV (a public, known, tiny weakening the *curve* designer chose); the `n^(1/3)` comes from everyone sharing one standardized generator (the act of standardizing, not the value standardized). Neither lever is created by choosing `B`, `3b7`, or any framing. The capability is genuine and demonstrated; the advantage attributable to the structure is zero.

## What a real break would require

What would it take to turn any of this into an actual break? The bar is specific, and nothing here clears it.

In the uniform model there is no attack at all: a freely chosen generator of a prime-order group is not a discrete-log trapdoor, by self-reducibility, so the chosen constant is inert regardless of its value. The only non-uniform lever, fixed-`G` preprocessing, is generic and would apply identically to a transparently hash-derived generator, and at the 256-bit level needs, by the best known method, a build on the order of `2¹⁷¹` before its `n^(1/3)` online cost is even defined. So the honest reading is **provenance**: a hashed curve coefficient certifies `b`, not `G`, and nothing in the published procedure pins the generator. The fix is symmetric and cheap, and it is exactly the SafeCurves hygiene Bernstein and Lange have pressed for: derive `G` rigidly and reproducibly (hash-to-curve of a fixed string, or a smallest-valid-`x` convention), so the generator is certified the way the coefficient is.

The structure could only matter two ways, and neither applies to these curves.

1. A named algorithm or structure that drops the single-target count below `√n` — but GLV gives only `√6`, the cube-root tower does not recurse (`v₃(n−1)=1`, no `μ₉`), and there is no transfer; the Weil–Tate pairing that Menezes–Okamoto–Vanstone turn into an attack, and that Boneh later turned into a feature, has nowhere small to land, since the embedding degree is enormous and the curves are not anomalous.
2. A condition that makes the non-minimal framing non-coincidental, but the published prefix sits at roughly `2⁻¹³` rarity on secp224k1/secp256k1 and `2⁻³¹` on secp192k1, and every splitting condition we tested (cubic residue, 6th power, cube-clean orbit slot, 4th-power-`y`) is satisfied by framings at prefix `0`, far too common to pin it. Absent one of those, the constant stays at `×1`.

The pattern is concealment, not security. The shared body shows a generator *can* be chosen and dressed to look incidental, and that a hashed coefficient cannot certify against it, which is a real assurance gap, worth closing at the standards level by pinning `G`. But on everything measurable, choosing the constant buys no cryptographic advantage. It is an anomaly to explain and a procedure to tighten, not a demonstrated break, and claiming otherwise would require beating exactly the two doors above.

## References and credits

- Shared-constant observation and the formal treatment: [base-point-generation (gist)](https://gist.github.com/HarryR/f21f6c8dbb4ad64bc59f48fe49b0d9ac), building on Greg Maxwell's original secp256k1 note and later catalogues by Zweng and Hamadeh.
- An independent and harmonious treatment: [*Concealment, not security*](https://rickmark.me/blog/concealment-not-security-free-generator/) (rickmark).
- Curve parameters: SEC 2, *Recommended Elliptic Curve Domain Parameters* (SECG, 2000).
- Era compute: [TOP500](https://top500.org) historical lists, 1995–2000.
- DLP-with-preprocessing bound: Corrigan-Gibbs and Kogan. Non-uniform / safe-curve framing: Bernstein and Lange (SafeCurves).
- Groups of unknown order and VDFs: Rivest, Shamir and Wagner (time-lock puzzles, 1996); Wesolowski and Pietrzak (verifiable delay functions, 2018–19).

## Appendix: a toy demonstration in Python

A self-contained run on a small prime-order GLV curve: build the curve, sign honestly with a random nonce, then recover the private key from the signature's `r` alone. It confirms the chain works; the generator's structure plays no part in it, and swapping a random generator changes nothing.

```python
import random
from math import isqrt
random.seed(3)

def inv(a, p): return pow(a, p - 2, p)
def add(P, Q, p):
    if P is None: return Q
    if Q is None: return P
    (x1, y1), (x2, y2) = P, Q
    if x1 == x2 and (y1 + y2) % p == 0: return None
    l = ((3*x1*x1)*inv(2*y1, p) if P == Q else (y2-y1)*inv(x2-x1, p)) % p
    x3 = (l*l - x1 - x2) % p
    return (x3, (l*(x1 - x3) - y1) % p)
def mul(k, P, p):
    R = None
    while k:
        if k & 1: R = add(R, P, p)
        P = add(P, P, p); k >>= 1
    return R

def isprime(n):
    if n < 2: return False
    for q in (2,3,5,7,11,13,17,19,23,29,31,37):
        if n % q == 0: return n == q
    d, r = n-1, 0
    while d % 2 == 0: d //= 2; r += 1
    for a in (2,3,5,7,11,13,17,19,23,29,31,37):
        x = pow(a, d, n)
        if x in (1, n-1): continue
        for _ in range(r-1):
            x = x*x % n
            if x == n-1: break
        else: return False
    return True
def tonelli(a, p):
    a %= p
    if a == 0: return 0
    if pow(a, (p-1)//2, p) != 1: return None
    if p % 4 == 3: return pow(a, (p+1)//4, p)
    q, s = p-1, 0
    while q % 2 == 0: q //= 2; s += 1
    z = 2
    while pow(z, (p-1)//2, p) != p-1: z += 1
    m, c, t, rr = s, pow(z, q, p), pow(a, q, p), pow(a, (q+1)//2, p)
    while t != 1:
        i, t2 = 0, t
        while t2 != 1: t2 = t2*t2 % p; i += 1
        bb = pow(c, 1 << (m-i-1), p); m, c, t, rr = i, bb*bb % p, t*bb*bb % p, rr*bb % p
    return rr

# 1. build a small prime-order j=0 (GLV) curve by brute point count
p = 2**18
while not (isprime(p) and p % 3 == 1): p += 1
qr = [False]*p
for z in range(1, p): qr[z*z % p] = True
def order(b):
    tot = 1 + p
    for x in range(p):
        c = (x*x*x + b) % p
        tot += 1 if c == 0 else (1 if qr[c] else -1)
    return tot
def point(b):
    for x in range(1, p):
        y = tonelli((x*x*x + b) % p, p)
        if y is not None: return (x, y)
b = next(b for b in range(2, 50) if isprime(order(b)))
n = order(b); G = point(b)
assert mul(n, G, p) is None
lam = ((-1 + tonelli((-3) % n, n)) * inv(2, n)) % n   # GLV scalar, lambda^3 = 1
beta = (mul(lam, G, p)[0] * inv(G[0], p)) % p          # phi(x,y) = (beta*x, y) = [lambda]

# 2. an honest ECDSA signature
d = random.randrange(2, n); Q = mul(d, G, p)           # key pair
z = random.randrange(2, n)                             # message hash
k = random.randrange(2, n); R = mul(k, G, p)           # random nonce
r = R[0] % n; s = (inv(k, n) * (z + r*d)) % n          # signature (r, s)

# 3. recover d from public (r, s, z, Q, G) only
m = isqrt(n) + 1; baby = {}; cur = None                # BSGS table for log_G
for j in range(m+1):
    baby.setdefault(cur if cur else 'O', j); cur = add(cur, G, p)
mG = mul(m, G, p); negmG = (mG[0], (-mG[1]) % p)
def dlog(T):
    cur = T
    for i in range(m+1):
        key = cur if cur else 'O'
        if key in baby: return i*m + baby[key]
        cur = add(cur, negmG, p)
for xx in (r, r + n):                                  # recover the nonce point from r
    if xx >= p: continue
    y = tonelli((xx*xx*xx + b) % p, p)
    if y is None: continue
    for Rc in ((xx, y), (xx, (-y) % p)):
        kk = dlog(Rc)
        if kk is not None and mul(kk, G, p) == Rc:
            dd = (inv(r, n) * (s*kk - z)) % n           # d = r^-1 (s*k - z) mod n
            if mul(dd, G, p) == Q:
                print('recovered d =', dd, ' true d =', d, ' match:', dd == d)
```

-------------------

[Header image](https://commons.wikimedia.org/wiki/File:Rendering_of_quasicrystal_lattice_structure.jpg) by [Lin Kayser](https://commons.wikimedia.org/wiki/File:Rendering_of_quasicrystal_lattice_structure.jpg), [CC BY-SA 4.0](https://creativecommons.org/licenses/by-sa/4.0/)
