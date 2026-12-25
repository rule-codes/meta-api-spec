#if Command
    public import Meta_API_Spec_OpenAPI

    extension Meta.APISpec.Command {

        public enum Error: Swift.Error {

            case file(String, any Swift.Error)

            case specs(String, Meta.APISpec.Error)

            case reading(Meta.APISpec.Reading.Error)
        }
    }

    extension Meta.APISpec.Command.Error: CustomStringConvertible {

        public var description: String {
            switch self {
            case .file(let path, let error): "\(path): \(error)"
            case .specs(let path, let error): "\(path): \(error)"
            case .reading(let error): "\(error)"
            }
        }
    }
#endif
