#if OpenAPI
    extension Meta.APISpec.Writer {

        static func word(_ node: String) -> String {
            var word = ""
            var previous: Character?
            var rest = Substring(node)
            while let character = rest.popFirst() {
                if let previous, previous != "_", character.isUppercase,
                    !previous.isUppercase || rest.first?.isLowercase == true
                {
                    word.append("_")
                }
                word += character.lowercased()
                previous = character
            }
            return word
        }

        static func families(_ words: [String]) -> Set<[Substring]> {
            var seen: Set<[Substring]> = []
            var shared: Set<[Substring]> = []
            for word in Set(words) {
                var prefix: [Substring] = []
                for part in word.split(separator: "_") {
                    prefix.append(part)
                    if !seen.insert(prefix).inserted { shared.insert(prefix) }
                }
            }
            return shared
        }

        static func segments(_ word: String, among families: Set<[Substring]>) -> [String] {
            var shared: [Substring] = []
            var rest = ArraySlice(word.split(separator: "_"))
            while let part = rest.first, families.contains(shared + [part]) {
                shared.append(part)
                rest = rest.dropFirst()
            }
            var segments: [String] = []
            var held: [String] = []
            for part in shared.map(String.init) + (rest.isEmpty ? [] : [rest.joined(separator: "_")]) {
                held.append(part)
                let segment = held.joined(separator: "_")
                guard !reserved.contains(segment) else { continue }
                segments.append(segment)
                held = []
            }
            if !held.isEmpty { segments.append(held.joined(separator: "_") + "_node") }
            return segments
        }

        private static var reserved: Set<String> {
            [
                "call", "cases", "coproduct", "embed", "embedding", "folds", "input", "interface", "model", "output", "prisms",
                "product", "reply", "request", "structure",
            ]
        }
    }
#endif
