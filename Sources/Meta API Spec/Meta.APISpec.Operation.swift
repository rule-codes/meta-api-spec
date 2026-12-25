extension Meta.APISpec {

    public struct Operation: Hashable, Sendable {

        public var method: Method

        public var endpoint: String

        public var base: String?

        public var returns: String

        public var parameters: [Meta.APISpec.Parameter]

        public var isVideoUpload: Bool

        public init(
            method: Method,
            endpoint: String,
            returns: String,
            parameters: [Meta.APISpec.Parameter] = [],
            base: String? = nil,
            isVideoUpload: Bool = false
        ) {
            self.method = method
            self.endpoint = endpoint
            self.base = base
            self.returns = returns
            self.parameters = parameters
            self.isVideoUpload = isVideoUpload
        }
    }
}

extension Meta.APISpec.Operation {

    public var isOfNode: Bool { endpoint.isEmpty && base == nil }

    init(_ value: IETF.RFC.`8259`.Value, at place: String) throws(Meta.APISpec.Error) {
        let fields = try Meta.APISpec.Fields(
            value,
            at: place,
            allowing: ["method", "endpoint", "return", "params", "name", "basePath"]
        )
        guard let method = Method(rawValue: try fields.text("method")) else { throw .unexpected(at: "\(place).method") }
        let name = try fields.optionalText("name")
        let endpoint: String
        if let written = try fields.optionalText("endpoint") {
            endpoint = written
        } else {
            guard let name, name.hasPrefix("#") else { throw .missing("endpoint", at: place) }
            endpoint = ""
        }
        var parameters: [Meta.APISpec.Parameter] = []
        for (index, parameter) in try fields.list("params").enumerated() {
            parameters.append(try Meta.APISpec.Parameter(parameter, at: "\(place).params[\(index)]"))
        }
        self.init(
            method: method,
            endpoint: endpoint,
            returns: try fields.text("return"),
            parameters: parameters,
            base: try fields.optionalText("basePath")
        )
    }
}
