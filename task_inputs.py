"""Random inputs for each benchmark task.

check_tasks.py draws a fixed pool from these to tell which program mutants any valid input can distinguish
from the original (its mutation gate); scripts/select_cases.py draws test-case candidates from them. A sampler
only has to produce well-typed arguments in a sensible range: the caller discards inputs the Vex program
rejects (bounds error, division by zero, int64 overflow, step or recursion budget).
"""
import random

BIG = (1 << 31, 1 << 36)


class Draw(random.Random):
    big_rate = 0.0

    def begin(self):
        """Start a new case: most cases use small values only, some mix in values beyond 32 bits."""
        self.big_rate = self.choices((0.0, 0.2, 0.6), weights=(0.6, 0.25, 0.15))[0]

    def val(self, small=60, big=True):
        if big and self.random() < self.big_rate:
            return self.choice((-1, 1)) * self.randint(*BIG)
        roll = self.random()
        if roll < 0.2:
            return self.randint(-3, 3)
        if roll < 0.85:
            return self.randint(-small, small)
        return self.randint(-5000, 5000)

    def nz(self, small=60, big=True):
        while True:
            value = self.val(small, big)
            if value:
                return value

    def divisor(self, limit=9):
        """A small non-zero divisor (most tasks divide or index by it)."""
        return self.choice((-1, 1)) * self.randint(1, limit)

    def arr(self, n, small=60, big=True):
        return [self.val(small, big) for _ in range(n)]

    def length(self, hi=12, lo=1):
        return self.randint(lo, hi)


def array_case(d, *extra, hi=12):
    n = d.length(hi)
    return [d.arr(n), n, *(make(d) for make in extra)]


def binary_search_case(d):
    """A sorted array, a non-zero scale s, and a target that is often one of the scaled elements."""
    n = d.length()
    arr = sorted(d.arr(n))
    s = d.divisor()
    t = arr[d.randrange(n)] // s if d.random() < 0.6 else d.val()
    return [arr, n, t, s]


def two_pointer_case(d):
    """A sorted array and a target that is often the sum of two of its elements."""
    n = d.length()
    arr = sorted(d.arr(n))
    t = arr[d.randrange(n)] + arr[d.randrange(n)] if d.random() < 0.6 else d.val()
    return [arr, n, t]


def bytecode_case(d):
    """Bytecode for the stack VM: op = code % 8 (0 push code / 8, 6 dup, else binary), never underflowing."""
    n = d.length(16)
    code, depth = [], 0
    for position in range(n):
        remaining = n - position
        if depth < 2 or (d.random() < 0.4 and remaining > depth - 1):
            op = 0 if depth < 1 or d.random() < 0.75 else 6
        else:
            op = d.choice((1, 2, 3, 4, 5, 7))
        arg = d.val(small=30) if op == 0 else d.randint(-3, 3)
        code.append(arg * 8 + op)
        depth += 1 if op in (0, 6) else -1
    return [code, n, d.arr(n)]


def modulus(d):
    """A non-zero modulus: usually small, sometimes up to 2**30 (products of two residues stay in int64)."""
    return d.choice((-1, 1)) * (d.randint(2, 1 << 30) if d.random() < d.big_rate else d.randint(2, 60))


SAMPLERS = {
    "easy_1": lambda d: [d.val(), d.nz(), d.val()],
    "easy_2": lambda d: [d.val(), d.val(), d.val()],
    "easy_3": lambda d: [d.val(), d.nz(big=False)],
    "easy_4": lambda d: [d.val() for _ in range(4)],
    "easy_5": lambda d: [d.val() for _ in range(4)],
    "med_1": lambda d: array_case(d),
    "med_2": lambda d: (lambda n: [d.arr(n), d.arr(n), n])(d.length()),
    "med_3": lambda d: [d.val(), d.choice((-1, 1)) * d.randint(2, 9)],
    "med_4": lambda d: array_case(d, lambda d: d.val(small=40, big=False)),
    "med_5": lambda d: (lambda n, m: [d.arr(n), n, d.arr(m, big=False), m])(d.length(), d.randint(1, 6)),
    "med_6": two_pointer_case,
    "med_7": lambda d: array_case(d, lambda d: d.divisor()),
    "med_8": lambda d: array_case(d, lambda d: d.divisor(), hi=10),
    "med_9": lambda d: (lambda h, w: [d.arr(h * w), h, w])(d.randint(1, 5), d.randint(1, 5)),
    "med_10": lambda d: (lambda lo: [lo, lo + d.randint(0, 25), d.nz()])(d.randint(-20, 300)),
    "hard_1": binary_search_case,
    "hard_2": lambda d: [d.val(), d.val()],
    "hard_3": lambda d: [d.val(), d.val(), d.arr(2)],
    "hard_4": lambda d: (lambda n: [d.arr(n), n, d.arr(n), d.val(big=False)])(d.length(40)),
    "hard_5": lambda d: (lambda n: [d.arr(n), d.arr(n), n])(d.length(16)),
    "hard_6": lambda d: (lambda n: [d.arr(n), n])(d.length(64) if d.random() < 0.5 else d.length()),
    "hard_7": lambda d: [d.randint(0, 2), d.randint(0, 6), d.val()],
    "hard_8": lambda d: array_case(d, lambda d: d.randint(3, 25), hi=10),
    "hard_9": lambda d: array_case(d, modulus, lambda d: d.val()),
    "hard_10": bytecode_case,
    "hard_11": lambda d: [d.val() for _ in range(6)] + [d.randint(-2, 12)],
    "hard_12": lambda d: (lambda n: [d.arr(n, big=False), n, modulus(d)])(d.length(30)),
    "hard_13": lambda d: [d.val(), d.randint(2, 9), d.val(big=False)],
    "hard_14": lambda d: [d.val() for _ in range(4)],
    "hard_15": lambda d: [d.val(), d.val(), d.val()],
}


def sample(name, rng):
    rng.begin()
    return SAMPLERS[name](rng)
