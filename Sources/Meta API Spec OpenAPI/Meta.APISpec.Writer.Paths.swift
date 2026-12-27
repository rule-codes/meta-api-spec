#if OpenAPI
    extension Meta.APISpec.Writer {

        struct Paths {

            private(set) var operations: [String] = []

            private(set) var order: [OpenAPI.Path] = []

            private(set) var members: [OpenAPI.Path: [(key: String, value: IETF.RFC.`8259`.Value)]] = [:]
        }
    }

    extension Meta.APISpec.Writer.Paths {

        func holds(_ method: String, _ path: OpenAPI.Path) -> Bool {
            members[path]?.contains { $0.key == method.lowercased() } == true
        }

        mutating func add(_ method: String, _ path: OpenAPI.Path, at place: String, _ operation: IETF.RFC.`8259`.Value) {
            let member = (key: method.lowercased(), value: operation)
            if members[path]?.append(member) == nil {
                order.append(path)
                members[path] = [("x-place", .string(place)), member]
            }
            operations.append("\(method) \(path)")
        }

        var value: IETF.RFC.`8259`.Value {
            .object(
                IETF.RFC.`8259`.Object(
                    order.compactMap { path in members[path].map { (key: path.description, value: .object(.init($0))) } }
                )
            )
        }
    }
#endif
