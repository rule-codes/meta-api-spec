import Meta_API_Spec
import Testing

@Suite
struct `Meta.APISpec.Node Tests` {
    @Test
    func `reads every member of an operation, a parameter and a field`() throws {
        let node = try Meta.APISpec.Node(
            [
                "apis": [
                    ["name": "#get", "method": "GET", "return": "Kite"],
                    ["method": "PUT", "endpoint": "", "return": "Object"],
                    ["name": "tail", "method": "DELETE", "endpoint": "tails", "return": "Object", "basePath": "kites/tails"],
                    [
                        "method": "HEAD", "endpoint": "", "basePath": "kites", "return": "Kite",
                        "params": [
                            ["name": "id", "type": "int", "required": true], ["name": "at", "type": "datetime", "required": false],
                        ],
                    ],
                ],
                "fields": [["name": "id", "type": "string"]],
            ],
            named: "Kite"
        )
        let operations: [Meta.APISpec.Operation] = [
            .init(method: .get, endpoint: "", returns: "Kite"),
            .init(method: .put, endpoint: "", returns: "Object"),
            .init(method: .delete, endpoint: "tails", returns: "Object", base: "kites/tails"),
            .init(
                method: .head,
                endpoint: "",
                returns: "Kite",
                parameters: [
                    .init(name: "id", kind: .integer, isRequired: true),
                    .init(name: "at", kind: .datetime, isRequired: false),
                ],
                base: "kites"
            ),
        ]
        #expect(node == .init(name: "Kite", operations: operations, fields: [.init(name: "id", kind: .text)]))
        #expect(node.operations.map(\.isOfNode) == [true, true, false, false])
        #expect(try Meta.APISpec.Node([:], named: "Kite") == Meta.APISpec.Node(name: "Kite"))
    }

    @Test(
        arguments: [
            ([], .unexpected(at: "Kite")),
            (["edges": []], .unexpected(at: "Kite.edges")),
            (["apis": 1], .unexpected(at: "Kite.apis")),
            (["apis": [["endpoint": "", "return": "Kite"]]], .missing("method", at: "Kite.apis[0]")),
            (["apis": [["method": "PATCH", "endpoint": "", "return": "Kite"]]], .unexpected(at: "Kite.apis[0].method")),
            (["apis": [["method": "GET", "return": "Kite"]]], .missing("endpoint", at: "Kite.apis[0]")),
            (["apis": [["method": "GET", "name": "get", "return": "Kite"]]], .missing("endpoint", at: "Kite.apis[0]")),
            (["apis": [["method": "GET", "endpoint": ""]]], .missing("return", at: "Kite.apis[0]")),
            (["apis": [["method": "GET", "endpoint": "", "return": "Kite", "basePath": 1]]], .unexpected(at: "Kite.apis[0].basePath")),
            (["fields": [["name": "id", "type": "string"], ["type": "string"]]], .missing("name", at: "Kite.fields[1]")),
            (["fields": [["name": "id", "type": "list<"]]], .unexpected(at: "Kite.fields[0].type")),
            (["fields": [["name": "id"]]], .missing("type", at: "Kite.fields[0]")),
        ] as [(IETF.RFC.`8259`.Value, Meta.APISpec.Error)]
    )
    func `refuses what the format does not have and names the place`(
        value: IETF.RFC.`8259`.Value,
        error: Meta.APISpec.Error
    ) {
        #expect(throws: error) { try Meta.APISpec.Node(value, named: "Kite") }
    }

    @Test(
        arguments: [
            (["type": "int", "required": true], .missing("name", at: "Kite.apis[0].params[0]")),
            (["name": "id", "type": "int"], .missing("required", at: "Kite.apis[0].params[0]")),
            (["name": "id", "type": "int", "required": "yes"], .unexpected(at: "Kite.apis[0].params[0].required")),
            (["name": "id", "type": "set<int>", "required": true], .unexpected(at: "Kite.apis[0].params[0].type")),
        ] as [(IETF.RFC.`8259`.Value, Meta.APISpec.Error)]
    )
    func `refuses a parameter it cannot read and names the place`(
        parameter: IETF.RFC.`8259`.Value,
        error: Meta.APISpec.Error
    ) {
        let value: IETF.RFC.`8259`.Value = [
            "apis": [["method": "GET", "endpoint": "", "return": "Kite", "params": [parameter]]]
        ]
        #expect(throws: error) { try Meta.APISpec.Node(value, named: "Kite") }
    }
}
