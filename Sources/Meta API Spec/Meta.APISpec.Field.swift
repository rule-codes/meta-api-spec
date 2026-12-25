extension Meta.APISpec {

    public struct Field: Hashable, Sendable {

        public var name: String

        public var kind: Meta.APISpec.Kind

        public init(name: String, kind: Meta.APISpec.Kind) {
            self.name = name
            self.kind = kind
        }
    }
}

extension Meta.APISpec.Field {

    init(_ value: IETF.RFC.`8259`.Value, at place: String) throws(Meta.APISpec.Error) {
        let fields = try Meta.APISpec.Fields(value, at: place, allowing: ["name", "type"])
        let name = try fields.text("name")
        guard let kind = Meta.APISpec.Kind(try fields.text("type")) else { throw .unexpected(at: "\(place).type") }
        self.init(name: name, kind: kind)
    }
}
