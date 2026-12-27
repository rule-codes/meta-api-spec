import Meta_API_Spec
import Testing

@Suite
struct `Meta.APISpec.Error Tests` {
    @Test
    func `names the place, and what is missing there`() {
        #expect(Meta.APISpec.Error.unexpected(at: "Kite.apis[0]").description == "Kite.apis[0]: not what Meta's files hold there")
        #expect(Meta.APISpec.Error.missing("name", at: "Kite.fields[1]").description == "Kite.fields[1]: name is missing")
    }
}
