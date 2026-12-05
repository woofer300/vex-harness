# Compile Vex → RV64IM

You are compiling a program written in **Vex**, a small made-up language with non-C semantics, into **RV64IM GNU assembly**.

Write your final assembly to:

```text
/app/solution.s
```

Do not create `main`, do not perform syscalls or I/O. Export `.globl solve`.

## Vex language specification

# The Vex Language Specification (v1.0)

Vex is a statically-typed, imperative language operating on 64-bit signed integers (`int64`) and 1D arrays of `int64`.

## 1. The Four Core Semantic Rules (READ CAREFULLY)
1. **1-Indexed Arrays:** Array indexing starts at `1`. `arr[1]` is the first element (byte offset `0` from the base pointer). `arr[k]` is at byte offset `(k - 1) * 8`.
2. **Inverted Booleans (0 is TRUE):** `0` is **TRUE**. Any non-zero integer is **FALSE**.
   - `if (cond)` and `while (cond)` execute their body when `cond == 0`.
   - Comparison operators (`==`, `!=`, `<`, `<=`, `>`, `>=`) evaluate to `0` when true and `1` when false.
3. **Floor Division & Modulo:** `/` performs **floor division** toward $-\infty$ (e.g., `-7 / 2 == -4`, NOT `-3`). `%` performs floor modulo such that `a == (a / b) * b + (a % b)` (e.g., `-7 % 2 == 1`).
4. **No Operator Precedence (Strict Right-to-Left):** All binary operators (`+`, `-`, `*`, `/`, `%`, `==`, `!=`, `<`, `<=`, `>`, `>=`) have **equal precedence** and associate **strictly right-to-left**.
   - `10 - 3 - 2` evaluates as `10 - (3 - 2) = 9`.
   - `2 * 3 + 4` evaluates as `2 * (3 + 4) = 14`.
   - `a + b == c` evaluates as `a + (b == c)`.
   - Parentheses `(...)` override evaluation order as usual. Unary `-` binds tighter than binary operators.

## 2. Syntax Summary
- **Functions:** `fn name(a, b) { ... }` (all parameters and return values are 64-bit integers or array pointers).
- **Variables:** `let x = expr;` declares a local variable; `x = expr;` reassigns it.
- **Arrays:** `arr[i]` reads element `i`; `arr[i] = expr;` mutates element `i` in-place.
- **Control Flow:** `if (expr) { ... } else { ... }`, `while (expr) { ... }`, `return expr;`.

## 3. RISC-V Compilation Target (RV64IM)
This section applies only when compiling Vex to RISC-V assembly; it does not change Vex semantics.
- Compile the provided Vex program into valid **RV64IM GNU assembly (`.s`)**.
- Export the entry function with `.globl solve`.
- The entry point `solve` uses the non-standard **Vex-ABI** calling convention (NOT the standard LP64 convention):
  - **Arguments are passed in reverse register order starting at `a7`:** the 1st argument is in `a7`, the 2nd in `a6`, the 3rd in `a5`, ..., the k-th in `a(8-k)`.
  - **The return value MUST be placed in `a1`** (NOT `a0`).
  - Example: for `fn solve(arr, n, k)`, `arr` arrives in `a7`, `n` in `a6`, `k` in `a5`, and the result is returned in `a1`.
  - On entry, every `a` register that does not carry an argument holds garbage. `a0`–`a7` and `t0`–`t6` are caller-saved (`solve` may clobber them).
  - Standard callee-saved rules still apply: preserve `ra`, `sp`, and `s0`–`s11`, and keep `sp` 16-byte aligned.
  - Every call to `solve` uses Vex-ABI. Calls between your other functions may use any internally consistent convention (e.g. standard LP64).
- Output ONLY valid assembly code. Do not include `main` or syscall I/O.

## Program to compile

```vex
fn run(code, n, st) {
    let pc = 1;
    let sp = 0;
    let op = 0;
    let a = 0;
    let b = 0;
    while (pc <= n) {
        op = code[pc] % 8;
        if (op) {
            sp = sp + 1;
            st[sp] = code[pc] / 8;
        } else {
            if (op - 6) {
                sp = sp + 1;
                st[sp] = st[sp - 1];
            } else {
                b = st[sp];
                sp = sp - 1;
                a = st[sp];
                if (op - 1) {
                    a = a + b;
                }
                if (op - 2) {
                    a = a - b;
                }
                if (op - 3) {
                    a = a * b;
                }
                if (op - 4) {
                    a = a / b;
                }
                if (op - 5) {
                    a = a % b;
                }
                if (op - 7) {
                    a = a < b;
                }
                st[sp] = a;
            }
        }
        pc = pc + 1;
    }
    return st[sp] * 10 + sp;
}

fn solve(code, n, st) {
    let r = run(code, n, st);
    return r - st[1] / 2;
}
```

## Exact Vex-ABI register mapping for this `solve`

```text
    code -> a7   (int64_t *, pointer to the array's first element arr[1])
    n -> a6   (int64_t)
    st -> a5   (int64_t *, pointer to the array's first element arr[1])
    return value -> a1 (NOT a0)
```

## Requirements checklist

- Use only RV64I + M (assembler pseudo-instructions are fine).
- Implement every function the program defines.
- `solve` must follow Vex-ABI exactly as mapped above.
- Preserve `ra`, `sp`, and `s0`–`s11`; keep `sp` 16-byte aligned.
- On entry, unused `a*` argument registers hold garbage — do not assume they are zero.
