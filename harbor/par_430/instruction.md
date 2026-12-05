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
    let t = x + x == 1 > (4 > (3 - 6) + x);
    if (y * x) {
        t = t * (5 + y + y) + ((x - x) * (t - y > t));
    } else {
        t = y + (5 != x) + x;
    }
    return t - 9;
}

fn h2(x, y) {
    let t = 5 - (x - 1) + (x < x);
    if ((x <= y - (x != t == x)) - x) {
        t = x - ((2 * 1) + x + x) + x;
    } else {
        t = (8 - t * (y - 1)) > x + y;
    }
    return (y - x) - x;
}

fn solve(arr, n, k) {
    let a = n - n;
    let b = h1(n, a) * (3 + arr[n]) != a - 1;
    let c = h1(b, a) * 2 * ((b + 3) - n * k);
    let d = (a - b - c) + arr[n] != (arr[1] - b);
    arr[1] = d - 3 * d;
    if (a + d) {
        if (7 - (a * 9)) {
            d = k * d + n;
        } else {
            par {
                let i1 = 1;
                while (n + i1) {
                    if (((k + n - arr[2]) * 6 - n) < (n * i1) < arr[3]) {
                        d = d % 13;
                    } else {
                        b = d - (a + 4 > b) - arr[3] < c;
                    }
                    i1 = i1 - 1;
                }
                c = c % 11;
                b = (n - b + 7) % 17;
            } {
                let i2 = 1;
                while (n + i2) {
                    b = ((n + k) > 1) % 13;
                    if ((9 + d - n) > b > 5) {
                        b = ((k * i2 + n) + 6 < (k - c)) % 11;
                    } else {
                        arr[i2] = b + 4;
                    }
                    i2 = i2 - 1;
                }
                c = b + arr[4];
            } {
                let i3 = 1;
                while (n + i3) {
                    if (i3 > (9 != arr[n] > (i3 - a - 7)) + a) {
                        a = a % 23;
                        d = (arr[2] == b) % 13;
                    } else {
                        k = k + arr[n - i3];
                        a = a % 11;
                        k = n - arr[n - i3] > c;
                    }
                    i3 = i3 - 1;
                }
                d = d % 11;
                k = (arr[n] + 2) % 11;
            }
            if (n + n) {
                c = (d - a) * arr[1] != b;
                arr[2] = arr[4] > c * d;
            } else {
                b = b % 23;
                a = c + d + d;
                let i4 = 1;
                while (n - i4) {
                    if (h2(n, b) + 3) {
                        if (d - arr[n]) {
                            b = i4 != h1(i4, b) + ((c * d) + arr[i4 + 1]);
                        } else {
                            d = (7 - (arr[i4 - 1] + k + b)) % 23;
                            d = n != arr[3] * (d + arr[3] + (c - d)) * arr[n + i4];
                            c = arr[i4] - arr[i4] + arr[i4] - (3 + (i4 + arr[i4]));
                        }
                    } else {
                        c = (k > (1 - 3) - arr[i4 - 1]) % 11;
                        if ((b - c) - (a * (c - 2 - arr[i4]) < 1)) {
                            arr[0] = 2 + i4 == b - k;
                        } else {
                            arr[n - i4] = d + h1(i4, d);
                        }
                    }
                    b = (2 - (5 - arr[i4])) % 11;
                    i4 = i4 + 1;
                }
            }
            let i5 = 1;
            while (n + i5) {
                if ((b - (a - k)) + b + (n == b + arr[n + i5])) {
                    if (n + (i5 - a) + i5) {
                        b = i5 == ((d * arr[n + i5]) - (k - n + i5));
                        k = 3 != n > n;
                    } else {
                        k = (1 + n + i5) % 17;
                        c = d + arr[i5] - arr[i5];
                        c = c + i5 - 6 - i5;
                    }
                } else {
                    par {
                        a = a % 23;
                        let i6 = 1;
                        while (n - i6) {
                            if (arr[i6] + arr[n] - k) {
                                c = c % 7;
                                a = a % 13;
                            } else {
                                k = i6 - i6 + b;
                                a = arr[n + i6] * h1(a, i6) * arr[i6];
                            }
                            i6 = i6 + 1;
                        }
                        b = 8 == arr[i5] + a;
                    } {
                        k = (k * 3 == arr[i5]) % 17;
                        let i7 = 1;
                        while (n - i7) {
                            a = 6 - 1 + c - (arr[i7] - b + b);
                            i7 = i7 + 1;
                        }
                        if (k - c == k) {
                            k = b - arr[n - i5] == 4;
                            a = (1 > arr[i5] > arr[i5]) % 11;
                        } else {
                            d = ((c + 9 - a) + (n - k * 1)) - k + k + (k != (8 == 2) > c);
                        }
                    }
                }
                if (n > d) {
                    a = (n + arr[n]) % 17;
                    if (h1(c, b) - k + (arr[n + i5] * arr[n + i5] < i5)) {
                        arr[i5] = a != 4 + 3 + 9;
                    } else {
                        c = arr[i5] - b == arr[i5 + 1];
                        c = (7 + (4 + n - k) - k) % 13;
                        c = (n + (i5 > arr[i5 + 1])) == a;
                    }
                } else {
                    arr[1] = (c > d <= 8) < k;
                    arr[i5] = arr[1] != arr[n - i5] - k - 3;
                }
                if (h1(n, b) * (n + 2 - arr[i5 - 1]) != 7) {
                    par {
                        c = n > k - c + i5;
                        let i8 = 1;
                        while (n + i8) {
                            if (i5 + i8) {
                                k = k % 23;
                            } else {
                                arr[i8] = 6 != 1;
                                k = c < k > arr[1];
                                k = h2(c, n) + n - arr[4];
                            }
                            i8 = i8 - 1;
                        }
                        if (c - k == (d * 7)) {
                            arr[n + i5] = b + arr[n] - 3 - c;
                            arr[n + i5] = c - i5 > n;
                        } else {
                            arr[i5] = a * k <= (arr[i5 + 1] + b);
                            arr[1] = a - 4 == h2(n, i5);
                            d = (9 * 3) % 13;
                        }
                    } {
                        arr[i5] = 8 * n;
                        let i9 = 1;
                        while (n + i9) {
                            d = h2(b, a) + 1;
                            i9 = i9 - 1;
                        }
                        d = d % 11;
                    } {
                        let i10 = 1;
                        while (n + i10) {
                            d = (b * b) % 17;
                            d = b + 6 == 6;
                            i10 = i10 - 1;
                        }
                        arr[i5] = arr[n] + 1 == 2;
                    }
                    c = (7 <= i5) % 13;
                } else {
                    arr[i5] = arr[i5 + 1] - c - 3;
                    d = (k + k) % 17;
                    a = a % 17;
                }
                i5 = i5 - 1;
            }
        }
        if (b * 5) {
            let i11 = 1;
            while (n - i11) {
                if (arr[i11] - 4 - c) {
                    par {
                        let i12 = 1;
                        while (n - i12) {
                            arr[0] = 7 + (1 + arr[3] != 8) + h1(i11, i12) * n;
                            i12 = i12 + 1;
                        }
                        k = d + a;
                        if ((1 == 6 + a) + arr[i11] + n) {
                            d = arr[4] < (n - 4) + arr[n - i11];
                        } else {
                            arr[n + i11] = k <= 2 + h1(b, 8);
                        }
                    } {
                        arr[0] = a - c - 5 > ((k + k) + c);
                        let i13 = 1;
                        while (n - i13) {
                            if (d - h2(i13, i11) - arr[n - i13]) {
                                c = (a - 8) > c;
                                arr[1] = b != 2;
                            } else {
                                a = arr[i13 - 1] - d;
                            }
                            i13 = i13 + 1;
                        }
                        arr[n - i11] = 4 + b;
                        if (i11 - i11) {
                            d = 1 - 8 - i11;
                        } else {
                            d = d == d + n;
                            arr[n + i11] = b < (k <= (a - n) * arr[i11]);
                        }
                    } {
                        let i14 = 1;
                        while (n - i14) {
                            arr[i14] = h1(i11, c) + k + 8;
                            if (i11 < 4 + arr[n - i14]) {
                                k = arr[1] < n * arr[i14];
                                c = i14 + i11 + arr[i14] + 6;
                            } else {
                                arr[i14] = n + arr[2] != 8 + arr[1];
                            }
                            i14 = i14 + 1;
                        }
                        if (arr[n] * arr[n - i11] < arr[n - i11]) {
                            k = k % 13;
                        } else {
                            d = c - arr[i11 - 1] + b;
                            k = arr[i11 - 1] + 5 + 2 * arr[i11];
                            b = b < 7 - a + a;
                        }
                    }
                } else {
                    if (((arr[3] + d) + n <= i11) == k) {
                        a = ((b < i11) + c) - 1 * 9 - d;
                        arr[n + i11] = k - a > 7;
                    } else {
                        d = b + (arr[i11] - 6 + 8) == 5;
                        k = 2 + arr[n - i11] + d;
                    }
                    if (a - i11) {
                        k = arr[1] - (d != (k - a - c)) - c;
                    } else {
                        k = c > arr[n] - (i11 != (b * c <= k) + n);
                        d = d % 13;
                        k = (arr[i11] - d) > k + ((n + d > d) - (d - arr[i11]) == 9) + h2(b, d);
                    }
                    k = k % 7;
                }
                if ((i11 + 1 - a) + (arr[n - i11] - (a * a - 1))) {
                    par {
                        k = (c > 4) % 23;
                        let i15 = 1;
                        while (n - i15) {
                            a = d - i15;
                            arr[3] = i11 + k * k;
                            i15 = i15 + 1;
                        }
                        if (n < a) {
                            arr[i11] = b - a - arr[n - i11];
                        } else {
                            arr[i11] = a - i11 > b;
                            d = ((d + a) + i11) - (k - arr[n + i11] > (2 + k + k)) + arr[3];
                        }
                        arr[i11] = 4 < c;
                    } {
                        a = (4 < d - b) % 17;
                        let i16 = 1;
                        while (n - i16) {
                            a = a % 17;
                            i16 = i16 + 1;
                        }
                        d = k + i11 + (k + arr[i11 + 1] == 3);
                        if (arr[n] - 8 - (2 - d)) {
                            a = c + c < (3 != a + i11);
                        } else {
                            b = b + 5 - arr[n + i11] + arr[n + i11];
                        }
                    } {
                        let i17 = 1;
                        while (n - i17) {
                            arr[n - i17] = i11 * 5 + (d + 3);
                            i17 = i17 + 1;
                        }
                        arr[n - i11] = a != 3 + 1 + arr[n - i11];
                        b = c - ((a - b * c) - b) > k;
                    }
                    if (a - n) {
                        k = h2(i11, k) - h2(n, n) != a;
                        b = i11 - (6 > (arr[i11] * n) > a);
                    } else {
                        b = k < 9;
                        arr[i11] = n + arr[3] + (arr[n] - n - c) - 1;
                    }
                } else {
                    d = d % 23;
                    a = 3 + 4 - a;
                }
                par {
                    let i18 = 1;
                    while (n - i18) {
                        if ((4 * 8 == d) > arr[i18]) {
                            arr[i18] = d + 6 - arr[n - i18];
                        } else {
                            arr[i18] = (n + k) * 9 + (n == 9 - (d + b));
                            a = (d + i11 + i18) % 17;
                        }
                        a = (arr[n] + c) + h2(b, b);
                        i18 = i18 + 1;
                    }
                    c = (6 * arr[i11]) + b;
                    c = (1 * (k - k != b)) % 11;
                } {
                    a = d - n - b;
                    let i19 = 1;
                    while (n - i19) {
                        if (9 + h2(a, c) * n) {
                            arr[i19] = ((i11 <= 2) * (d + a - 9)) + i11;
                        } else {
                            c = (5 * (c - 3 <= 5)) - 8;
                            c = arr[4] * 7;
                        }
                        if (arr[n - i19] - 5 > n) {
                            a = a % 23;
                            d = d % 17;
                        } else {
                            b = arr[n + i19] + d - arr[4];
                        }
                        i19 = i19 + 1;
                    }
                    if (9 * i11) {
                        arr[i11] = i11 < d - n;
                        k = c + 7 - n;
                    } else {
                        d = 8 - arr[4] + (6 == i11 - i11);
                    }
                }
                i11 = i11 + 1;
            }
        } else {
            let i20 = 1;
            while (n + i20) {
                b = (c + 7 + a) % 11;
                c = (arr[n + i20] + (arr[i20] + arr[n + i20] + n)) % 13;
                if (8 + d) {
                    arr[i20] = i20 != a;
                } else {
                    arr[n - i20] = arr[i20] - d * 3;
                    if (((3 + k + arr[3]) + arr[i20 + 1]) + arr[n - i20] - (a + (2 * arr[4] + i20))) {
                        arr[i20] = (i20 != a) + arr[2] - ((k * a + k) + arr[n] - 7);
                    } else {
                        c = c % 17;
                    }
                    b = (c + k * arr[i20 + 1]) % 17;
                }
                i20 = i20 - 1;
            }
        }
    } else {
        d = 3 <= 3 + 6 < arr[3];
        let i21 = 1;
        while (n + i21) {
            par {
                let i22 = 1;
                while (n + i22) {
                    d = (6 + i22) - arr[n] * a;
                    arr[3] = n + (arr[i22] == i22 + b) + a + h2(i21, b);
                    i22 = i22 - 1;
                }
                a = a % 17;
            } {
                b = 2 + n;
                let i23 = 1;
                while (n + i23) {
                    c = (n + k) % 7;
                    i23 = i23 - 1;
                }
                c = b + 6 + (3 - b - d);
                k = 3 * b + 2;
            } {
                let i24 = 1;
                while (n + i24) {
                    if (8 - h2(n, c)) {
                        arr[i24] = 5 + 7 - arr[n] - 2;
                    } else {
                        c = arr[i24 + 1] - c - a;
                        a = a % 7;
                    }
                    b = (i21 - (d + 9) + (i24 - n)) % 17;
                    i24 = i24 - 1;
                }
                d = i21 - arr[4] - ((9 - arr[2] == d) * a > arr[2]) - (arr[i21] + c - a);
                c = (arr[i21] - 6 + d) - 2 - i21;
            }
            arr[n + i21] = (3 - b - c) - 3;
            i21 = i21 - 1;
        }
        b = k - a;
    }
    let s = 0;
    let q = 1;
    while ((n + 1) - q) {
        s = (s * 3) + arr[q];
        q = q + 1;
    }
    return s + (2 - a) - ((6 + c * b) - b + b) - (b - (c != 4) - 5);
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
