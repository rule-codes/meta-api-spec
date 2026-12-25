extension Meta.APISpec {

    public struct Node: Hashable, Sendable {

        public var name: String

        public var operations: [Meta.APISpec.Operation]

        public var fields: [Meta.APISpec.Field]

        public init(name: String, operations: [Meta.APISpec.Operation] = [], fields: [Meta.APISpec.Field] = []) {
            self.name = name
            self.operations = operations
            self.fields = fields
        }
    }
}

extension Meta.APISpec.Node {

    public init(_ value: IETF.RFC.`8259`.Value, named name: String) throws(Meta.APISpec.Error) {
        let members = try Meta.APISpec.Fields(value, at: name, allowing: ["apis", "fields"])
        var operations: [Meta.APISpec.Operation] = []
        for (index, operation) in try members.list("apis").enumerated() {
            operations.append(try Meta.APISpec.Operation(operation, at: "\(name).apis[\(index)]"))
        }
        var fields: [Meta.APISpec.Field] = []
        for (index, field) in try members.list("fields").enumerated() {
            fields.append(try Meta.APISpec.Field(field, at: "\(name).fields[\(index)]"))
        }
        self.init(name: name, operations: operations, fields: fields)
    }
}
