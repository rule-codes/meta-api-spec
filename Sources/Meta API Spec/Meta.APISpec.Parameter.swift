extension Meta.APISpec {

    public struct Parameter: Hashable, Sendable {

        public var name: String

        public var kind: Meta.APISpec.Kind

        public var isRequired: Bool

        public init(name: String, kind: Meta.APISpec.Kind, isRequired: Bool) {
            self.name = name
            self.kind = kind
            self.isRequired = isRequired
        }
    }
}

extension Meta.APISpec.Parameter {

    init(_ value: IETF.RFC.`8259`.Value, at place: String) throws(Meta.APISpec.Error) {
        let fields = try Meta.APISpec.Fields(value, at: place, allowing: ["name", "required", "type"])
        let name = try fields.text("name")
        guard let kind = Meta.APISpec.Kind(try fields.text("type")) else { throw .unexpected(at: "\(place).type") }
        self.init(name: name, kind: kind, isRequired: try fields.flag("required"))
    }
}
