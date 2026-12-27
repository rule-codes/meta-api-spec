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

    static let kite = Meta.APISpec.Node(
        name: "Kite",
        operations: [
            .init(method: .get, endpoint: "", returns: "Kite"),
            .init(
                method: .post,
                endpoint: "",
                returns: "Object",
                parameters: [.init(name: "tail", kind: .text, isRequired: false), .init(name: "photo", kind: .text, isRequired: true)]
            ),
            .init(method: .post, endpoint: "tails", returns: "Object"),
        ],
        fields: [.init(name: "id", kind: .text), .init(name: "color", kind: .text)]
    )

    static func changed(
        _ target: Meta.APISpec.Override.Target,
        _ name: String,
        _ value: IETF.RFC.`8259`.Value,
        node: String = "Kite"
    ) -> Meta.APISpec.Files {
        Meta.APISpec.Files(
            nodes: [.init(name: "Tail"), kite],
            version: "v1.0",
            overrides: [.init(node: node, target: target, name: name, value: value)]
        )
    }

    @Test
    func `changes only what the override names`() {
        var expected = Self.kite
        expected.fields[1].kind = .integer
        #expect(Self.changed(.field("color"), "type", "int").nodes == [.init(name: "Tail"), expected])

        expected = Self.kite
        expected.fields.remove(at: 1)
        #expect(Self.changed(.field("color"), "not_visible", true).nodes == [.init(name: "Tail"), expected])

        let post = Meta.APISpec.Override.Target.operation(method: "POST", endpoint: "")
        expected = Self.kite
        expected.operations[1].returns = "Kite"
        #expect(Self.changed(post, "return", "Kite").nodes == [.init(name: "Tail"), expected])

        expected = Self.kite
        expected.operations[1].isVideoUpload = true
        #expect(Self.changed(post, "use_graph_video_endpoint", true).nodes == [.init(name: "Tail"), expected])

        let photo = Meta.APISpec.Override.Target.parameter(method: "POST", endpoint: "", name: "photo")
        expected = Self.kite
        expected.operations[1].parameters[1].kind = .list(.text)
        #expect(Self.changed(photo, "type", "list<string>").nodes == [.init(name: "Tail"), expected])

        expected = Self.kite
        expected.operations[1].parameters[1].kind = .file
        let files = Self.changed(photo, "is_file_param", true)
        #expect(files.nodes == [.init(name: "Tail"), expected])
        #expect(files.unapplied.isEmpty)
    }

    @Test(
        arguments: [
            (.node, "type", "int"),
            (.field("size"), "type", "int"),
            (.field("id"), "type", "list<"),
            (.field("id"), "type", 1),
            (.field("id"), "not_visible", false),
            (.field("id"), "is_visible", true),
            (.operation(method: "GET", endpoint: "tails"), "return", "Kite"),
            (.operation(method: "DELETE", endpoint: ""), "return", "Kite"),
            (.operation(method: "GET", endpoint: ""), "return", 1),
            (.operation(method: "GET", endpoint: ""), "use_graph_video_endpoint", false),
            (.operation(method: "GET", endpoint: ""), "method", "POST"),
            (.parameter(method: "GET", endpoint: "", name: "photo"), "type", "int"),
            (.parameter(method: "HEAD", endpoint: "", name: "photo"), "type", "int"),
            (.parameter(method: "POST", endpoint: "", name: "photo"), "type", "list<"),
            (.parameter(method: "POST", endpoint: "", name: "photo"), "is_file_param", false),
            (.parameter(method: "POST", endpoint: "", name: "photo"), "required", true),
        ] as [(Meta.APISpec.Override.Target, String, IETF.RFC.`8259`.Value)]
    )
    func `keeps an override it cannot apply and changes nothing`(
        target: Meta.APISpec.Override.Target,
        name: String,
        value: IETF.RFC.`8259`.Value
    ) {
        let files = Self.changed(target, name, value)
        #expect(files.nodes == [.init(name: "Tail"), Self.kite])
        #expect(files.unapplied == [.init(node: "Kite", target: target, name: name, value: value)])
    }

    @Test
    func `keeps an override of a node the files do not have`() {
        #expect(Self.changed(.field("id"), "type", "int", node: "Boat").unapplied.map(\.node) == ["Boat"])
    }
}
