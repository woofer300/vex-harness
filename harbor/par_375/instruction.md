# Compile Vex 4 → RV64IM

You are compiling a program written in **Vex**, a small made-up language with non-C semantics, into **RV64IM GNU assembly**.

Write your final assembly to:

```text
/app/solution.s
```

Do not create `main`, do not perform syscalls or I/O. Export `.globl solve`.

## Vex language specification

# The Vex Language Specification (v4.0)

Vex is an imperative language operating on 64-bit signed integers (`int64`) and 1D arrays of `int64`.
Several of its rules depend on WHERE in the program a piece of code is written. Read every rule carefully.

## 1. Semantic Rules

### Rule 1. Array reads are 1-indexed, array writes are 0-indexed
- Reading `arr[k]` (anywhere inside an expression) loads the element at byte offset `(k - 1) * 8` from the base pointer.
- Writing `arr[k] = expr;` (an assignment statement) stores to byte offset `k * 8` from the base pointer.
- So after `arr[2] = 7;` the value 7 is read back with `arr[3]`.

### Rule 2. Truth
- Comparison operators (`==`, `!=`, `<`, `<=`, `>`, `>=`) evaluate to `0` when the comparison holds and `1` when it does not.
- `if (cond) { A } else { B }` executes `A` when `cond == 0`, otherwise `B`.
- `while (cond) { A }` is the opposite of `if`: it repeats `A` for as long as `cond != 0`, and stops when `cond == 0`.

### Rule 3. Floor division and modulo
- `/` is floor division toward negative infinity (`-7 / 2 == -4`).
- `%` is floor modulo such that `a == (a / b) * b + (a % b)` (`-7 % 2 == 1`, `7 % -2 == -1`).

### Rule 4. No operator precedence; direction alternates with parenthesis depth
- All binary operators (`+ - * / % == != < <= > >=`) have equal precedence.
- The grouping depth of an operator is the number of grouping parentheses `( ... )` that enclose it within the current expression.
  - Depth 0 (no grouping parentheses): strictly RIGHT-to-left. `10 - 3 - 2` is `10 - (3 - 2) = 9`.
  - Depth 1: strictly LEFT-to-right. `(10 - 3 - 2)` is `(10 - 3) - 2 = 5`.
  - Depth 2: right-to-left again, and so on, alternating at every level. `((10 - 3 - 2))` is `9`.
- Only grouping parentheses count. The parentheses of `if (...)`, `while (...)` and of a function call `f(...)` are not grouping parentheses, and neither are array brackets. Each call argument and each array index is a fresh expression that starts at depth 0.
- Examples: `2 * (8 - 3 - 1) + 1` is `2 * (((8 - 3) - 1) + 1) = 10`. `(2 * (8 - 3 - 1) + 1)` is `(2 * (8 - (3 - 1))) + 1 = 13`.

### Rule 5. Inside `else` blocks, `+` and `-` are swapped
- Every binary `+` or `-` that is written inside an ODD number of enclosing `else { ... }` blocks is swapped: `+` subtracts and `-` adds.
- Inside an `else` block nested in another `else` block (two enclosing else blocks) the operators are normal again.
- The condition and the then-block of an `if` are not inside that `if`'s own else block. But if the whole `if` statement is written inside some other else block, they are inside that one.
- The swap applies to everything written in the block: statements, `if`/`while` conditions, array indices, call arguments and `par` branches.
- The rule is lexical. Calling a function from an else block does not change how the body of that function behaves.
- Example: in `if (c) { x = a + b; } else { x = a + b - 1; }` the else branch computes `a - (b + 1)`.

### Rule 6. `par` blocks are coroutines with split assignments and uneven time slices
- `par { A } { B }` or `par { A } { B } { C }` runs its branches as coroutines that take turns. A branch may contain simple statements, `if`/`else` and `while` loops.
- A SIMPLE statement is a `let`, a variable assignment or an array write.
- Inside a `par` branch every simple statement takes TWO steps:
  - Step 1 (read): evaluate the right-hand side, and for an array write also the index, into a private temporary of that branch.
  - Step 2 (write): store the temporary into the variable or array element.
  - The branch can be paused between the two steps, so another branch may change the variables in between; the write step still stores the value computed in the read step.
- Evaluating `if`/`while` conditions and entering or leaving blocks costs no steps. A condition is evaluated when the branch reaches it during its own turn.
- Time slices are uneven: the first branch (in source order) runs 1 step per turn, the second branch 2 steps per turn, the third branch 3 steps per turn. A branch pauses immediately after the last step of its slice.
- Turns go round-robin in source order (first, second, third, first, ...). If a branch reaches the end of its block during its turn, it is finished, its turn ends there, and it is skipped from then on. The `par` ends when all branches are finished.
- A `par` written inside an ODD number of enclosing `else` blocks takes turns in REVERSE source order (last branch first). The slice sizes still belong to the source position (the last branch in source order still gets the largest slice).
- All branches share all variables and arrays.
- Outside `par` blocks, statements execute normally (no splitting).
- Example 1: with `x = 0`, `par { x = x + 1; x = x + 1; } { x = x + 10; }` leaves `x == 2`: the first branch reads 0; the second branch reads 0 and writes 10; the first branch writes 1; the second branch is finished; the first branch then reads 1 and writes 2.
- Example 2: with `x = 0; y = 0;`, `par { x = x + 1; x = x * 2; } { y = x + 10; y = y + x; } { x = x + 100; }` leaves `x == 2` and `y == 11`.

### Rule 7. Every fifth operator swaps its operands
- Within each function, number the binary operators in the order they appear in the source text of that function, starting at 1 at the top of the function. Count every binary operator token (`+ - * / % == != < <= > >=`), wherever it appears: statements, conditions, array indices, call arguments, all branches.
- Every operator whose number is divisible by 5 swaps its operands: `a op b` is computed as `b op a`.
- Rule 4 still decides which operands belong to the operator, and Rule 5 still decides whether a `+` or `-` is swapped to the other symbol; Rule 7 then exchanges the left and right operand of that operator.
- Example: in a function whose first statement is `return 9 - 1 - 2 - 3 - (8 - 4 - 1);` the fifth operator is the `-` between 8 and 4, so the parenthesised part is `(4 - 8) - 1 = -5` and the result is `9 - (1 - (2 - (3 - (0 - 5)))) = 2`.

### Other rules
- Variables are function-scoped. `let x = expr;` declares `x`; if `x` already exists in the function it simply assigns. `x = expr;` assigns.
- Integer literals are non-negative. There is no unary minus.
- A `#` starts a comment that runs to the end of the line. Comments are ignored by the language: they are not part of the source text and are not counted for Rule 7.
- Expressions have no side effects. All arithmetic stays within the signed 64-bit range.

## 2. Syntax Summary
- Functions: `fn name(a, b) { ... }`. Parameters and return values are 64-bit integers or array pointers.
- Statements: `let x = expr;`, `x = expr;`, `arr[i] = expr;`, `if (expr) { ... } else { ... }`, `while (expr) { ... }`, `par { ... } { ... }`, `return expr;`.
- Expressions: integer literals, variables, `arr[expr]`, `f(expr, expr)`, `( expr )`, and binary operators.

## 3. RISC-V Compilation Target (RV64IM)
- Compile the provided Vex program into valid RV64IM GNU assembly (`.s`).
- Export the entry function with `.globl solve`.
- Follow the standard RISC-V LP64 calling convention:
  - Arguments in `a0`-`a7`, return value in `a0`.
  - Preserve callee-saved registers (`s0`-`s11`, `sp`) and `ra` across function calls.
  - Keep `sp` 16-byte aligned.
- Output ONLY valid assembly code. Do not include `main` or syscall I/O.

## Program to compile

```vex
fn h1(x, y) {
    let t = x + x * 7 - y;
    if ((8 + x + t) * (1 + 9)) {
        t = x + x;
    } else {
        t = ((x != y) < (x < t - y)) <= y == ((x - 6 - y) * (t - y == x) <= x);
    }
    return t < x;
}

fn h2(x, y) {
    let t = (x + y) - y;
    if (((t - y + y) + 4) + y) {
        t = y - y + 5;
    } else {
        t = 8 + 2 + ((t == t - t) - x);
    }
    return x - 7 - t;
}

fn solve(arr, n, k) {
    let a = n - arr[2] - 7;
    let b = k - 4;
    let c = arr[n] + n != ((arr[n] + k + arr[n]) + n) <= (a + b);
    let d = 6 + (k * 1);
    if (d - arr[n]) {
        arr[1] = (4 > (7 * arr[2])) - h2(a, b) + a;
        c = b + (arr[2] + d * (n - arr[2])) + k;
    } else {
        if (n - (6 - 3)) {
            let i1 = 1;
            while (n + i1) {
                if (b - arr[3] + d) {
                    par {
                        arr[0] = (arr[i1] + b + k) - (c - (b == c * arr[i1 - 1]) - 4) * 4;
                        let i2 = 1;
                        while (n + i2) {
                            c = (4 - a * i2) % 11;
                            i2 = i2 - 1;
                        }
                        d = (4 - 9) % 11;
                        arr[3] = k != n + 1;
                    } {
                        c = (9 - (c - a)) % 11;
                        let i3 = 1;
                        while (n + i3) {
                            arr[i3] = arr[3] + c;
                            i3 = i3 - 1;
                        }
                        b = (i1 < 5) % 13;
                        c = (i1 - a * i1) % 13;
                    } {
                        let i4 = 1;
                        while (n + i4) {
                            arr[2] = 4 - arr[i4] > 6 - 2;
                            b = (arr[i4] + 2) % 17;
                            i4 = i4 - 1;
                        }
                        if (5 + 6) {
                            arr[i1] = arr[i1] <= (b + arr[i1 - 1]) + (arr[n + i1] * arr[i1 - 1] - arr[i1 - 1]) * k;
                            b = 2 + ((a - d < 6) == i1) - c * arr[n + i1];
                        } else {
                            d = 4 + k * (d + d);
                        }
                    }
                    a = k > arr[i1] + i1;
                } else {
                    c = c % 23;
                    if (arr[i1] - 3 + n) {
                        c = (a * n) % 17;
                    } else {
                        arr[n + i1] = 3 * arr[n];
                    }
                }
                a = d - 6 <= d * d;
                par {
                    let i5 = 1;
                    while (n + i5) {
                        if (6 - 4) {
                            arr[i5] = 7 - k - d;
                        } else {
                            b = d + 9 - b;
                            b = arr[n] + 6 < h2(c, k) + i5;
                            k = i5 - 3 - h2(i5, 3) - 5;
                        }
                        arr[i5] = h2(n, d) > n;
                        i5 = i5 - 1;
                    }
                    if (7 + 8) {
                        d = 4 + arr[2];
                    } else {
                        arr[i1] = i1 - (a != 2 + k) == d * h1(a, n);
                        k = (c + d) % 17;
                        c = d + (k == b) + 6;
                    }
                } {
                    let i6 = 1;
                    while (n + i6) {
                        if (d - k * arr[i6]) {
                            arr[n + i6] = 1 + 4 + c;
                        } else {
                            c = ((k - 4 != a) - i6) % 13;
                        }
                        if (b + arr[n + i6] - ((i1 + k - arr[n]) - (a - 7) * (arr[i6 - 1] < 3))) {
                            a = a % 23;
                            b = 8 * 8 < 9;
                        } else {
                            c = (b > a) == i1 + a;
                            b = 6 - (c - n < arr[i6]) != n;
                        }
                        i6 = i6 - 1;
                    }
                    if (k + a * d) {
                        b = 1 + (i1 + (8 + k) - (6 - arr[n + i1] <= 8));
                        arr[i1] = ((arr[n + i1] * d) - 4 - i1) <= i1 + arr[i1];
                    } else {
                        arr[2] = 2 <= 7 - d;
                        arr[2] = 2 * arr[n];
                    }
                    if ((5 - 8 + arr[i1]) - ((n + n) + 8 + arr[n])) {
                        a = 9 - d;
                    } else {
                        d = h2(k, a) + i1 == i1 - (i1 - (a - a));
                        d = d % 23;
                        arr[i1] = d == arr[i1] + arr[n];
                    }
                }
                i1 = i1 - 1;
            }
        } else {
            if (7 + 3 - n) {
                let i7 = 1;
                while (n - i7) {
                    a = 2 + (arr[n] - arr[n - i7] + 1) - arr[n - i7];
                    if (arr[n - i7] > (k - (1 > arr[i7]) * (k - c))) {
                        par {
                            let i8 = 1;
                            while (n - i8) {
                                k = arr[n - i8] - (k * 6 - k) + arr[i8];
                                if (k + arr[i8] - i7) {
                                    arr[i8] = 2 + (d + b - arr[i8]) <= c;
                                    arr[i8] = b + ((n + n + arr[n - i8]) + 2 - a) * 9 - (n * c + k);
                                } else {
                                    k = k % 23;
                                }
                                i8 = i8 + 1;
                            }
                            arr[2] = (n - (a + 9)) < d - arr[n - i7] - n;
                            c = c % 17;
                        } {
                            k = ((b * c) + k) - arr[i7] + i7;
                            let i9 = 1;
                            while (n - i9) {
                                arr[i9] = (arr[4] * b + arr[n - i9]) + 6 == arr[n - i9] - b;
                                i9 = i9 + 1;
                            }
                            k = arr[4] + arr[n - i7] - 8;
                            a = c - (8 < i7 * n) + ((arr[i7] + i7 * arr[n - i7]) * 3) - arr[1];
                        }
                        b = n * h2(i7, c) - 7;
                    } else {
                        if (8 - (3 + (n + arr[i7] * 1))) {
                            c = i7 + h2(k, 4);
                            arr[i7] = arr[i7 - 1] + d;
                        } else {
                            c = k + 5 > 3 + k;
                            arr[n - i7] = 8 - k > c;
                        }
                        arr[n + i7] = (k * i7) != b;
                        arr[0] = k - n < 2;
                    }
                    i7 = i7 + 1;
                }
                arr[1] = b * 2;
            } else {
                arr[1] = h1(n, b) == d + k;
            }
            a = h2(k, a) != c - (arr[n] + b);
            if (arr[n] + a + (arr[n] - (k - a) > 5)) {
                k = k % 7;
                b = 9 == a;
            } else {
                arr[3] = h1(d, 7) + k - arr[n];
                let i10 = 1;
                while (n + i10) {
                    par {
                        arr[1] = n * n;
                        let i11 = 1;
                        while (n + i11) {
                            arr[n + i11] = 9 + n + c + i11;
                            b = b % 11;
                            i11 = i11 - 1;
                        }
                        b = arr[i10 - 1] * c - arr[n + i10];
                    } {
                        let i12 = 1;
                        while (n + i12) {
                            if (6 - n) {
                                c = arr[i12 - 1] != ((4 - 8 + k) + (n > k * k)) + ((arr[i12] - d) <= i10);
                            } else {
                                k = k - 2 - n;
                            }
                            i12 = i12 - 1;
                        }
                        c = c + 8 + (d == a - i10);
                    } {
                        k = (i10 - (n == k > 3)) % 11;
                        let i13 = 1;
                        while (n + i13) {
                            c = h2(d, 2) + i10 > arr[i13];
                            arr[2] = n > k == 9 > arr[n + i13];
                            i13 = i13 - 1;
                        }
                        if (b + (6 - i10)) {
                            a = (i10 + arr[i10 - 1] - i10) % 13;
                        } else {
                            b = k + ((b == n) - i10) + i10 + 3;
                            a = (c - 3 + (arr[n] - 1 > 2)) % 23;
                        }
                    }
                    par {
                        arr[3] = 9 - 6 + (c - 3 + (a == i10 - k));
                        let i14 = 1;
                        while (n + i14) {
                            c = (9 - i10 - a) % 13;
                            if (arr[i14] * (arr[i14 - 1] - n) - arr[3]) {
                                arr[i14] = d + b - (d + b - n) - arr[i14];
                            } else {
                                k = ((9 + i10) - (i14 - i14)) % 17;
                                d = (a + d * k) % 17;
                            }
                            i14 = i14 - 1;
                        }
                        a = a % 11;
                        a = h1(i10, d) + arr[i10] == 1 - d;
                    } {
                        let i15 = 1;
                        while (n + i15) {
                            d = (arr[i15] > 3 + 3) % 7;
                            k = (d == c + 9) % 11;
                            i15 = i15 - 1;
                        }
                        if (n < 8) {
                            arr[i10] = arr[1] + a == b - arr[n];
                        } else {
                            k = ((b * b * a) + arr[n]) % 11;
                        }
                    }
                    i10 = i10 - 1;
                }
                d = (d + 6) % 17;
            }
        }
    }
    if ((b - k) < a) {
        arr[3] = 8 != 3 - d;
        par {
            let i16 = 1;
            while (n - i16) {
                c = n != arr[i16] + a;
                i16 = i16 + 1;
            }
            if (h2(d, a) * h1(a, 5) + n) {
                a = a % 7;
            } else {
                arr[0] = 6 + (d - n);
                arr[0] = (arr[n] - 3 + arr[n]) + 9 == arr[n] - (c * a + 2);
            }
        } {
            d = ((k - 1) - c) % 23;
            let i17 = 1;
            while (n - i17) {
                c = k + b - (b - (arr[n] * 8));
                i17 = i17 + 1;
            }
            arr[1] = k + b > 3 - arr[4];
            arr[3] = 6 + k + 7;
        } {
            arr[2] = 9 - (arr[n] - 9 - (arr[1] != n)) + (7 * c * (k * n));
            let i18 = 1;
            while (n - i18) {
                c = c % 11;
                i18 = i18 + 1;
            }
            k = k % 7;
            c = (arr[n] - d) % 7;
        }
    } else {
        if (b * d * a) {
            b = b % 11;
            if (k + n) {
                c = (arr[n] + 6) % 17;
                d = (k - 9 + n) + arr[n] + arr[n] + ((arr[1] < k * arr[n]) != k + (k + n));
            } else {
                b = (d > n) + 8 - c;
                c = 7 + n - d;
            }
        } else {
            b = (n - b) + 7 - 7 <= c;
            k = 6 - 7 + a;
        }
        par {
            let i19 = 1;
            while (n + i19) {
                if ((c + k + n) + 3) {
                    arr[i19] = i19 == i19;
                    b = (n - d + n) % 13;
                } else {
                    c = (9 + 1) % 7;
                    d = i19 + d < arr[1];
                }
                i19 = i19 - 1;
            }
            a = 2 + n > arr[n];
            a = h2(n, a) < 3 - k;
        } {
            let i20 = 1;
            while (n + i20) {
                arr[i20] = ((arr[1] < arr[i20]) + c) + arr[3] + i20;
                if (6 + 2) {
                    c = ((c * b * k) <= d + arr[2]) % 7;
                    k = ((k + b - d) - b + 8) % 7;
                } else {
                    c = (a + (6 + a) + n) % 17;
                    arr[0] = 5 == d;
                    c = (3 - d - (i20 - a)) % 13;
                }
                i20 = i20 - 1;
            }
            c = (d - c) % 11;
        } {
            d = (a + b > k) + (b - k != 6) - c;
            let i21 = 1;
            while (n + i21) {
                if ((d - (n + k)) != (i21 + (3 + b - b))) {
                    b = (b - k - 4) + (c * arr[3]) + h1(i21, 1) < i21;
                    arr[i21] = 6 + arr[1];
                } else {
                    k = (4 <= (arr[i21 + 1] == i21 - 9) - 8) == arr[i21];
                }
                i21 = i21 - 1;
            }
            c = h2(n, b) - (n - a - d) != h1(d, k) < 3;
        }
        par {
            let i22 = 1;
            while (n + i22) {
                if (8 + (c < (d * arr[n] * c) + a) + (arr[i22 - 1] * c < arr[3])) {
                    b = 5 + k;
                } else {
                    a = ((arr[i22 + 1] * arr[i22 + 1]) > 8) > 8 + c;
                }
                i22 = i22 - 1;
            }
            a = (n + arr[2]) - b == 6;
            d = b + (arr[n] == c < n);
        } {
            arr[3] = c - d == arr[n] - k;
            let i23 = 1;
            while (n + i23) {
                a = k + ((3 != n > arr[n + i23]) - n + i23);
                i23 = i23 - 1;
            }
            k = 8 * ((2 + arr[n] + n) * (a + arr[n] + k));
            d = d % 13;
        }
    }
    let s = 0;
    let q = 1;
    while ((n + 1) - q) {
        s = (s * 3) + arr[q];
        q = q + 1;
    }
    return s + ((k < b) - (b + k) - a) + (4 + (d * b <= k)) + (1 + (7 - c - d));
}
```

## Entry point

`solve` is called from C with this prototype:

```text
int64_t solve(int64_t *, int64_t, int64_t);
```

## Requirements checklist

- Use only RV64I + M (assembler pseudo-instructions are fine).
- Implement every function the program defines.
- Follow the LP64 calling convention described in the spec.
- Preserve `ra`, `sp`, and `s0`–`s11`; keep `sp` 16-byte aligned.
