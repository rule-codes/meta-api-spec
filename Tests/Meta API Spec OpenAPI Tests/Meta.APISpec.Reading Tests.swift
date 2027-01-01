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
                Meta.APISpec.Parameter(name: "extras", kind: .map(.list(.object)), isRequired: false),
                Meta.APISpec.Parameter(name: "any", kind: .list(nil), isRequired: false),
                Meta.APISpec.Parameter(name: "others", kind: .map(nil), isRequired: false),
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
                reading.gaps.filter { $0.kind == .input }.map(\.subject) == [
                    "POST /{kite_id} tail", "POST /{kite_id} extra", "POST /{kite_id} extras",
                ]
            )
        }

        @Test
        func `states a list or an object as JSON text and the fields joined, in a query and in a form`() throws {
            let parameters = [
                Meta.APISpec.Parameter(name: "like", kind: .list(.named("Kite_color")), isRequired: false),
                Meta.APISpec.Parameter(name: "tail", kind: .named("Kite"), isRequired: false),
                Meta.APISpec.Parameter(name: "extras", kind: .map(.text), isRequired: false),
                Meta.APISpec.Parameter(name: "color", kind: .named("Kite_color"), isRequired: false),
                Meta.APISpec.Parameter(name: "name", kind: .text, isRequired: false),
                Meta.APISpec.Parameter(name: "fields", kind: .list(.text), isRequired: false),
            ]
            let files = Meta.APISpec.Files(
                nodes: [
                    .init(
                        name: "Kite",
                        operations: [
                            .init(method: .get, endpoint: "", returns: "Kite", parameters: parameters),
                            .init(method: .post, endpoint: "", returns: "Kite", parameters: parameters),
                        ],
                        fields: [.init(name: "id", kind: .text)]
                    )
                ],
                enumerations: [.init(name: "Kite_color", values: ["RED"])],
                version: "v1.0"
            )
            let item = try Meta.APISpec.Reading(files).document.value["paths"]?["/{kite_id}"]
            let query = try #require(item?["get"]?["parameters"]?.array).dropFirst()
            #expect(query.map { $0["content"]?["application/json"]?["schema"] != nil } == [true, true, true, false, false, false])
            #expect(query.map { $0["schema"] != nil } == [false, false, false, true, true, true])
            #expect(query.last?["explode"] == false)
            let form = item?["post"]?["requestBody"]?["content"]?["application/x-www-form-urlencoded"]
            let stated: IETF.RFC.`8259`.Value = ["contentType": "application/json"]
            let joined: IETF.RFC.`8259`.Value = ["style": "form", "explode": false]
            #expect(form?["encoding"] == ["like": stated, "tail": stated, "extras": stated, "fields": joined])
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

        @Test(arguments: [
            ("Kite", "/kite/{kite_id}"), ("KiteShop", "/kite/shop/{kite_shop_id}"), ("Kite_Owner", "/kite/owner/{kite_owner_id}"),
            ("KITEShopA", "/kite/shop/a/{kite_shop_a_id}"), ("Boat1Shed", "/boat1_shed/{boat1_shed_id}"), ("_Mast", "/mast/{_mast_id}"),
        ])
        func `places a node by the words of its name`(node: String, place: String) throws {
            let names = ["Kite", "KiteShop", "Kite_Owner", "KITEShopA", "Boat1Shed", "_Mast"]
            let files = Meta.APISpec.Files(
                nodes: names.map { .init(name: $0, operations: [.init(method: .get, endpoint: "", returns: $0)]) },
                version: "v1.0"
            )
            let items = try #require(try Meta.APISpec.Reading(files).document.paths?.items)
            let index = try #require(names.firstIndex(of: node))
            #expect(items[items.names[index]]?.extensions["x-place"]?.string == place)
        }

        @Test
        func `refuses a call that takes a name twice and requires both`() {
            let parameter = Meta.APISpec.Parameter(name: "tail", kind: .text, isRequired: true)
            let files = Meta.APISpec.Files(
                nodes: [
                    .init(
                        name: "Kite",
                        operations: [.init(method: .post, endpoint: "", returns: "Kite", parameters: [parameter, parameter])]
                    )
                ],
                version: "v1.0"
            )
            let error = #expect(throws: Meta.APISpec.Reading.Error.self) { try Meta.APISpec.Reading(files) }
            #expect(error?.description.hasPrefix("the description cannot be read back: schema(") == true)
        }

        @Test
        func `writes each form of the description`() throws {
            let files = Meta.APISpec.Files(
                nodes: [
                    .init(
                        name: "Kite",
                        operations: [
                            .init(method: .get, endpoint: "tails/{Tail-ID}", returns: "Tail"),
                            .init(
                                method: .get,
                                endpoint: "",
                                returns: "Kite",
                                parameters: [
                                    .init(name: "fields", kind: .list(.text), isRequired: true),
                                    .init(name: "at", kind: .datetime, isRequired: false),
                                ]
                            ),
                            .init(
                                method: .put,
                                endpoint: "",
                                returns: "list<",
                                parameters: [
                                    .init(name: "color", kind: .named("Kite_color"), isRequired: true),
                                    .init(name: "size", kind: .number, isRequired: false),
                                ]
                            ),
                            .init(
                                method: .post,
                                endpoint: "",
                                returns: "map<string, int>",
                                parameters: [.init(name: "photo", kind: .file, isRequired: false)],
                                isVideoUpload: true
                            ),
                            .init(method: .delete, endpoint: "", returns: "Object"),
                            .init(method: .post, endpoint: "land", returns: "bool"),
                        ],
                        fields: [
                            .init(name: "any", kind: .mixed), .init(name: "names", kind: .list(.text)),
                            .init(name: "others", kind: .list(nil)), .init(name: "map", kind: .map(nil)),
                            .init(name: "photo", kind: .file), .init(name: "color", kind: .named("Kite_color")),
                            .init(name: "owner", kind: .named("Weather")),
                        ]
                    ),
                    .init(name: "Tail"),
                ],
                enumerations: [
                    .init(name: "Kite_color", values: ["RED", "BLUE"]), .init(name: "Kite_shape", values: []),
                    .init(name: "Tail", values: ["LONG"]),
                ],
                version: "v1.0"
            )
            let id = #"{"name": "kite_id", "in": "path", "required": true, "schema": {"type": "string"}}"#
            let expected = """
                {
                  "openapi": "3.1.0",
                  "info": {"title": "Meta Graph API", "version": "v1.0"},
                  "servers": [{"url": "https://graph.facebook.com/v1.0"}],
                  "paths": {
                    "/{kite_id}": {
                      "get": {
                        "parameters": [
                          \(id),
                          {
                            "name": "fields", "in": "query", "required": true,
                            "style": "form", "explode": false, "schema": {"type": "array", "items": {"type": "string"}}
                          },
                          {"name": "at", "in": "query", "required": false, "schema": {"type": "string"}}
                        ],
                        "responses": {
                          "200": {
                            "description": "Kite",
                            "content": {"application/json": {"schema": {"$ref": "#/components/schemas/Kite"}}}
                          }
                        }
                      },
                      "put": {
                        "parameters": [\(id)],
                        "requestBody": {
                          "content": {
                            "application/x-www-form-urlencoded": {
                              "schema": {
                                "type": "object",
                                "properties": {
                                  "color": {"$ref": "#/components/schemas/Kite_color"}, "size": {"type": "number"}
                                },
                                "required": ["color"]
                              }
                            }
                          },
                          "required": true
                        },
                        "responses": {"200": {"description": "list<", "content": {"application/json": {"schema": {}}}}}
                      },
                      "post": {
                        "parameters": [\(id)],
                        "requestBody": {
                          "content": {
                            "multipart/form-data": {
                              "schema": {
                                "type": "object", "properties": {"photo": {"type": "string", "format": "binary"}}
                              }
                            }
                          },
                          "required": false
                        },
                        "responses": {
                          "200": {
                            "description": "map<string, int>",
                            "content": {
                              "application/json": {
                                "schema": {
                                  "type": "object", "additionalProperties": {"type": "integer", "format": "int64"}
                                }
                              }
                            }
                          }
                        },
                        "servers": [{"url": "https://graph-video.facebook.com/v1.0"}]
                      },
                      "delete": {
                        "parameters": [\(id)],
                        "responses": {
                          "200": {"description": "Object", "content": {"application/json": {"schema": {"type": "object"}}}}
                        }
                      },
                      "x-place": "/kite/{kite_id}"
                    },
                    "/{kite_id}/tails/{tail-id}": {
                      "get": {
                        "parameters": [
                          \(id), {"name": "tail-id", "in": "path", "required": true, "schema": {"type": "string"}}
                        ],
                        "responses": {"200": {"description": "Tail", "content": {"application/json": {"schema": {}}}}}
                      },
                      "x-place": "/kite/{kite_id}/tails/{tail-id}"
                    },
                    "/{kite_id}/land": {
                      "post": {
                        "parameters": [\(id)],
                        "responses": {
                          "200": {"description": "bool", "content": {"application/json": {"schema": {"type": "boolean"}}}}
                        }
                      },
                      "x-place": "/kite/{kite_id}/land"
                    }
                  },
                  "components": {
                    "schemas": {
                      "Kite": {
                        "type": "object",
                        "properties": {
                          "any": {}, "names": {"type": "array", "items": {"type": "string"}},
                          "others": {"type": "array", "items": {}}, "map": {"type": "object"},
                          "photo": {"type": "string", "format": "binary"},
                          "color": {"$ref": "#/components/schemas/Kite_color"}, "owner": {}
                        }
                      },
                      "Tail": {"type": "object"},
                      "Kite_color": {"type": "string", "enum": ["RED", "BLUE"]},
                      "Kite_shape": {"type": "string"}
                    }
                  }
                }
                """
            let reading = try Meta.APISpec.Reading(files)
            #expect(try reading.document.value == IETF.RFC.`8259`.Decode.parse(Array(bitPatterns: expected.utf8)))
            #expect(reading.document.components?.schemas?.names == ["Kite", "Tail", "Kite_color", "Kite_shape"])
            #expect(
                reading.operations == [
                    "GET /{kite_id}", "PUT /{kite_id}", "POST /{kite_id}", "DELETE /{kite_id}", "GET /{kite_id}/tails/{tail-id}",
                    "POST /{kite_id}/land",
                ]
            )
        }
    }
#endif
