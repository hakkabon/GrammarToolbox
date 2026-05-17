import Foundation

public func stdinput() -> String? {
    var input: String?
    while let line = readLine() {
        if input == nil {
            input = line
        } else {
            input! += "\n" + line
        }
    }
    return input
}
