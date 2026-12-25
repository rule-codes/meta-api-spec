#if OpenAPI
    extension Meta.APISpec {

        public struct Unreadable: Hashable, Sendable {

            public var node: String

            public var method: Meta.APISpec.Operation.Method

            public var endpoint: String

            public var reason: Reason
        }
    }

    extension Meta.APISpec.Unreadable: CustomStringConvertible {

        public var description: String {
            let operation = "\(node) \(method.rawValue) '\(endpoint)'"
            return switch reason {
            case .base(let base):
                "\(operation): its basePath \(base) does not say where the node's id and the endpoint go, and Meta's own SDKs differ"

            case .address: "\(operation): another operation of the node has the same method and address"
            case .node: "\(operation): another node has the same name in an address"
            }
        }
    }
#endif
