import Meta_API_Spec
import Testing

@Suite
struct `Meta.APISpec.Files Tests` {
    static func node() throws -> Meta.APISpec.Node {
        try Meta.APISpec.Node(
            [
                "apis": [
                    ["name": "#get", "method": "GET", "return": "KiteShop", "params": []],
                    [
                        "method": "POST",
                        "endpoint": "kites",
                        "return": "Kite",
                        "params": [["name": "shape", "required": true, "type": "list<map<string, Object>>"]],
                    ],
                ],
                "fields": [["name": "title", "type": "string"], ["name": "secret", "type": "int"]],
            ],
            named: "KiteShop"
        )
    }

    @Test
    func `reads the operations on a node and on its edges`() throws {
        let node = try Self.node()
        #expect(node.operations.map(\.isOfNode) == [true, false])
        #expect(node.operations[1].parameters.map(\.kind) == [.list(.map(.object))])
        #expect(node.fields.map(\.kind) == [.text, .integer])
    }

    @Test
    func `applies the changes the codegen file makes and keeps the ones it does not know`() throws {
        let codegen: IETF.RFC.`8259`.Value = [
            "spec_overriding": [
                "KiteShop": [
                    "$.apis[?(@.method=='POST' && @.endpoint=='kites')]": ["return": "Order"],
                    "$.apis[?(@.method=='POST' && @.endpoint=='kites')]['params'][?(@.name=='shape')]": [
                        "is_file_param": true
                    ],
                    "$.fields[?(@.name=='secret')]": ["not_visible": true],
                    "$": ["exclude_creation_endpoint": true],
                ]
            ]
        ]
        let files = Meta.APISpec.Files(
            nodes: [try Self.node()],
            version: "v1.0",
            overrides: try Meta.APISpec.Override.list(codegen)
        )
        let node = try #require(files.nodes.first)
        #expect(node.operations[1].returns == "Order")
        #expect(node.operations[1].parameters.map(\.kind) == [.file])
        #expect(node.fields.map(\.name) == ["title"])
        #expect(files.unapplied.map(\.name) == ["exclude_creation_endpoint"])
    }

    @Test
    func `refuses a key the format does not have and a selector it cannot read`() {
        #expect(throws: (any Swift.Error).self) {
            try Meta.APISpec.Node(["apis": [], "edges": []], named: "Kite")
        }
        #expect(throws: (any Swift.Error).self) {
            try Meta.APISpec.Override.list(["spec_overriding": ["Kite": ["$..name": ["type": "string"]]]])
        }
    }
}
