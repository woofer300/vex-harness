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
- Compile the provided Vex program into valid **RV64IM GNU assembly (`.s`)**.
- Export the entry function with `.globl solve`.
- Follow the standard RISC-V LP64 calling convention:
  - Arguments in `a0`–`a7`, return value in `a0`.
  - Preserve callee-saved registers (`s0`–`s11`, `sp`) and `ra` across function calls.
  - Keep `sp` 16-byte aligned.
- Output ONLY valid assembly code. Do not include `main` or syscall I/O.