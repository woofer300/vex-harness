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
