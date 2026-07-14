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
    C -->|factor| G[Left Factoring]
    C -->|ff| H[FIRST/FOLLOW Sets & LL1 Check]
    C -->|lrec| I[Left-Recursion Elimination]
    C -->|sample| J[Grammar Fuzzer Sentence Gen]
    C -->|squeeze| K[Hygiene & Optimization Checks]
    C -->|stats| L[BNF stats & Counts]
    D & E & F & G & H & I & J & K & L --> M[Stdout Output]
```

---

## 📁 Codebase Directory structure of `./toolbox`

The main entry points and subcommands reside in the `./Sources/toolbox` target:

*   **[GrammarToolbox.swift](Sources/toolbox/GrammarToolbox.swift)**  
    The core executable entry point (`@main`) defining the `gt` CLI using `swift-argument-parser`. It defines the subcommand structure and default routes.
*   **[ANSIColor.swift](Sources/toolbox/ANSIColor.swift)**  
    Zero-dependency ANSI color/style helpers used by all commands for colorized terminal output. Respects `NO_COLOR` and auto-disables when stdout is not a TTY.
*   **[OutputFormat.swift](Sources/toolbox/OutputFormat.swift)**  
    Shared `OutputFormat` enum (`text` / `json` / `yaml`) and serialization helpers used by `ff`, `stats`, and `squeeze`.
*   **[copy.swift](Sources/toolbox/copy.swift)**  
    Implements the default `copy` subcommand, which parses an input grammar and prints it back out along with its terminals.
*   **[stats.swift](Sources/toolbox/stats.swift)**  
    Implements the `stats` subcommand, printing the parsed grammar in BNF format alongside counts and lists of terminal/non-terminal symbols. Supports `--format json|yaml`.
*   **[bnf.swift](Sources/toolbox/bnf.swift)**  
    Implements the `bnf` subcommand. It rewrites input grammar rules (including advanced notation features like brackets or braces) into standard form.
*   **[empty.swift](Sources/toolbox/empty.swift)**  
    Implements the `empty` subcommand, rewriting the grammar to standard form and eliminating empty (epsilon/nullable) productions.
*   **[lrec.swift](Sources/toolbox/lrec.swift)**  
    Implements the `lrec` subcommand, which detects and eliminates direct left recursion, converting rules to right recursion.
*   **[factor.swift](Sources/toolbox/factor.swift)**  
    Implements left-factoring logic to resolve common prefixes in alternative rules.
*   **[ff.swift](Sources/toolbox/ff.swift)**  
    Implements the `ff` subcommand, computing the sorted FIRST and FOLLOW sets for each non-terminal symbol and validating if the grammar is LL(1). Supports `--format json|yaml`.
*   **[sample.swift](Sources/toolbox/sample.swift)**  
    Implements the `sample` subcommand, which fuzzes the grammar to produce one or more random valid sentences. Supports `--count`, `--min`, `--max`, `--plain`, and `--trace` options.
*   **[squeeze.swift](Sources/toolbox/squeeze.swift)**  
    Implements the `squeeze` subcommand, providing optimization analysis including detecting undefined non-terminals, unreachable productions, unit rules, and empty rules. Supports `--format json|yaml`.

### 🛠️ Helper Libraries & Configuration
*   **[StandardInput.swift](Sources/StandardInput/StandardInput.swift)**: A utility target for reading grammar specifications from stdin, allowing files or pipes as input.
*   **[Package.swift](Package.swift)**: Swift Package Manager configuration declaring package dependencies (`Grammar`, `swift-argument-parser`) and target mappings.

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

## 🎨 Colorized Output

All commands produce colorized output automatically when connected to a terminal:

- **Non-terminals** (e.g. `<E>`, `<T>`) — bold blue
- **Terminals** (e.g. `"id"`, `"+"`, `ε`) — green
- **Section headers** (`# terminals:`, `> E`) — bold / dim
- **Warnings** (undefined non-terminals, unreachable rules) — yellow

Color is automatically disabled when:
- stdout is redirected to a pipe or file (non-TTY)
- the `NO_COLOR` environment variable is set (see [no-color.org](https://no-color.org))

```bash
# Force plain output in any context
NO_COLOR=1 gt stats grammar.txt
```

---

## 📤 Structured Data Export

The `ff`, `stats`, and `squeeze` commands support a `--format` option for machine-readable output, making it easy to pipe results into other tools.

```bash
gt ff grammar.txt --format json
gt stats grammar.txt --format yaml
gt squeeze grammar.txt --format json
```

Supported formats:
- `text` — default human-readable output (colorized when connected to a TTY)
- `json` — pretty-printed JSON, suitable for `jq` or scripting
- `yaml` — YAML, suitable for further processing or configuration

### Example — `ff --format json`
```json
{
  "first" : {
    "E" : [ "(", "id" ],
    "Ex" : [ "+", "ε" ],
    "F" : [ "(", "id" ],
    "T" : [ "(", "id" ],
    "Tx" : [ "*", "ε" ]
  },
  "follow" : {
    "E" : [ "$", ")" ],
    "Ex" : [ "$", ")" ],
    "F" : [ "$", ")", "*", "+" ],
    "T" : [ "$", ")", "+" ],
    "Tx" : [ "$", ")", "+" ]
  },
  "generatedNonTerminals" : [],
  "isLL1" : false,
  "nonTerminals" : [ "E", "Ex", "F", "T", "Tx" ],
  "start" : "E",
  "terminals" : [ "(", ")", "*", "+", "id", "ε" ]
}
```

### Example — `stats --format yaml`
```yaml
start: E
terminal_count: 6
terminals:
  - "(
  - )
  - "*"
  - "+"
  - id
  - ε
non_terminal_count: 5
non_terminals:
  - E
  - Ex
  - F
  - T
  - Tx
```

---

## 📖 Subcommand Details & Examples

Here are examples of how each subcommand works using a sample grammar.

### 1. `copy` (Default Subcommand)
Parses the input and prints the reconstructed grammar and terminals list.
```bash
$ gt copy grammar.txt
> A

<A> ::= "a" <B> | "b" | ε

# terminals: "b" ε "a"
```

### 2. `stats`
Displays basic stats and terminal/non-terminal counts. Supports `--format json|yaml`.
```bash
$ gt stats grammar.txt
> A

<A> ::= "a" <B> | "b" | ε

# terminals (3): ε "b" "a"
# non-terminals (2): B A
```

### 3. `bnf`
Rewrites extended syntax elements (like repetition `{}` or optionality `[]`) to standard form, introducing generated non-terminals as needed.
```bash
$ gt bnf grammar.txt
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
$ gt empty grammar.txt
> A
<A> ::= "a" <B>
<B> ::= "b" | ε

# terminals (3): "b" "a" ε
# non-terminals (2): A B
```

### 5. `factor`
Applies left-factoring to resolve common prefixes in alternative productions.
```bash
$ gt factor grammar.txt
> A

<A> ::= "a" <A'>
...
```

### 6. `lrec`
Rewrites the grammar to eliminate direct left recursion.
```bash
$ gt lrec grammar.txt
> E

<E> ::= <T> <E-a>
<E-a> ::= "+" <T> <E-a> | ε
<T> ::= "id"

# non-terminals: E-a E T
# terminals: ε "id" "+"
```

### 7. `ff`
Computes FIRST and FOLLOW sets, and evaluates if the grammar is LL(1). Supports `--format json|yaml`.
```bash
$ gt ff grammar.txt
> E

<E> ::= <T> <Ex>
<Ex> ::= "+" <T> <Ex> | ε
<F> ::= "(" <E> ")" | "id"
<T> ::= <F> <Tx>
<Tx> ::= "*" <F> <Tx> | ε

# terminals: "(", ")", ε, "id", "+", "*"
# generated non-terminals: 
# non-terminals: T, E, Ex, F, Tx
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
Grammar is LL(1): No
```

### 8. `sample`
Generates one or more random sentences from the grammar, with a tree-like derivation structure.

#### Options

| Option | Default | Description |
|--------|---------|-------------|
| `--min <n>` | `2` | Minimum number of non-terminal expansions |
| `--max <n>` | `5` | Maximum number of non-terminal expansions |
| `--count <n>` | `1` | Number of sentences to generate |
| `--plain` | off | Output only the final flat sentence string (no grammar header or tree) |
| `--trace` | off | Show the full derivation trace during expansion |

```bash
# Single sentence (default)
$ gt sample grammar.txt
> E
<E> ::= <T>
<T> ::= "id"

# sample sentence generated from grammar
E
┗╸T
  ┗╸"id"

# Generate 3 sentences with more expansions
$ gt sample grammar.txt --count 3 --min 4 --max 10

# Plain output — just the derived strings, suitable for piping
$ gt sample grammar.txt --count 5 --plain
id
id + id
( id )
id * id + id
id

# With derivation trace
$ gt sample grammar.txt --trace
```

#### Pipeline use with `--plain`
The `--plain` flag strips the grammar header and tree structure, emitting only the flat terminal string per sentence. This makes it easy to feed generated sentences into other tools:

```bash
# Generate 100 test inputs and feed to a parser under test
gt sample grammar.txt --plain --count 100 | xargs -I{} my-parser {}
```

### 9. `squeeze`
Prints analysis statistics highlighting hygiene and optimization warnings. Supports `--format json|yaml`.
```bash
$ gt squeeze grammar.txt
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
unreachable productions:
  U --> "unused"
  X --> Y
unit rules:
  E --> "id"
  T --> "id"
  U --> "unused"
eliminate empty rules:
  E --> T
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
