extension Meta.APISpec {

    public struct Enumeration: Hashable, Sendable {

        public var name: String

        public var values: [String]

        public init(name: String, values: [String]) {
            self.name = name
            self.values = values
        }
    }
}

extension Meta.APISpec.Enumeration {

    public static func list(_ value: IETF.RFC.`8259`.Value) throws(Meta.APISpec.Error) -> [Self] {
        guard let array = value.array else { throw .unexpected(at: "enum_types") }
        var list: [Self] = []
        for (index, element) in array.enumerated() {
            let place = "enum_types[\(index)]"
            let fields = try Meta.APISpec.Fields(element, at: place, allowing: ["name", "node", "field_or_param", "values"])
            var values: [String] = []
            for value in try fields.list("values") {
                guard let text = value.string else { throw .unexpected(at: "\(place).values") }
                values.append(text)
            }
            list.append(Self(name: try fields.text("name"), values: values))
        }
        return list
    }
}
