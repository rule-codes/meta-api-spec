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
        var rest = Substring(selector)
        func take(_ text: String) -> Bool {
            guard rest.hasPrefix(text) else { return false }
            rest = rest.dropFirst(text.count)
            return true
        }
        func word() -> String? {
            let word = rest.prefix { $0 != "'" }
            rest = rest.dropFirst(word.count)
            return take("'") ? String(word) : nil
        }
        if take("$.fields[?(@.name=='") {
            guard let name = word(), rest == ")]" else { return nil }
            self = .field(name)
            return
        }
        guard take("$.apis[?(@.method=='"), let method = word(), take(" && @.endpoint=='"), let endpoint = word(),
            take(")]")
        else { return nil }
        guard !rest.isEmpty else {
            self = .operation(method: method, endpoint: endpoint)
            return
        }
        guard take(".params[?(@.name=='") || take("['params'][?(@.name=='"), let name = word(), rest == ")]" else {
            return nil
        }
        self = .parameter(method: method, endpoint: endpoint, name: name)
    }
}
