import Meta_API_Spec
import Testing

@Suite
struct `Meta.APISpec.Override Tests` {
    @Test(
        arguments: [
            ("$", .node),
            ("$.fields[?(@.name=='id')]", .field("id")),
            ("$.fields[?(@.name=='')]", .field("")),
            ("$.apis[?(@.method=='GET' && @.endpoint=='kites')]", .operation(method: "GET", endpoint: "kites")),
            (
                "$.apis[?(@.method=='GET' && @.endpoint=='kites')].params[?(@.name=='id')]",
                .parameter(method: "GET", endpoint: "kites", name: "id")
            ),
            (
                "$.apis[?(@.method=='GET' && @.endpoint=='kites')]['params'][?(@.name=='id')]",
                .parameter(method: "GET", endpoint: "kites", name: "id")
            ),
        ] as [(String, Meta.APISpec.Override.Target)]
    )
    func `reads each selector the codegen file has`(selector: String, target: Meta.APISpec.Override.Target) throws {
        let list = try Meta.APISpec.Override.list(["spec_overriding": ["Kite": [selector: ["a": 1, "b": 2]]]])
        #expect(
            list == [
                .init(node: "Kite", target: target, name: "a", value: 1),
                .init(node: "Kite", target: target, name: "b", value: 2),
            ]
        )
    }

    @Test(arguments: [
        "", "$.", "$.fields[?(@.name=='id", "$.fields[?(@.name=='id'", "$.fields[?(@.name=='id')]x", "$.apis[?(@.method=='GET",
        "$.apis[?(@.method=='GET')]", "$.apis[?(@.method=='GET' && @.endpoint=='kites", "$.apis[?(@.method=='GET' && @.endpoint=='kites'",
        "$.apis[?(@.method=='GET' && @.endpoint=='kites')]x", "$.apis[?(@.method=='GET' && @.endpoint=='kites')].params[?(@.name=='id",
        "$.apis[?(@.method=='GET' && @.endpoint=='kites')].params[?(@.name=='id')]x",
        "$.apis[?(@.method=='GET' && @.endpoint=='kites')]['fields'][?(@.name=='id')]",
    ])
    func `refuses a selector the codegen file does not have`(selector: String) {
        #expect(throws: Meta.APISpec.Error.unexpected(at: "SDKCodegen.Kite.\(selector)")) {
            try Meta.APISpec.Override.list(["spec_overriding": ["Kite": [selector: [:]]]])
        }
    }

    @Test(
        arguments: [
            ([:], .missing("spec_overriding", at: "SDKCodegen")),
            (["spec_overriding": ["Kite": 1]], .unexpected(at: "SDKCodegen.Kite")),
            (["spec_overriding": ["Kite": ["$": 1]]], .unexpected(at: "SDKCodegen.Kite.$")),
        ] as [(IETF.RFC.`8259`.Value, Meta.APISpec.Error)]
    )
    func `refuses a file of another form and names the place`(value: IETF.RFC.`8259`.Value, error: Meta.APISpec.Error) {
        #expect(throws: error) { try Meta.APISpec.Override.list(value) }
    }
}
