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
            guard text.hasSuffix(">") else { return nil }
            let inner = text[text.index(after: open)..<text.index(before: text.endIndex)]
            let parts = Self.parts(inner)
            switch (Self.trimmed(text[..<open]), parts.count) {
            case ("list", 1):
                guard let element = Self(parts[0]) else { return nil }
                self = .list(element)

            case ("map", 2):
                guard let value = Self(parts[1]) else { return nil }
                self = .map(value)

            case ("map", 1):
                guard let value = Self(parts[0]) else { return nil }
                self = .map(value)

            default:
                return nil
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
        var parts: [Substring] = []
        var depth = 0
        var start = text.startIndex
        for index in text.indices {
            switch text[index] {
            case "<": depth += 1
            case ">": depth -= 1

            case "," where depth == 0:
                parts.append(text[start..<index])
                start = text.index(after: index)

            default: break
            }
        }
        parts.append(text[start...])
        return parts
    }
}
