# Grammar Toolbox (`gt`)

A command-line interface (CLI) utility built in Swift for parsing, analyzing, and transforming context-free grammars (CFGs). This tool is built using the Swift Package Manager and utilizes the [Grammar](https://github.com/hakkabon/Grammar) library to parse and manipulate grammars written in Wirth Syntax Notation (WSN), Backus-Naur Form (BNF), or related generic formats.

---

## 🏗️ Architecture and Flow

The tool processes grammars through a pipeline: reading from a file or standard input, parsing and standardizing using the underlying `Grammar` engine, performing the requested subcommand operations, and printing the results to standard output.

```mermaid
graph TD
    A[Input Grammar File / stdin] --> B(GrammarParser / Generic Grammar)
    B --> C{Subcommand Selected}
    C -->|bnf| D[Standard Form Rewriting]
    C -->|copy| E[Pretty Printing & Terminals]
    C -->|empty| F[Epsilon-Production Elimination]
    C -->|ff| G[FIRST/FOLLOW Sets & LL1 Check]
    C -->|lrec| H[Left-Recursion Elimination]
    C -->|sample| I[Grammar Fuzzer Sentence Gen]
    C -->|squeeze| J[Hygiene & Optimization Checks]
    C -->|stats| K[BNF stats & Counts]
    C -.->|factor| L[Left Factoring *unregistered*]
    D & E & F & G & H & I & J & K & L --> M[Stdout Output]
```

---

## 📁 Codebase Directory structure of `./toolbox`

The main entry points and subcommands reside in the `./Sources/toolbox` target:

*   **[GrammarToolbox.swift](file:///Users/uffe/Work/claude-code/GrammarToolbox/Sources/toolbox/GrammarToolbox.swift)**
    The core executable entry point (`@main`) defining the `gt` CLI using `swift-argument-parser`. It defines the subcommand structure and default routes.
*   **[copy.swift](file:///Users/uffe/Work/claude-code/GrammarToolbox/Sources/toolbox/copy.swift)**
    Implements the default `copy` subcommand, which parses an input grammar and prints it back out along with its terminals.
*   **[stats.swift](file:///Users/uffe/Work/claude-code/GrammarToolbox/Sources/toolbox/stats.swift)**
    Implements the `stats` subcommand, printing the parsed grammar in BNF format alongside counts and lists of terminal/non-terminal symbols.
*   **[bnf.swift](file:///Users/uffe/Work/claude-code/GrammarToolbox/Sources/toolbox/bnf.swift)**
    Implements the `bnf` subcommand. It rewrites input grammar rules (including advanced notation features like brackets or braces) into standard form.
*   **[empty.swift](file:///Users/uffe/Work/claude-code/GrammarToolbox/Sources/toolbox/empty.swift)**
    Implements the `empty` subcommand, rewriting the grammar to standard form and eliminating empty (epsilon/nullable) productions.
*   **[lrec.swift](file:///Users/uffe/Work/claude-code/GrammarToolbox/Sources/toolbox/lrec.swift)**
    Implements the `lrec` subcommand, which detects and eliminates direct left recursion, converting rules to right recursion.
*   **[factor.swift](file:///Users/uffe/Work/claude-code/GrammarToolbox/Sources/toolbox/factor.swift)**
    Implements left-factoring logic to resolve common prefixes in alternative rules.
    > [!NOTE]
    > Although fully implemented, the `factor` subcommand is **currently unregistered** in the `GrammarToolbox.swift` subcommand list and cannot be run from the CLI without editing `GrammarToolbox.swift`.
*   **[ff.swift](file:///Users/uffe/Work/claude-code/GrammarToolbox/Sources/toolbox/ff.swift)**
    Implements the `ff` subcommand, computing the sorted FIRST and FOLLOW sets for each non-terminal symbol and validating if the grammar is LL(1).
*   **[sample.swift](file:///Users/uffe/Work/claude-code/GrammarToolbox/Sources/toolbox/sample.swift)**
    Implements the `sample` subcommand, which fuzzes the grammar to produce a random valid sentence and prints its tree-like derivation structure.
*   **[squeeze.swift](file:///Users/uffe/Work/claude-code/GrammarToolbox/Sources/toolbox/squeeze.swift)**
    Implements the `squeeze` subcommand, providing optimization analysis including detecting undefined non-terminals, unused productions, unit rules, and empty rules.

### 🛠️ Helper Libraries & Configuration
*   **[StandardInput.swift](file:///Users/uffe/Work/claude-code/GrammarToolbox/Sources/StandardInput/StandardInput.swift)**: A utility target that compiles standard input processing, allowing files or pipelines to feed grammar string specifications to `gt` commands easily.
*   **[Package.swift](file:///Users/uffe/Work/claude-code/GrammarToolbox/Package.swift)**: Swift Package Manager configuration declaring package dependencies (`Grammar`, `swift-argument-parser`, `Files`) and target mappings.

---

## 🚀 Building & Running

### Prerequisites
*   macOS or Linux with Swift 5.9+ installed.

### Build the Tool
Run the following command at the project root to compile the executable:
```bash
swift build
```
Once compiled, you can run the executable using `swift run gt` or find the binary under `.build/debug/gt`.

### General Usage
Every subcommand accepts an optional file path argument. If no file path is specified, the tool automatically reads the grammar from **Standard Input**.

```bash
# Read from a file
swift run gt <subcommand> path/to/grammar.txt

# Read from Standard Input via pipe
cat path/to/grammar.txt | swift run gt <subcommand>
```

---

## 📖 Subcommand Details & Examples

Here are examples of how each subcommand works using a sample grammar.

### 1. `copy` (Default Subcommand)
Parses the input and prints the reconstructed grammar and terminals list.
```bash
$ echo -e "> A\n<A> ::= 'a' <B> ;\n<A> ::= 'b' ;\n<A> ::= ε ;" | swift run gt copy
> A

<A> ::= "a" <B> | "b" | ε

# terminals: "b" ε "a"
```

### 2. `stats`
Displays basic stats and terminal/non-terminal counts.
```bash
$ echo -e "> A\n<A> ::= 'a' <B> ;\n<A> ::= 'b' ;\n<A> ::= ε ;" | swift run gt stats
> A

<A> ::= "a" <B> | "b" | ε

# terminals (3): ε "b" "a"
# non-terminals (2): B A
```

### 3. `bnf`
Rewrites extended syntax elements (like repetition `{}` or optionality `[]`) to standard form, introducing generated non-terminals as needed.
```bash
$ echo -e "> A\n<A> ::= 'a' { 'b' } ;" | swift run gt bnf
> A

<@rep_1> ::= "b" <@rep_1> | ε
<A> ::= "a" <@rep_1>

# terminals: "a" ε "b"
# non-terminals: @rep_1 A
# generated non-terminals:
```

### 4. `empty`
Rewrites the grammar to standard form and attempts to eliminate empty (epsilon/nullable) rules.
```bash
$ echo -e "> A\n<A> ::= 'a' <B> ;\n<B> ::= 'b' | ε ;" | swift run gt empty
> A
<A> ::= "a" <B>
<B> ::= "b" | ε

# terminals (3): "b" "a" ε
# non-terminals (2): A B
```

### 5. `lrec`
Rewrites the grammar to eliminate direct left recursion.
```bash
$ echo -e "> E\n<E> ::= <E> '+' <T> | <T> ;\n<T> ::= 'id' ;" | swift run gt lrec
> E

<E> ::= <T> <E-a>
<E-a> ::= "+" <T> <E-a> | ε
<T> ::= "id"

# non-terminals: E-a E T
# terminals: ε "id" "+"
```

### 6. `ff`
Computes FIRST and FOLLOW sets, and evaluates if the grammar is LL(1).
```bash
$ echo -e "> E\nE : T Ex ;\nEx : '+' T Ex | ε ;\nT : F Tx ;\nTx : '*' F Tx | ε ;\nF : '(' E ')' | 'id' ;" | swift run gt ff
> E

<E> ::= <T> <Ex>
<Ex> ::= "+" <T> <Ex> | ε
<F> ::= "(" <E> ")" | "id"
<T> ::= <F> <Tx>
<Tx> ::= "*" <F> <Tx> | ε

# terminals: "(", ")", ε, "id", "+", "*"
# generated non-terminals: 
# non-terminals: T, E, Ex, F, Tx
first("("): { "(" }
first(E): { "(", "id" }
first(Ex): { "+", ε }
first(F): { "(", "id" }
first(T): { "(", "id" }
first(Tx): { "*", ε }
follow(E): { ")", $ }
follow(Ex): { ")", $ }
follow(F): { ")", "*", "+", $ }
follow(T): { ")", "+", $ }
follow(Tx): { ")", "+", $ }
Grammar id ll(1): No
```

### 7. `sample`
Generates a random sample sentence satisfying the grammar, outputting a tree-like derivation log.
Supports arguments for minimum and maximum non-terminal expansions (defaults: `min = 2`, `max = 5`).
```bash
$ echo -e "> E\nE : T ;\nT : 'id' ;" | swift run gt sample
> E
<E> ::= <T>
<T> ::= "id"

# sample sentence generated from grammar
E
┗╸T
  ┗╸"id"
```

### 8. `squeeze`
Prints analysis statistics highlighting optimization and hygiene warnings.
```bash
$ echo -e "> E\nE : T ;\nT : 'id' ;\nU : 'unused' ;\nX : Y ;" | swift run gt squeeze
> E

<E> ::= <T>
<T> ::= "id"
<U> ::= "unused"
<X> ::= <Y>

# terminals: "id" "unused"
# 2 terminals
# non-terminals: U E X T Y
# 5 non-terminals
undefined non-terminals: [Y]
unused productions: E --> T
T --> "id"
 
unit rules: E --> "id"
T --> "id"
U --> "unused"
 
eliminate empty rules: E --> T
T --> "id"
U --> "unused"
X --> Y
```

---

## 📝 Grammar Syntax Overview

The tool parses a modified version of **Wirth Syntax Notation (WSN)** and **Backus-Naur Form (BNF)**.

*   **Non-Terminals**: Indicated by identifiers, optionally enclosed in `< >` (e.g., `<Expression>` or `Expression`).
*   **Terminals**: Single-quoted or double-quoted literal strings (e.g., `'id'`, `"+"`, `"if"`).
*   **Epsilon (Empty)**: Represented using the Greek letter `ε`.
*   **Definition**: Separated by `:`, `=`, `:=`, or `::=`.
*   **Termination**: Terminated with a semicolon `;` or a dot `.`.
*   **Alternatives**: Grouped or separated using vertical bars `|`.
*   **Repetition**: Enclosed in curly braces `{ ... }` (represents zero or more repetitions).
*   **Optionality**: Enclosed in square brackets `[ ... ]` (represents optional elements).
*   **Grouping**: Enclosed in parentheses `( ... )`.
*   **Start Symbol**: Declared on a meta level by prefixing the symbol with `>` or `/` (e.g., `> E` at the top of the file).
*   **Comments**: Prefixed with `#` or wrapped in `(* ... *)`.
