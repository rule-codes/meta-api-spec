#if OpenAPI
    import Testing

    import Meta_API_Spec_OpenAPI

    @Suite
    struct `Meta.APISpec.Reading Tests` {
        static func files() -> Meta.APISpec.Files {
            Meta.APISpec.Files(
                nodes: [
                    .init(
                        name: "KiteShop",
                        operations: [
                            .init(method: .get, endpoint: "", returns: "KiteShop"),
                            .init(method: .get, endpoint: "", returns: "KiteShop"),
                            .init(method: .get, endpoint: "kites", returns: "Kite"),
                            .init(
                                method: .post,
                                endpoint: "kites",
                                returns: "Kite",
                                parameters: [.init(name: "photo", kind: .file, isRequired: true)],
                                isVideoUpload: true
                            ),
                            .init(method: .get, endpoint: "status", returns: "Kite", base: "shops/status"),
                        ],
                        fields: [.init(name: "owner", kind: .named("Weather"))]
                    ),
                    .init(name: "Kite", fields: [.init(name: "color", kind: .named("Kite_color"))]),
                ],
                enumerations: [.init(name: "Kite_color", values: ["RED"])],
                version: "v1.0"
            )
        }

        @Test
        func `keeps the address of an operation and places it under its node`() throws {
            let reading = try Meta.APISpec.Reading(Self.files())
            #expect(
                reading.operations
                    == ["GET /{kite_shop_id}", "GET /{kite_shop_id}/kites", "POST /{kite_shop_id}/kites"]
            )
            let item = reading.document.paths?.items["/{kite_shop_id}/kites"]
            #expect(item?.extensions["x-place"] == "/kite_shop/{kite_shop_id}/kites")
        }

        @Test
        func `names each operation it cannot read with its reason`() throws {
            let reading = try Meta.APISpec.Reading(Self.files())
            #expect(reading.unreadable.map(\.reason) == [.address, .base("shops/status")])
        }

        @Test
        func `leaves the reply of an edge untyped and names what is not said`() throws {
            let reading = try Meta.APISpec.Reading(Self.files())
            let reply = reading.document.value["paths"]?["/{kite_shop_id}/kites"]?["get"]?["responses"]?["200"]
            #expect(reply?["content"]?["application/json"]?["schema"] == [:])
            #expect(
                Set(reading.gaps.map { "\($0.kind.rawValue) \($0.subject)" })
                    == [
                        "paging GET /{kite_shop_id}/kites", "answer POST /{kite_shop_id}/kites",
                        "required KiteShop", "required Kite", "type Weather",
                    ]
            )
        }

        @Test
        func `passes an object the call takes with its type, and names one the files do not describe`() throws {
            let parameters = [
                Meta.APISpec.Parameter(name: "like", kind: .list(.named("Kite")), isRequired: false),
                Meta.APISpec.Parameter(name: "tail", kind: .named("Tail"), isRequired: false),
                Meta.APISpec.Parameter(name: "extra", kind: .object, isRequired: false),
            ]
            let files = Meta.APISpec.Files(
                nodes: [
                    .init(
                        name: "Kite",
                        operations: [.init(method: .post, endpoint: "", returns: "Kite", parameters: parameters)],
                        fields: [.init(name: "id", kind: .text)]
                    ),
                    .init(name: "Tail"),
                ],
                version: "v1.0"
            )
            let reading = try Meta.APISpec.Reading(files)
            let body = reading.document.value["paths"]?["/{kite_id}"]?["post"]?["requestBody"]?["content"]
            let properties = body?["application/x-www-form-urlencoded"]?["schema"]?["properties"]
            #expect(properties?["like"]?["items"] == ["$ref": "#/components/schemas/Kite"])
            #expect(properties?["tail"] == ["$ref": "#/components/schemas/Tail"])
            #expect(
                reading.gaps.filter { $0.kind == .input }.map(\.subject) == ["POST /{kite_id} tail", "POST /{kite_id} extra"]
            )
        }

        @Test
        func `sends a file as multipart to the host of videos`() throws {
            let reading = try Meta.APISpec.Reading(Self.files())
            let post = reading.document.value["paths"]?["/{kite_shop_id}/kites"]?["post"]
            #expect(post?["requestBody"]?["content"]?["multipart/form-data"] != nil)
            #expect(post?["servers"]?.array?.first?["url"] == "https://graph-video.facebook.com/v1.0")
        }

        @Test
        func `groups nodes by the words their names share`() throws {
            let names = ["Kite", "KiteShop", "KiteShopOwner", "BoatShed"]
            let files = Meta.APISpec.Files(
                nodes: names.map { .init(name: $0, operations: [.init(method: .get, endpoint: "", returns: $0)]) },
                version: "v1.0"
            )
            let items = try #require(try Meta.APISpec.Reading(files).document.paths?.items)
            #expect(
                items.names.compactMap { items[$0]?.extensions["x-place"]?.string }
                    == [
                        "/kite/{kite_id}", "/kite/shop/{kite_shop_id}", "/kite/shop/owner/{kite_shop_owner_id}",
                        "/boat_shed/{boat_shed_id}",
                    ]
            )
        }

        @Test
        func `never places a node under a word @Interface declares`() throws {
            let names = ["Product", "ProductFeed", "ProductSet"]
            let files = Meta.APISpec.Files(
                nodes: names.map { .init(name: $0, operations: [.init(method: .get, endpoint: "", returns: $0)]) },
                version: "v1.0"
            )
            let items = try #require(try Meta.APISpec.Reading(files).document.paths?.items)
            #expect(
                items.names.compactMap { items[$0]?.extensions["x-place"]?.string }
                    == ["/product_node/{product_id}", "/product_feed/{product_feed_id}", "/product_set/{product_set_id}"]
            )
        }

        @Test(arguments: [("IGUser", "ig_user"), ("ALMAdAccountInfo", "alm_ad_account_info"), ("Ad", "ad")])
        func `spells a node in an address`(node: String, word: String) throws {
            let files = Meta.APISpec.Files(
                nodes: [.init(name: node, operations: [.init(method: .delete, endpoint: "", returns: "Object")])],
                version: "v1.0"
            )
            #expect(try Meta.APISpec.Reading(files).operations == ["DELETE /{\(word)_id}"])
        }
    }
#endif
