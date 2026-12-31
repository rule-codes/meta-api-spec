#if OpenAPI
    extension Meta.APISpec.Reading {

        public enum Error: Swift.Error {

            case description(OpenAPI.Error)
        }
    }

    extension Meta.APISpec.Reading.Error: CustomStringConvertible {

        public var description: String {
            switch self {
            case .description(let error): "the description cannot be read back: \(error)"
            }
        }
    }

    extension Meta.APISpec.Reading.Error: Swift.Equatable {}
    extension Meta.APISpec.Reading.Error: Swift.Hashable {}
#endif
