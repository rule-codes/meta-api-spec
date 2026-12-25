#if OpenAPI
    extension Meta.APISpec.Unreadable {

        public enum Reason: Hashable, Sendable {

            case base(String)

            case address

            case node
        }
    }
#endif
