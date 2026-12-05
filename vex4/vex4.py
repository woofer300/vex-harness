"""Vex 4 reference interpreter (see VEX4_SPEC.md).

Every rule is a flag in RULES. Passing {rule: False} in cfg gives the program's result under
that single misreading, which is used to check tasks and to attribute failures.
"""
import re

LIMIT = 1 << 62
RULES = ["dir_flip", "write0", "while_nz", "else_swap", "par_weave", "par_else", "coro", "op5", "split", "slices"]
FULL = {rule: True for rule in RULES}


class Reject(Exception):
    pass


class _Return(Exception):
    def __init__(self, value):
        self.value = value


TOKEN = re.compile(r"(\d+)|([A-Za-z_]\w*)|(==|!=|<=|>=|[-+*/%<>=(){}\[\];,])")
OPS = {"+", "-", "*", "/", "%", "==", "!=", "<", "<=", ">", ">="}


def tokenize(src):
    src = re.sub(r"#[^\n]*", "", src)
    out, i = [], 0
    while i < len(src):
        if src[i].isspace():
            i += 1
            continue
        m = TOKEN.match(src, i)
        if not m:
            raise SyntaxError(f"bad character {src[i]!r} at {i}")
        out.append(m.group(0))
        i = m.end()
    return out


class Parser:
    def __init__(self, toks):
        self.t, self.i = toks, 0
        self.opn = 0

    def peek(self):
        return self.t[self.i] if self.i < len(self.t) else None

    def eat(self, want=None):
        tok = self.peek()
        if tok is None or (want is not None and tok != want):
            raise SyntaxError(f"expected {want!r}, got {tok!r} at token {self.i}")
        self.i += 1
        return tok

    def program(self):
        fns = {}
        while self.peek() is not None:
            self.eat("fn")
            self.opn = 0
            name = self.eat()
            self.eat("(")
            params = []
            while self.peek() != ")":
                params.append(self.eat())
                if self.peek() == ",":
                    self.eat()
            self.eat(")")
            fns[name] = (params, self.block(0))
        return fns

    def block(self, ed):
        self.eat("{")
        out = []
        while self.peek() != "}":
            out.append(self.stmt(ed))
        self.eat("}")
        return out

    def stmt(self, ed):
        t = self.peek()
        if t == "let":
            self.eat()
            name = self.eat()
            self.eat("=")
            e = self.expr(ed)
            self.eat(";")
            return ("set", name, e)
        if t == "return":
            self.eat()
            e = self.expr(ed)
            self.eat(";")
            return ("ret", e)
        if t == "if":
            self.eat()
            self.eat("(")
            c = self.expr(ed)
            self.eat(")")
            then = self.block(ed)
            els = None
            if self.peek() == "else":
                self.eat()
                els = self.block(ed + 1)
            return ("if", c, then, els)
        if t == "while":
            self.eat()
            self.eat("(")
            c = self.expr(ed)
            self.eat(")")
            return ("while", c, self.block(ed))
        if t == "par":
            self.eat()
            blocks = [self.block(ed)]
            while self.peek() == "{":
                blocks.append(self.block(ed))
            return ("par", blocks, ed % 2 == 1)
        name = self.eat()
        if self.peek() == "[":
            self.eat()
            ix = self.expr(ed)
            self.eat("]")
            self.eat("=")
            e = self.expr(ed)
            self.eat(";")
            return ("store", name, ix, e)
        self.eat("=")
        e = self.expr(ed)
        self.eat(";")
        return ("set", name, e)

    def expr(self, ed):
        items, ops = [self.operand(ed)], []
        while self.peek() in OPS:
            sym = self.eat()
            self.opn += 1
            ops.append((sym, self.opn))
            items.append(self.operand(ed))
        return ("seq", items, ops, ed % 2 == 1)

    def operand(self, ed):
        t = self.eat()
        if t == "(":
            e = self.expr(ed)
            self.eat(")")
            return ("grp", e)
        if t.isdigit():
            return ("num", int(t))
        if self.peek() == "[":
            self.eat()
            ix = self.expr(ed)
            self.eat("]")
            return ("idx", t, ix)
        if self.peek() == "(":
            self.eat()
            args = []
            while self.peek() != ")":
                args.append(self.expr(ed))
                if self.peek() == ",":
                    self.eat()
            self.eat(")")
            return ("call", t, args)
        return ("var", t)


def run(src, args, cfg=None, step_cap=200000):
    cfg = dict(FULL, **(cfg or {}))
    fns = Parser(tokenize(src)).program()
    steps = [0]

    def binop(opinfo, l, r, swap):
        op, num = opinfo
        if cfg["op5"] and num % 5 == 0:
            l, r = r, l
        if swap:
            op = {"+": "-", "-": "+"}.get(op, op)
        if op == "+":
            v = l + r
        elif op == "-":
            v = l - r
        elif op == "*":
            v = l * r
        elif op in ("/", "%"):
            if r == 0:
                raise Reject("division by zero")
            v = l // r if op == "/" else l % r
        else:
            truth = {"==": l == r, "!=": l != r, "<": l < r, "<=": l <= r, ">": l > r, ">=": l >= r}[op]
            v = 0 if truth else 1
        if abs(v) > LIMIT:
            raise Reject("overflow")
        return v

    def ev(e, depth, env):
        _, items, ops, swap = e
        swap = swap and cfg["else_swap"]
        vals = [atom(o, depth, env) for o in items]
        if cfg["dir_flip"] and depth % 2 == 1:
            acc = vals[0]
            for op, v in zip(ops, vals[1:]):
                acc = binop(op, acc, v, swap)
        else:
            acc = vals[-1]
            for op, v in zip(reversed(ops), reversed(vals[:-1])):
                acc = binop(op, v, acc, swap)
        return acc

    def atom(o, depth, env):
        kind = o[0]
        if kind == "num":
            return o[1]
        if kind == "var":
            if o[1] not in env:
                raise Reject("undefined " + o[1])
            return env[o[1]]
        if kind == "grp":
            return ev(o[1], depth + 1, env)
        if kind == "idx":
            arr = env[o[1]]
            i = ev(o[2], 0, env) - 1
            if not 0 <= i < len(arr):
                raise Reject("read out of bounds")
            return arr[i]
        return call(o[1], [ev(a, 0, env) for a in o[2]])

    def block(stmts, env):
        for st in stmts:
            exec_stmt(st, env)

    def gblock(stmts, env):
        for st in stmts:
            yield from gexec(st, env)

    def gexec(st, env):
        kind = st[0]
        if kind == "if":
            if ev(st[1], 0, env) == 0:
                yield from gblock(st[2], env)
            elif st[3] is not None:
                yield from gblock(st[3], env)
        elif kind == "while":
            while True:
                c = ev(st[1], 0, env)
                if not ((c != 0) if cfg["while_nz"] else (c == 0)):
                    break
                steps[0] += 1
                if steps[0] > step_cap:
                    raise Reject("step cap")
                yield from gblock(st[2], env)
        elif kind == "set" and cfg["split"]:
            v = ev(st[2], 0, env)
            yield
            env[st[1]] = v
            yield
        elif kind == "store" and cfg["split"]:
            arr = env[st[1]]
            i = ev(st[2], 0, env)
            if not cfg["write0"]:
                i -= 1
            v = ev(st[3], 0, env)
            if not 0 <= i < len(arr):
                raise Reject("write out of bounds")
            yield
            arr[i] = v
            yield
        else:
            exec_stmt(st, env)
            yield

    def exec_stmt(st, env):
        steps[0] += 1
        if steps[0] > step_cap:
            raise Reject("step cap")
        kind = st[0]
        if kind == "set":
            env[st[1]] = ev(st[2], 0, env)
        elif kind == "store":
            arr = env[st[1]]
            i = ev(st[2], 0, env)
            if not cfg["write0"]:
                i -= 1
            v = ev(st[3], 0, env)
            if not 0 <= i < len(arr):
                raise Reject("write out of bounds")
            arr[i] = v
        elif kind == "if":
            if ev(st[1], 0, env) == 0:
                block(st[2], env)
            elif st[3] is not None:
                block(st[3], env)
        elif kind == "while":
            while True:
                c = ev(st[1], 0, env)
                go = (c != 0) if cfg["while_nz"] else (c == 0)
                if not go:
                    break
                steps[0] += 1
                if steps[0] > step_cap:
                    raise Reject("step cap")
                block(st[2], env)
        elif kind == "par":
            blocks, in_else = st[1], st[2]
            idx = list(range(len(blocks)))
            if not cfg["par_weave"]:
                for b in blocks:
                    block(b, env)
            elif cfg["coro"]:
                order = idx[::-1] if (in_else and cfg["par_else"]) else idx
                gens = {k: gblock(blocks[k], env) for k in idx}
                alive = {k: True for k in idx}
                while any(alive.values()):
                    for k in order:
                        if not alive[k]:
                            continue
                        for _ in range(k + 1 if cfg["slices"] else 1):
                            try:
                                next(gens[k])
                            except StopIteration:
                                alive[k] = False
                                break
            else:
                order = idx[::-1] if (in_else and cfg["par_else"]) else idx
                for j in range(max(len(b) for b in blocks)):
                    for k in order:
                        if j < len(blocks[k]):
                            exec_stmt(blocks[k][j], env)
        elif kind == "ret":
            raise _Return(ev(st[1], 0, env))

    def call(name, call_args, depth=0):
        params, body = fns[name]
        env = dict(zip(params, call_args))
        try:
            block(body, env)
        except _Return as r:
            return r.value
        return 0

    return call("solve", args)
