#if OpenAPI
    extension Meta.APISpec {

        public struct Gap: Hashable, Sendable {

            public var kind: Kind

            public var subject: String
        }
    }

    extension Meta.APISpec.Gap: CustomStringConvertible {

        public var description: String {
            switch kind {
            case .paging: "whether the reply is a paged list is not said: \(subject)"
            case .answer: "what the call answers is not said: \(subject)"
            case .required: "which fields a reply always holds is not said: \(subject)"
            case .type: "a type without a description: \(subject)"
            case .input: "which fields an object the call takes may hold is not said: \(subject)"
            }
        }
    }
#endif
