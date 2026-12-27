extension Meta.APISpec {

    public struct Files: Hashable, Sendable {

        public var nodes: [Meta.APISpec.Node]

        public var enumerations: [Meta.APISpec.Enumeration]

        public var version: Version.Opaque

        public private(set) var unapplied: [Meta.APISpec.Override]

        public init(
            nodes: [Meta.APISpec.Node],
            enumerations: [Meta.APISpec.Enumeration] = [],
            version: Version.Opaque,
            overrides: [Meta.APISpec.Override] = []
        ) {
            self.nodes = nodes
            self.enumerations = enumerations
            self.version = version
            self.unapplied = []
            for override in overrides where !apply(override) { unapplied.append(override) }
        }
    }
}

extension Meta.APISpec.Files {

    private mutating func apply(_ override: Meta.APISpec.Override) -> Bool {
        guard let index = nodes.firstIndex(where: { $0.name == override.node }) else { return false }
        return Self.apply(override, to: &nodes[index])
    }

    private static func apply(_ override: Meta.APISpec.Override, to node: inout Meta.APISpec.Node) -> Bool {
        switch override.target {
        case .node:
            return false

        case .field(let name):
            guard let field = node.fields.firstIndex(where: { $0.name == name }) else { return false }
            switch override.name {
            case "type":
                guard let kind = override.value.string.flatMap({ Meta.APISpec.Kind($0) }) else { return false }
                node.fields[field].kind = kind

            case "not_visible" where override.value.bool == true:
                node.fields.remove(at: field)

            default:
                return false
            }
            return true

        case .operation(let method, let endpoint):
            return change(&node, method, endpoint) { operation in
                switch override.name {
                case "return":
                    guard let returns = override.value.string else { return false }
                    operation.returns = returns

                case "use_graph_video_endpoint" where override.value.bool == true:
                    operation.isVideoUpload = true

                default:
                    return false
                }
                return true
            }

        case .parameter(let method, let endpoint, let name):
            return change(&node, method, endpoint) { operation in
                guard let parameter = operation.parameters.firstIndex(where: { $0.name == name }) else { return false }
                switch override.name {
                case "type":
                    guard let kind = override.value.string.flatMap({ Meta.APISpec.Kind($0) }) else { return false }
                    operation.parameters[parameter].kind = kind

                case "is_file_param" where override.value.bool == true:
                    operation.parameters[parameter].kind = .file

                default:
                    return false
                }
                return true
            }
        }
    }

    private static func change(
        _ node: inout Meta.APISpec.Node,
        _ method: String,
        _ endpoint: String,
        _ body: (inout Meta.APISpec.Operation) -> Bool
    ) -> Bool {
        let found = node.operations.firstIndex { $0.method.rawValue == method && $0.endpoint == endpoint }
        guard let found else { return false }
        return body(&node.operations[found])
    }
}
