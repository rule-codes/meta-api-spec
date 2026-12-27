import Meta_API_Spec
import Testing

@Suite
struct `Meta.APISpec.Enumeration Tests` {
    @Test
    func `reads the name and the values, which may be left out`() throws {
        let list = try Meta.APISpec.Enumeration.list([
            ["name": "Kite_color", "node": "Kite", "field_or_param": "color", "values": ["RED", "BLUE"]],
            ["name": "Kite_shape"],
        ])
        #expect(list == [.init(name: "Kite_color", values: ["RED", "BLUE"]), .init(name: "Kite_shape", values: [])])
    }

    @Test(
        arguments: [
            ([:], .unexpected(at: "enum_types")),
            (["Kite"], .unexpected(at: "enum_types[0]")),
            ([["values": []]], .missing("name", at: "enum_types[0]")),
            ([["name": "Kite"], ["name": 1]], .unexpected(at: "enum_types[1].name")),
            ([["name": "Kite", "values": "RED"]], .unexpected(at: "enum_types[0].values")),
            ([["name": "Kite", "values": ["RED", 2]]], .unexpected(at: "enum_types[0].values")),
            ([["name": "Kite", "size": 1]], .unexpected(at: "enum_types[0].size")),
        ] as [(IETF.RFC.`8259`.Value, Meta.APISpec.Error)]
    )
    func `refuses what the format does not have and names the place`(
        value: IETF.RFC.`8259`.Value,
        error: Meta.APISpec.Error
    ) {
        #expect(throws: error) { try Meta.APISpec.Enumeration.list(value) }
    }
}
