extension Meta.APISpec.Operation {

    public enum Method: String, Hashable, Sendable {

        case get = "GET"

        case post = "POST"

        case put = "PUT"

        case delete = "DELETE"

        case head = "HEAD"
    }
}
