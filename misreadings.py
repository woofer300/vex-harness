"""Evaluate Vex source under "standard C" misreadings of the four Vex rules.

Shared by check_tasks.py (task calibration) and diagnose.py (failure attribution).
"""
from functools import lru_cache

from vex import Parser, i64, tokenize

FLAGS = ["c_prec", "trunc_div", "c_bool", "zero_index"]
LABELS = {
    "c_prec": "C precedence",
    "trunc_div": "truncating division",
    "c_bool": "non-zero-is-true",
    "zero_index": "0-indexing",
}
STEP_LIMIT = 200_000
DEPTH_LIMIT = 200

C_LEVELS = [{"==", "!="}, {"<", "<=", ">", ">="}, {"+", "-"}, {"*", "/", "%"}]


class CParser(Parser):
    """Same AST as vex.Parser, but C precedence with left associativity."""

    def parse_expr(self, level=0):
        if level == len(C_LEVELS):
            return self.parse_unary()
        left = self.parse_expr(level + 1)
        while self.peek()[0] == "OP" and self.peek()[1] in C_LEVELS[level]:
            op = self.eat("OP")
            left = ("binop", op, left, self.parse_expr(level + 1))
        return left


class Nontermination(Exception):
    pass


class Trace:
    """What one run executed (check_tasks.py's coverage gate). Statements are keyed by id() in parse(src)."""

    def __init__(self):
        self.stmts = set()
        self.branches = set()  # (id(if statement), whether the then-branch ran)
        self.loops = {}  # id(while statement) -> most iterations in a single execution of the loop
        self.steps = 0
        self.depth = 0


@lru_cache(maxsize=None)
def parse(src, c_prec=False):
    return (CParser if c_prec else Parser)(tokenize(src)).parse_program()


def i32(v):
    v &= 0xFFFFFFFF
    return v - 0x100000000 if v >= 0x80000000 else v


def trunc_divmod(l, r):
    q = abs(l) // abs(r)
    if (l < 0) != (r < 0):
        q = -q
    return q, l - q * r


def run_variant(src, args, zero_index=False, trunc_div=False, c_bool=False, c_prec=False, no_wrap=False,
                int32=False, trace=None, step_limit=STEP_LIMIT):
    """int32 models RISC-V code that uses 32-bit instructions (lw, addw, mulw, divw, ...): every arithmetic
    result and array load is truncated to 32 bits and sign-extended. It is not one of the FLAGS."""
    funcs = parse(src, c_prec)
    steps = [0]
    true_val, false_val = (1, 0) if c_bool else (0, 1)

    def wrap(v):
        if no_wrap and v != i64(v):
            raise OverflowError(f"int64 overflow: {v}")
        return i32(v) if int32 else i64(v)

    def truthy(v):
        return v != 0 if c_bool else v == 0

    def index(arr, idx):
        pos = idx if zero_index else idx - 1
        if pos < 0 or pos >= len(arr):
            raise IndexError(f"bounds error: index {idx} for len {len(arr)}")
        return pos

    def ev(node, env):
        tag = node[0]
        if tag == "num":
            return i64(node[1])
        if tag == "var":
            return env[node[1]]
        if tag == "neg":
            return wrap(-ev(node[1], env))
        if tag == "arr_get":
            arr = env[node[1]]
            value = arr[index(arr, ev(node[2], env))]
            return i32(value) if int32 else i64(value)
        if tag == "call":
            return call(node[1], [ev(a, env) for a in node[2]], depth=env["__depth"] + 1)
        _, op, ln, rn = node
        l, r = ev(ln, env), ev(rn, env)
        if op in "+-*":
            return wrap({"+": l + r, "-": l - r, "*": l * r}[op])
        if op in "/%":
            if r == 0:
                raise ZeroDivisionError("division by zero")
            q, m = trunc_divmod(l, r) if trunc_div else (l // r, l % r)
            return wrap(q if op == "/" else m)
        cmp = {"==": l == r, "!=": l != r, "<": l < r, "<=": l <= r, ">": l > r, ">=": l >= r}[op]
        return true_val if cmp else false_val

    def tick():
        steps[0] += 1
        if steps[0] > step_limit:
            raise Nontermination(f"exceeded {step_limit} steps")

    def block(stmts, env):
        for s in stmts:
            tick()
            tag = s[0]
            if trace is not None:
                trace.stmts.add(id(s))
            if tag in ("let", "assign"):
                env[s[1]] = ev(s[2], env)
            elif tag == "arr_set":
                arr = env[s[1]]
                pos = index(arr, ev(s[2], env))
                arr[pos] = ev(s[3], env)
            elif tag == "if":
                taken = truthy(ev(s[1], env))
                if trace is not None:
                    trace.branches.add((id(s), taken))
                block(s[2] if taken else s[3], env)
            elif tag == "while":
                trips = 0
                while truthy(ev(s[1], env)):
                    tick()
                    trips += 1
                    if trace is not None and trips > trace.loops.get(id(s), 0):
                        trace.loops[id(s)] = trips
                    block(s[2], env)
            elif tag == "return":
                raise Ret(ev(s[1], env))

    class Ret(Exception):
        def __init__(self, val):
            self.val = val

    def call(name, call_args, depth=0):
        if depth > DEPTH_LIMIT:
            raise Nontermination(f"recursion depth > {DEPTH_LIMIT}")
        if trace is not None:
            trace.depth = max(trace.depth, depth)
        params, body = funcs[name]
        env = dict(zip(params, call_args))
        env["__depth"] = depth
        try:
            block(body, env)
        except Ret as r:
            return r.val
        return 0

    try:
        return call("solve", list(args))
    finally:
        if trace is not None:
            trace.steps = steps[0]


def outcome(fn):
    try:
        return fn()
    except (IndexError, ZeroDivisionError, Nontermination, RecursionError, KeyError) as exc:
        return f"ERR:{type(exc).__name__}"
