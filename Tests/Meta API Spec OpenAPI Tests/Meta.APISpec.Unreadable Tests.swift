#if OpenAPI
    import Meta_API_Spec_OpenAPI
    import Testing

    @Suite
    struct `Meta.APISpec.Unreadable Tests` {
        @Test
        func `names the operation and why it is not read`() throws {
            let files = Meta.APISpec.Files(
                nodes: [
                    .init(
                        name: "KiteShop",
                        operations: [
                            .init(method: .get, endpoint: "kites", returns: "Kite"),
                            .init(method: .get, endpoint: "/kites/", returns: "Kite"),
                            .init(method: .post, endpoint: "kites", returns: "Kite", base: "shops"),
                        ]
                    ),
                    .init(name: "Kite_Shop", operations: [.init(method: .delete, endpoint: "", returns: "Object")]),
                ],
                version: "v1.0"
            )
            let reading = try Meta.APISpec.Reading(files)
            #expect(reading.operations == ["GET /{kite_shop_id}/kites"])
            #expect(
                reading.unreadable.map(\.description) == [
                    "KiteShop GET '/kites/': another operation of the node has the same method and address",
                    "KiteShop POST 'kites': its basePath shops does not say where the node's id and the endpoint go, and Meta's own SDKs differ",
                    "Kite_Shop DELETE '': another node has the same name in an address",
                ]
            )
        }
    }
#endif
