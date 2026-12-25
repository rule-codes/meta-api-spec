extension Meta.APISpec {

    public struct Override: Hashable, Sendable {

        public var node: String

        public var target: Target

        public var name: String

        public var value: IETF.RFC.`8259`.Value

        public init(node: String, target: Target, name: String, value: IETF.RFC.`8259`.Value) {
            self.node = node
            self.target = target
            self.name = name
            self.value = value
        }
    }
}

extension Meta.APISpec.Override {

    public static func list(_ codegen: IETF.RFC.`8259`.Value) throws(Meta.APISpec.Error) -> [Self] {
        var list: [Self] = []
        guard let nodes = codegen["spec_overriding"]?.object else {
            throw .missing("spec_overriding", at: "SDKCodegen")
        }
        for node in nodes {
            guard let selectors = node.value.object else { throw .unexpected(at: "SDKCodegen.\(node.key)") }
            for selector in selectors {
                let place = "SDKCodegen.\(node.key).\(selector.key)"
                guard let target = Target(selector.key), let changes = selector.value.object else {
                    throw .unexpected(at: place)
                }
                for change in changes {
                    list.append(Self(node: node.key, target: target, name: change.key, value: change.value))
                }
            }
        }
        return list
    }
}
