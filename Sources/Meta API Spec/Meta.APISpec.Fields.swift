extension Meta.APISpec {

    struct Fields {

        let place: String

        private var members: [String: IETF.RFC.`8259`.Value] = [:]

        init(_ value: IETF.RFC.`8259`.Value, at place: String, allowing names: Set<String>) throws(Meta.APISpec.Error) {
            self.place = place
            guard let object = value.object else { throw .unexpected(at: place) }
            for member in object {
                guard names.contains(member.key) else { throw .unexpected(at: "\(place).\(member.key)") }
                members[member.key] = member.value
            }
        }
    }
}

extension Meta.APISpec.Fields {

    func text(_ name: String) throws(Meta.APISpec.Error) -> String {
        guard let text = try optionalText(name) else { throw .missing(name, at: place) }
        return text
    }

    func optionalText(_ name: String) throws(Meta.APISpec.Error) -> String? {
        guard let value = members[name] else { return nil }
        guard let text = value.string else { throw .unexpected(at: "\(place).\(name)") }
        return text
    }

    func flag(_ name: String) throws(Meta.APISpec.Error) -> Bool {
        guard let value = members[name] else { throw .missing(name, at: place) }
        guard let flag = value.bool else { throw .unexpected(at: "\(place).\(name)") }
        return flag
    }

    func list(_ name: String) throws(Meta.APISpec.Error) -> [IETF.RFC.`8259`.Value] {
        guard let value = members[name] else { return [] }
        guard let array = value.array else { throw .unexpected(at: "\(place).\(name)") }
        return Swift.Array(array)
    }
}
