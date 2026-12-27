import Meta_API_Spec
import Testing

@Suite
struct `Meta.APISpec.Kind Tests` {
    @Test(
        arguments: [
            ("string", .text), ("bool", .boolean), ("int", .integer), ("unsigned int", .integer),
            ("float", .number), ("double", .number), ("datetime", .datetime), ("file", .file), ("Object", .object),
            ("object", .object), ("mixed", .mixed), ("list", .list(nil)), ("map", .map(nil)), ("Kite", .named("Kite")),
            ("  string  ", .text), ("list<int>", .list(.integer)), (" list < Kite > ", .list(.named("Kite"))),
            ("map<bool>", .map(.boolean)), ("map<string, int>", .map(.integer)),
            ("map<map<string, int>, bool>", .map(.boolean)),
            ("map<string, map<string, list<Kite>>>", .map(.map(.list(.named("Kite"))))),
        ] as [(String, Meta.APISpec.Kind)]
    )
    func `reads each spelling of a type`(text: String, kind: Meta.APISpec.Kind) {
        #expect(Meta.APISpec.Kind(text) == kind)
    }

    @Test(arguments: [
        "", "  ", "<", "<>", "list<", "list<int", "list<int>x", "list<>", "list<int, int>", "list<int,>", "map<>",
        "map<string,>", "map<string, int, int>", "set<int>", "<int>", "list<set<int>>", "map<string, set<int>>",
    ])
    func `reads no type from a text that is none`(text: String) {
        #expect(Meta.APISpec.Kind(text) == nil)
    }
}
