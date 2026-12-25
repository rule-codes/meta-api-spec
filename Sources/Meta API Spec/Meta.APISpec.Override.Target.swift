extension Meta.APISpec.Override {

    public enum Target: Hashable, Sendable {

        case node

        case field(String)

        case operation(method: String, endpoint: String)

        case parameter(method: String, endpoint: String, name: String)
    }
}

extension Meta.APISpec.Override.Target {

    init?(_ selector: String) {
        guard selector != "$" else {
            self = .node
            return
        }
        let quoted = selector.split(separator: "'", omittingEmptySubsequences: false).map(String.init)
        guard quoted.count % 2 == 1 else { return nil }
        let shape = quoted.enumerated().filter { $0.offset % 2 == 0 }.map(\.element)
        let words = quoted.enumerated().filter { $0.offset % 2 == 1 }.map(\.element)
        let operation = ["$.apis[?(@.method==", " && @.endpoint=="]
        switch shape {
        case ["$.fields[?(@.name==", ")]"]:
            self = .field(words[0])

        case operation + [")]"]:
            self = .operation(method: words[0], endpoint: words[1])

        case operation + [")].params[?(@.name==", ")]"]:
            self = .parameter(method: words[0], endpoint: words[1], name: words[2])

        case operation + [")][", "][?(@.name==", ")]"] where words[2] == "params":
            self = .parameter(method: words[0], endpoint: words[1], name: words[3])

        default:
            return nil
        }
    }
}
