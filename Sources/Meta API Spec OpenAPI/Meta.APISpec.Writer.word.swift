#if OpenAPI
    extension Meta.APISpec.Writer {

        static func word(_ node: String) -> String {
            let characters = Array(node)
            var word = ""
            for (index, character) in characters.enumerated() {
                if index > 0, character.isUppercase {
                    let previous = characters[index - 1]
                    let next = index + 1 < characters.count ? characters[index + 1] : nil
                    let starts = !previous.isUppercase || next?.isLowercase == true
                    if starts, previous != "_" { word.append("_") }
                }
                word += character.lowercased()
            }
            return word
        }

        static func families(_ words: [String]) -> Set<[Substring]> {
            var seen: Set<[Substring]> = []
            var shared: Set<[Substring]> = []
            for word in Set(words) {
                let parts = word.split(separator: "_")
                for count in parts.indices {
                    let prefix = Array(parts[...count])
                    if !seen.insert(prefix).inserted { shared.insert(prefix) }
                }
            }
            return shared
        }

        static func segments(_ word: String, among families: Set<[Substring]>) -> [String] {
            let parts = word.split(separator: "_")
            var count = 0
            while count < parts.count, families.contains(Array(parts[...count])) { count += 1 }
            let rest = parts[count...].joined(separator: "_")
            var segments: [String] = []
            var held: [String] = []
            for part in parts[..<count].map(String.init) + (rest.isEmpty ? [] : [rest]) {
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
