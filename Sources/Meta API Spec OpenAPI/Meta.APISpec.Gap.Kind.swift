#if OpenAPI
    extension Meta.APISpec.Gap {

        public enum Kind: String, Hashable, Sendable, CaseIterable {

            case paging

            case answer

            case required

            case type

            case input
        }
    }
#endif
