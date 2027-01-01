#if OpenAPI
    extension Meta.APISpec {

        struct Writer {

            let files: Meta.APISpec.Files

            let nodes: Set<String>

            private let bare: Set<String>

            let enumerations: Set<String>

            private(set) var paths = Paths()

            private(set) var unreadable: [Meta.APISpec.Unreadable] = []

            private(set) var gaps: [Meta.APISpec.Gap] = []

            private var undescribed: Set<String> = []

            init(_ files: Meta.APISpec.Files) {
                self.files = files
                nodes = Set(files.nodes.map(\.name))
                bare = Set(files.nodes.lazy.filter(\.fields.isEmpty).map(\.name))
                enumerations = Set(files.enumerations.map(\.name))
            }
        }
    }

    extension Meta.APISpec.Writer {

        typealias Value = IETF.RFC.`8259`.Value

        private static func object(_ members: [(String, Value)]) -> Value {
            .object(IETF.RFC.`8259`.Object(members.map { (key: $0.0, value: $0.1) }))
        }

        private static func reference(_ name: String) -> Value {
            object([("$ref", .string("#/components/schemas/\(name)"))])
        }

        private static func list(_ values: [String]) -> Value {
            .array(IETF.RFC.`8259`.Array(values.map { Value.string($0) }))
        }

        mutating func document() -> Value {
            var words: Set<String> = []
            let families = Self.families(files.nodes.filter { !$0.operations.isEmpty }.map { Self.word($0.name) })
            for node in files.nodes where !node.operations.isEmpty {
                let word = Self.word(node.name)
                let isFree = words.insert(word).inserted
                for operation in node.operations.sorted(by: { $0.isOfNode && !$1.isOfNode }) {
                    add(operation, of: node, word: word, under: Self.segments(word, among: families), isFree: isFree)
                }
            }
            var schemas: [(String, Value)] = []
            for node in files.nodes { schemas.append((node.name, schema(node))) }
            for enumeration in files.enumerations where !nodes.contains(enumeration.name) {
                var members: [(String, Value)] = [("type", .string("string"))]
                if !enumeration.values.isEmpty { members.append(("enum", Self.list(enumeration.values))) }
                schemas.append((enumeration.name, Self.object(members)))
            }
            let server = Self.object([("url", .string("https://graph.facebook.com/\(files.version)"))])
            return Self.object([
                ("openapi", .string("3.1.0")),
                ("info", Self.object([("title", .string("Meta Graph API")), ("version", .string(files.version.value))])),
                ("servers", .array(IETF.RFC.`8259`.Array([server]))),
                ("paths", paths.value),
                ("components", Self.object([("schemas", Self.object(schemas))])),
            ])
        }

        private mutating func add(
            _ operation: Meta.APISpec.Operation,
            of node: Meta.APISpec.Node,
            word: String,
            under segments: [String],
            isFree: Bool
        ) {
            func refuse(_ reason: Meta.APISpec.Unreadable.Reason) {
                unreadable.append(.init(node: node.name, method: operation.method, endpoint: operation.endpoint, reason: reason))
            }
            if let base = operation.base { return refuse(.base(base)) }
            guard isFree else { return refuse(.node) }
            let id = "\(word)_id"
            var route = [OpenAPI.Path.Segment([.parameter(id)])]
            var place = "/\(segments.joined(separator: "/"))/{\(id)}"
            var variables = [id]
            for segment in operation.endpoint.split(separator: "/") {
                var part = OpenAPI.Path.Part.literal(String(segment))
                if segment.hasPrefix("{"), segment.hasSuffix("}") {
                    let name = segment.dropFirst().dropLast().lowercased()
                    part = .parameter(name)
                    variables.append(name)
                }
                route.append(.init([part]))
                place += "/\(part)"
            }
            let path = OpenAPI.Path(route)
            let method = operation.method.rawValue
            guard !paths.holds(method, path) else { return refuse(.address) }
            let key = "\(method) \(path)"
            var parameters: [Value] = variables.map { name in
                Self.object([
                    ("name", .string(name)), ("in", .string("path")), ("required", .bool(true)),
                    ("schema", Self.object([("type", .string("string"))])),
                ])
            }
            let hasBody = operation.method == .post || operation.method == .put
            if !hasBody {
                for parameter in operation.parameters {
                    let schema = input(parameter, of: key)
                    var members: [(String, Value)] = [
                        ("name", .string(parameter.name)), ("in", .string("query")), ("required", .bool(parameter.isRequired)),
                    ]
                    if isJoined(parameter) {
                        members += Self.joined + [("schema", schema)]
                    } else if isJSONText(parameter.kind) {
                        members.append(("content", Self.object([("application/json", Self.object([("schema", schema)]))])))
                    } else {
                        members.append(("schema", schema))
                    }
                    parameters.append(Self.object(members))
                }
            }
            var members: [(String, Value)] = [("parameters", .array(IETF.RFC.`8259`.Array(parameters)))]
            if hasBody, !operation.parameters.isEmpty { members.append(("requestBody", body(operation.parameters, of: key))) }
            if operation.isVideoUpload {
                let server = Self.object([("url", .string("https://graph-video.facebook.com/\(files.version)"))])
                members.append(("servers", .array(IETF.RFC.`8259`.Array([server]))))
            }
            let media = Self.object([("schema", reply(operation, of: node, key: key))])
            let response = Self.object([
                ("description", .string(operation.returns)),
                ("content", Self.object([("application/json", media)])),
            ])
            members.append(("responses", Self.object([("200", response)])))
            paths.add(method, path, at: place, Self.object(members))
        }

        private mutating func reply(_ operation: Meta.APISpec.Operation, of node: Meta.APISpec.Node, key: String) -> Value {
            switch operation.method {
            case .get where !operation.isOfNode:
                gaps.append(.init(kind: .paging, subject: key))
                return Self.object([])

            case .post, .put:
                gaps.append(.init(kind: .answer, subject: key))

            case .get, .delete, .head:
                break
            }
            guard let kind = Meta.APISpec.Kind(operation.returns) else { return Self.object([]) }
            return schema(kind)
        }

        private mutating func body(_ parameters: [Meta.APISpec.Parameter], of key: String) -> Value {
            var properties: [(String, Value)] = []
            var required: [String] = []
            for parameter in parameters {
                properties.append((parameter.name, input(parameter, of: key)))
                if parameter.isRequired { required.append(parameter.name) }
            }
            var members: [(String, Value)] = [("type", .string("object")), ("properties", Self.object(properties))]
            if !required.isEmpty { members.append(("required", Self.list(required))) }
            let isUpload = parameters.contains { $0.kind == .file }
            let media = isUpload ? "multipart/form-data" : "application/x-www-form-urlencoded"
            var content: [(String, Value)] = [("schema", Self.object(members))]
            let text = Self.object([("contentType", .string("application/json"))])
            let encodings: [(String, Value)] = parameters.compactMap { parameter in
                if isJoined(parameter) { return (parameter.name, Self.object(Self.joined)) }
                return isJSONText(parameter.kind) ? (parameter.name, text) : nil
            }
            if !encodings.isEmpty { content.append(("encoding", Self.object(encodings))) }
            return Self.object([
                ("required", .bool(!required.isEmpty)),
                ("content", Self.object([(media, Self.object(content))])),
            ])
        }

        private static var joined: [(String, Value)] { [("style", .string("form")), ("explode", .bool(false))] }

        private func isJoined(_ parameter: Meta.APISpec.Parameter) -> Bool {
            guard parameter.name == "fields", case .list = parameter.kind else { return false }
            return true
        }

        private func isJSONText(_ kind: Meta.APISpec.Kind) -> Bool {
            switch kind {
            case .list(let element): element != .file
            case .map, .object: true
            case .named(let name): nodes.contains(name) || !enumerations.contains(name)
            case .text, .datetime, .boolean, .integer, .number, .file, .mixed: false
            }
        }

        private mutating func input(_ parameter: Meta.APISpec.Parameter, of key: String) -> Value {
            if !isDescribed(parameter.kind) { gaps.append(.init(kind: .input, subject: "\(key) \(parameter.name)")) }
            return schema(parameter.kind)
        }

        private func isDescribed(_ kind: Meta.APISpec.Kind) -> Bool {
            switch kind {
            case .object: false
            case .named(let name): !bare.contains(name)
            case .list(let element): element.map { isDescribed($0) } ?? true
            case .map(let value): value.map { isDescribed($0) } ?? true
            default: true
            }
        }

        private mutating func schema(_ node: Meta.APISpec.Node) -> Value {
            var members: [(String, Value)] = [("type", .string("object"))]
            if !node.fields.isEmpty {
                members.append(("properties", Self.object(node.fields.map { ($0.name, schema($0.kind)) })))
            }
            if !node.fields.isEmpty { gaps.append(.init(kind: .required, subject: node.name)) }
            return Self.object(members)
        }

        private mutating func schema(_ kind: Meta.APISpec.Kind) -> Value {
            func typed(_ type: String, _ others: [(String, Value)] = []) -> Value {
                Self.object([("type", .string(type))] + others)
            }
            switch kind {
            case .text, .datetime: return typed("string")
            case .boolean: return typed("boolean")
            case .integer: return typed("integer", [("format", .string("int64"))])
            case .number: return typed("number")
            case .file: return typed("string", [("format", .string("binary"))])
            case .object: return typed("object")
            case .mixed: return Self.object([])
            case .list(let element): return typed("array", [("items", element.map { schema($0) } ?? Self.object([]))])

            case .map(let value):
                return typed("object", value.map { [("additionalProperties", schema($0))] } ?? [])

            case .named(let name):
                if nodes.contains(name) || enumerations.contains(name) { return Self.reference(name) }
                if undescribed.insert(name).inserted { gaps.append(.init(kind: .type, subject: name)) }
                return Self.object([])
            }
        }
    }
#endif
