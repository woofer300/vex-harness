import re
from dataclasses import dataclass
from typing import Any

# --- 1. Lexer ---
TOKEN_SPEC = [
    ("COMMENT", r"#[^\n]*"),
    ("WS", r"[ \t\r\n]+"),
    ("NUM", r"\d+"),
    ("OP", r"==|!=|<=|>=|[+\-*/%<>]"),
    ("ASSIGN", r"="),
    ("PUNCT", r"[(){}\[\],;]"),
    ("IDENT", r"[A-Za-z_][A-Za-z0-9_]*"),
]
KEYWORDS = {"fn", "let", "if", "else", "while", "return"}
TOK_RE = re.compile("|".join(f"(?P<{k}>{v})" for k, v in TOKEN_SPEC))


def tokenize(src: str) -> list[tuple[str, str]]:
    tokens = []
    for m in TOK_RE.finditer(src):
        kind, val = m.lastgroup, m.group()
        if kind in ("WS", "COMMENT"):
            continue
        if kind == "IDENT" and val in KEYWORDS:
            kind = val.upper()
        tokens.append((kind, val))
    tokens.append(("EOF", ""))
    return tokens


# --- 2. Parser (Strict Right-to-Left, No Precedence) ---
class Parser:
    def __init__(self, tokens: list[tuple[str, str]]):
        self.toks = tokens
        self.pos = 0

    def peek(self, offset=0) -> tuple[str, str]:
        return self.toks[self.pos + offset]

    def eat(self, kind: str, val: str | None = None) -> str:
        k, v = self.peek()
        if k != kind or (val is not None and v != val):
            raise SyntaxError(f"Expected ({kind}, {val}), got ({k}, {v}) at pos {self.pos}")
        self.pos += 1
        return v

    def parse_program(self) -> dict[str, tuple[list[str], list]]:
        funcs = {}
        while self.peek()[0] != "EOF":
            self.eat("FN")
            name = self.eat("IDENT")
            self.eat("PUNCT", "(")
            params = []
            if self.peek() != ("PUNCT", ")"):
                params.append(self.eat("IDENT"))
                while self.peek() == ("PUNCT", ","):
                    self.eat("PUNCT", ",")
                    params.append(self.eat("IDENT"))
            self.eat("PUNCT", ")")
            body = self.parse_block()
            funcs[name] = (params, body)
        return funcs

    def parse_block(self) -> list:
        self.eat("PUNCT", "{")
        stmts = []
        while self.peek() != ("PUNCT", "}"):
            stmts.append(self.parse_stmt())
        self.eat("PUNCT", "}")
        return stmts

    def parse_stmt(self):
        k, _ = self.peek()
        if k == "LET":
            self.eat("LET")
            name = self.eat("IDENT")
            self.eat("ASSIGN")
            expr = self.parse_expr()
            self.eat("PUNCT", ";")
            return ("let", name, expr)
        if k == "IF":
            self.eat("IF")
            self.eat("PUNCT", "(")
            cond = self.parse_expr()
            self.eat("PUNCT", ")")
            then_b = self.parse_block()
            else_b = []
            if self.peek()[0] == "ELSE":
                self.eat("ELSE")
                else_b = self.parse_block()
            return ("if", cond, then_b, else_b)
        if k == "WHILE":
            self.eat("WHILE")
            self.eat("PUNCT", "(")
            cond = self.parse_expr()
            self.eat("PUNCT", ")")
            body = self.parse_block()
            return ("while", cond, body)
        if k == "RETURN":
            self.eat("RETURN")
            expr = self.parse_expr()
            self.eat("PUNCT", ";")
            return ("return", expr)
        if k == "IDENT":
            name = self.eat("IDENT")
            if self.peek() == ("PUNCT", "["):
                self.eat("PUNCT", "[")
                idx = self.parse_expr()
                self.eat("PUNCT", "]")
                self.eat("ASSIGN")
                val = self.parse_expr()
                self.eat("PUNCT", ";")
                return ("arr_set", name, idx, val)
            self.eat("ASSIGN")
            val = self.parse_expr()
            self.eat("PUNCT", ";")
            return ("assign", name, val)
        raise SyntaxError(f"Unexpected token {self.peek()}")

    def parse_expr(self):
        left = self.parse_unary()
        if self.peek()[0] == "OP":
            op = self.eat("OP")
            right = self.parse_expr()  # Right-associative, zero precedence
            return ("binop", op, left, right)
        return left

    def parse_unary(self):
        if self.peek() == ("OP", "-"):
            self.eat("OP", "-")
            return ("neg", self.parse_unary())
        return self.parse_primary()

    def parse_primary(self):
        k, v = self.peek()
        if k == "NUM":
            self.eat("NUM")
            return ("num", int(v))
        if (k, v) == ("PUNCT", "("):
            self.eat("PUNCT", "(")
            e = self.parse_expr()
            self.eat("PUNCT", ")")
            return e
        if k == "IDENT":
            name = self.eat("IDENT")
            if self.peek() == ("PUNCT", "("):
                self.eat("PUNCT", "(")
                args = []
                if self.peek() != ("PUNCT", ")"):
                    args.append(self.parse_expr())
                    while self.peek() == ("PUNCT", ","):
                        self.eat("PUNCT", ",")
                        args.append(self.parse_expr())
                self.eat("PUNCT", ")")
                return ("call", name, args)
            if self.peek() == ("PUNCT", "["):
                self.eat("PUNCT", "[")
                idx = self.parse_expr()
                self.eat("PUNCT", "]")
                return ("arr_get", name, idx)
            return ("var", name)
        raise SyntaxError(f"Unexpected primary {self.peek()}")


# --- 3. Interpreter ---
class ReturnSignal(Exception):
    def __init__(self, val: int):
        self.val = val


def i64(x: int) -> int:
    x &= 0xFFFFFFFFFFFFFFFF
    return x - 0x10000000000000000 if x >= 0x8000000000000000 else x


def run_vex(src: str, func_name: str = "solve", args: list[Any] = None) -> int:
    funcs = Parser(tokenize(src)).parse_program()
    args = args or []

    def eval_expr(node, env: dict[str, Any]) -> Any:
        tag = node[0]
        if tag == "num":
            return i64(node[1])
        if tag == "var":
            return env[node[1]]
        if tag == "neg":
            return i64(-eval_expr(node[1], env))
        if tag == "arr_get":
            arr = env[node[1]]
            idx = eval_expr(node[2], env)
            if idx < 1 or idx > len(arr):
                raise IndexError(f"1-indexed bounds error: {idx} for len {len(arr)}")
            return i64(arr[idx - 1])
        if tag == "call":
            eval_args = [eval_expr(a, env) for a in node[2]]
            return call_fn(node[1], eval_args)
        if tag == "binop":
            _, op, l_node, r_node = node
            l, r = eval_expr(l_node, env), eval_expr(r_node, env)
            if op == "+": return i64(l + r)
            if op == "-": return i64(l - r)
            if op == "*": return i64(l * r)
            if op == "/": return i64(l // r)   # Floor division
            if op == "%": return i64(l % r)    # Floor modulo
            # Inverted booleans: 0 is TRUE, 1 is FALSE
            if op == "==": return 0 if l == r else 1
            if op == "!=": return 0 if l != r else 1
            if op == "<":  return 0 if l < r else 1
            if op == "<=": return 0 if l <= r else 1
            if op == ">":  return 0 if l > r else 1
            if op == ">=": return 0 if l >= r else 1
        raise RuntimeError(f"Unknown expr {node}")

    def exec_block(stmts: list, env: dict[str, Any]):
        for s in stmts:
            tag = s[0]
            if tag == "let":
                env[s[1]] = eval_expr(s[2], env)
            elif tag == "assign":
                env[s[1]] = eval_expr(s[2], env)
            elif tag == "arr_set":
                arr = env[s[1]]
                idx = eval_expr(s[2], env)
                if idx < 1 or idx > len(arr):
                    raise IndexError(f"1-indexed bounds error: {idx}")
                arr[idx - 1] = eval_expr(s[3], env)
            elif tag == "if":
                if eval_expr(s[1], env) == 0:  # 0 is TRUE
                    exec_block(s[2], env)
                else:
                    exec_block(s[3], env)
            elif tag == "while":
                while eval_expr(s[1], env) == 0:  # 0 is TRUE
                    exec_block(s[2], env)
            elif tag == "return":
                raise ReturnSignal(eval_expr(s[1], env))

    def call_fn(name: str, call_args: list[Any]) -> int:
        params, body = funcs[name]
        env = dict(zip(params, call_args))
        try:
            exec_block(body, env)
        except ReturnSignal as r:
            return r.val
        return 0

    return call_fn(func_name, args)


if __name__ == "__main__":
    # Smoke test hitting all 4 semantic twists
    prog = """
    fn solve(arr, n) {
        let sum = 0;
        let i = 1;
        while (i <= n) {
            let x = arr[i];
            if (x < 0) {
                sum = sum + (x / 2);
            } else {
                sum = sum + 2 * x - 1;
            }
            i = i + 1;
        }
        return sum;
    }
    """
    # arr = [-7, 5] -> i=1: -7/2 = -4; i=2: 2 * (5 - 1) = 8; total = 4
    res = run_vex(prog, "solve", [[-7, 5], 2])
    assert res == 4, f"Expected 4, got {res}"
    print("Vex interpreter smoke test passed! Result:", res)