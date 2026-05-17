# README

## Overview
This Bash script automates the compilation and installation of Swift command-line tools, placing them into the `/usr/local/bin` directory so they can be executed directly from any terminal window.

## Prerequisites
- A macOS or Linux environment with Bash installed
- Swift and Swift Package Manager (SPM) installed and available in your `PATH`
- A Swift package containing a defined executable product
- Administrative privileges (to write to `/usr/local/bin`)

## Usage
Run the script from your terminal with the name of the Swift product you wish to install as an argument:
```bash
./copy.sh <product_name>
```
If no argument is provided, the script will print a usage message and exit immediately [1].

## How It Works
1. **Argument Validation:** The script checks that a product name has been passed as an argument [1].
2. **Compilation:** It builds the specified target in release mode using `swift build` [1].
3. **Path Resolution:** The script dynamically retrieves the release build output directory path [1].
4. **Installation:** Finally, it copies the compiled binary directly to `/usr/local/bin` [1], making it globally accessible in your shell environment.

## Important Notes
- **Permissions:** Writing to `/usr/local/bin` typically requires `sudo` privileges. If you encounter a permission denied error, run the script with elevated rights: `sudo ./copy.sh <product_name>`.
- **Build System:** While designed to streamline the installation of Swift programs for terminal use, the script specifically utilizes Swift Package Manager (`swift build`) rather than Xcode directly. Ensure your project includes a valid `Package.swift` file with the correct executable target.
- **Terminal Refresh:** You may need to restart your terminal session or run `hash -r` to ensure the newly installed command is recognized immediately.
