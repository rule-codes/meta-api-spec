extension Meta.APISpec {

    public indirect enum Kind: Hashable, Sendable {

        case text

        case boolean

        case integer

        case number

        case datetime

        case file

        case object

        case mixed

        case list(Kind?)

        case map(Kind?)

        case named(String)
    }
}

extension Meta.APISpec.Kind {

    public init?(_ text: some StringProtocol) {
        let text = Self.trimmed(Substring(text))
        if let open = text.firstIndex(of: "<") {
            guard text.last == ">" else { return nil }
            let parts = Self.parts(text[open...].dropFirst().dropLast())
            guard let last = parts.last, let kind = Self(last) else { return nil }
            switch (Self.trimmed(text[..<open]), parts.count) {
            case ("list", 1): self = .list(kind)
            case ("map", 1...2): self = .map(kind)
            default: return nil
            }
            return
        }
        switch text {
        case "": return nil
        case "string": self = .text
        case "bool": self = .boolean
        case "int", "unsigned int": self = .integer
        case "float", "double": self = .number
        case "datetime": self = .datetime
        case "file": self = .file
        case "Object", "object": self = .object
        case "mixed": self = .mixed
        case "list": self = .list(nil)
        case "map": self = .map(nil)
        default: self = .named(String(text))
        }
    }

    private static func trimmed(_ text: Substring) -> Substring {
        var text = text.drop { $0 == " " }
        while text.last == " " { text.removeLast() }
        return text
    }

    private static func parts(_ text: Substring) -> [Substring] {
        var depth = 0
        return text.split(omittingEmptySubsequences: false) { character in
            switch character {
            case "<": depth += 1
            case ">": depth -= 1
            default: break
            }
            return character == "," && depth == 0
        }
    }
}
