#if OpenAPI
    extension Meta.APISpec.Writer {

        struct Paths {

            private(set) var operations: [String] = []

            private(set) var order: [OpenAPI.Path] = []

            private(set) var places: [OpenAPI.Path: String] = [:]

            private(set) var members: [OpenAPI.Path: [(key: String, value: IETF.RFC.`8259`.Value)]] = [:]
        }
    }

    extension Meta.APISpec.Writer.Paths {

        func holds(_ method: String, _ path: OpenAPI.Path) -> Bool {
            members[path]?.contains { $0.key == method.lowercased() } == true
        }

        mutating func add(_ method: String, _ path: OpenAPI.Path, at place: String, _ operation: IETF.RFC.`8259`.Value) {
            if members[path] == nil {
                order.append(path)
                places[path] = place
                members[path] = [("x-place", .string(place))]
            }
            members[path, default: []].append((method.lowercased(), operation))
            operations.append("\(method) \(path)")
        }

        var value: IETF.RFC.`8259`.Value {
            .object(IETF.RFC.`8259`.Object(order.map { (key: $0.description, value: .object(.init(members[$0] ?? []))) }))
        }
    }
#endif
