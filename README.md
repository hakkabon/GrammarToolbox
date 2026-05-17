# Grammar Toolbox README

## Overview

The Grammar Toolbox is a collection of BNF grammar manipulation tools designed to help users analyze and process grammars efficiently. The toolbox is implemented in Swift and leverages command-line arguments for ease of use.

## Modules

Below are the different modules found in this sourcebase, each serving a specific purpose in the handling of BNF grammars:

### 1. **Bnf.swift**
- **Functionality**: This module converts a given grammar into its standard form.
- **Key Features**:
  - Reads a grammar file or takes input from standard input.
  - Rewrites the grammar to its standard form and prints relevant details such as terminals, non-terminals, and the start symbol.

### 2. **Copy.swift**
- **Functionality**: This module simply copies and displays the given grammar without any modifications.
- **Key Features**:
  - Reads a grammar file or takes input from standard input.
  - Prints the grammar along with its terminals and start symbol.

### 3. **Empty.swift**
- **Functionality**: Handles grammars by eliminating empty productions.
- **Key Features**:
  - Reads a grammar file or takes input from standard input.
  - Removes empty rules, prints the modified grammar, and displays counts of terminals and non-terminals.

### 4. **Factor.swift**
- **Functionality**: This module performs left factoring on the given grammar.
- **Key Features**:
  - Reads a grammar file or takes input from standard input.
  - Applies left factoring to eliminate common prefixes in production rules, then prints the modified grammar along with terminals and non-terminals.

### 5. **FF.swift**
- **Functionality**: Computes the first and follow sets of the grammar and checks if it is LL(1).
- **Key Features**:
  - Reads a grammar file or takes input from standard input.
  - Calculates the first and follow sets for each symbol in the grammar and determines whether the grammar is LL(1).

### 6. **GrammarToolbox.swift**
- **Functionality**: The main entry point of the toolbox, providing an interface to all other modules.
- **Key Features**:
  - Uses ArgumentParser to handle command-line arguments and execute the appropriate subcommand based on user input.

### 7. **Lrec.swift**
- **Functionality**: Eliminates left recursion from the grammar.
- **Key Features**:
  - Reads a grammar file or takes input from standard input.
  - Removes left recursive rules, prints the modified grammar, and displays counts of terminals and non-terminals.

### 8. **Sample.swift**
- **Functionality**: Generates a sample sentence from the given grammar.
- **Key Features**:
  - Reads a grammar file or takes input from standard input.
  - Uses a fuzzer to generate a sentence based on the grammar rules within specified limits (min and max non-terminals).

### 9. **Squeeze.swift**
- **Functionality**: Provides statistics about the given grammar, including undefined non-terminals, unused productions, unit rules, and empty rules.
- **Key Features**:
  - Reads a grammar file or takes input from standard input.
  - Prints various statistics about the grammar to help identify areas for simplification.

### 10. **Stats.swift**
- **Functionality**: Provides basic statistics of the given grammar such as terminal and non-terminal counts.
- **Key Features**:
  - Reads a grammar file or takes input from standard input.
  - Prints detailed statistics including lists of terminals and non-terminals.

## Usage

To use the Grammar Toolbox, run the executable with the appropriate subcommand followed by any necessary arguments. For example:

```bash
gt bnf -g <path_to_grammar_file>
```

Replace `<path_to_grammar_file>` with the path to your grammar file or omit it to input from standard input.

## Contributing

Contributions are welcome! If you have suggestions, bug fixes, or new features, please feel free to open an issue or submit a pull request.
