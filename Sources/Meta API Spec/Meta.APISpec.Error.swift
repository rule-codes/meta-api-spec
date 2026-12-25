extension Meta.APISpec {

    public enum Error: Swift.Error, Hashable, Sendable {

        case unexpected(at: String)

        case missing(String, at: String)
    }
}

extension Meta.APISpec.Error: CustomStringConvertible {

    public var description: String {
        switch self {
        case .unexpected(let place): "\(place): not what Meta's files hold there"
        case .missing(let name, let place): "\(place): \(name) is missing"
        }
    }
}
