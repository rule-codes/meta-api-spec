#if OpenAPI
    import Meta_API_Spec_OpenAPI
    import Testing

    @Suite
    struct `Meta.APISpec.Gap Tests` {
        @Test
        func `says what the files do not say, and of what`() throws {
            let files = Meta.APISpec.Files(
                nodes: [
                    .init(
                        name: "Kite",
                        operations: [
                            .init(method: .get, endpoint: "tails", returns: "Tail"),
                            .init(
                                method: .post,
                                endpoint: "",
                                returns: "Kite",
                                parameters: [.init(name: "extra", kind: .object, isRequired: false)]
                            ),
                        ],
                        fields: [.init(name: "id", kind: .text), .init(name: "owner", kind: .named("Weather"))]
                    )
                ],
                version: "v1.0"
            )
            #expect(
                try Meta.APISpec.Reading(files).gaps.map(\.description) == [
                    "which fields an object the call takes may hold is not said: POST /{kite_id} extra",
                    "what the call answers is not said: POST /{kite_id}",
                    "whether the reply is a paged list is not said: GET /{kite_id}/tails",
                    "a type without a description: Weather",
                    "which fields a reply always holds is not said: Kite",
                ]
            )
        }
    }
#endif
