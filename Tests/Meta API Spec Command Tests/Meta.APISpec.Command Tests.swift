#if Command
    import Testing

    import File_System
    import File_System_Test_Support
    import Meta_API_Spec_Command

    @Suite
    struct `Meta.APISpec.Command Tests` {
        static let whole = [
            "specs/version.txt": " v1.0\n",
            "specs/enum_types.json": #"[{"name":"Kite_color","values":["RED"]}]"#,
            "specs/notes.txt": "no description",
            "specs/Kite.json": """
            {"apis":[{"method":"GET","endpoint":"tails","return":"Tail"},{"method":"GET","endpoint":"tails","return":"Tail"}]}
            """,
            "specs/more/Boat.json": #"{"fields":[{"name":"color","type":"Kite_color"}]}"#,
            "SDKCodegen.json": #"{"spec_overriding":{"Kite":{"$":{"exclude_creation_endpoint":true}}}}"#,
        ]

        static func folder(
            _ files: [String: String],
            _ body: (String) async throws -> Void
        ) async throws {
            try await File.Directory.temporary { (directory: File.Directory) async throws(any Swift.Error) in
                let root = String(directory.path)
                try File.Directory(try File.Path(root + "/specs/more")).create.recursive()
                for (name, text) in files { try File(try File.Path(root + "/" + name)).write.atomic(text) }
                try await body(root)
            }
        }

        @Test
        func `reads the files of a folder and of the folders in it, by name`() async throws {
            try await Self.folder(Self.whole) { root in
                let files = try Meta.APISpec.Command.files(in: root)
                #expect(files.nodes.map(\.name) == ["Boat", "Kite"])
                #expect(files.nodes.map(\.operations.count) == [0, 2])
                #expect(files.enumerations == [.init(name: "Kite_color", values: ["RED"])])
                #expect(files.version == "v1.0")
                #expect(files.unapplied.map(\.name) == ["exclude_creation_endpoint"])
            }
        }

        @Test(
            arguments: [
                ("specs/Kite.json", "{", "specs/Kite.json: "),
                ("specs/Kite.json", #"{"edges":[]}"#, "specs/Kite.json: Kite.edges: not what Meta's files hold there"),
                ("specs/enum_types.json", "{}", "specs/enum_types.json: enum_types: not what Meta's files hold there"),
                ("SDKCodegen.json", "{}", "SDKCodegen.json: SDKCodegen: spec_overriding is missing"),
                ("SDKCodegen.json", nil, "SDKCodegen.json: "),
                ("specs/version.txt", nil, "specs/version.txt: "),
            ] as [(String, String?, String)]
        )
        func `names the file it cannot read`(name: String, text: String?, message: String) async throws {
            var files = Self.whole
            files[name] = text
            try await Self.folder(files) { root in
                let error = #expect(throws: Meta.APISpec.Command.Error.self) { try Meta.APISpec.Command.files(in: root) }
                #expect(error?.description.hasPrefix("\(root)/\(message)") == true)
            }
        }

        @Test
        func `names the folder it cannot read`() async throws {
            try await Self.folder([:]) { root in
                let error = #expect(throws: Meta.APISpec.Command.Error.self) {
                    try Meta.APISpec.Command.files(in: root + "/none")
                }
                #expect(error?.description.hasPrefix("\(root)/none/specs: ") == true)
            }
        }

        @Test
        func `names the description it cannot make or write`() async throws {
            var files = Self.whole
            try await Self.folder(files) { root in
                var command = Meta.APISpec.Command(specs: root, description: root + "/none/out.json")
                let error = await #expect(throws: Meta.APISpec.Command.Error.self) { try await command.run() }
                #expect(error?.description.hasPrefix("\(root)/none/out.json: ") == true)
            }
            let tail = #"{"name":"tail","type":"string","required":true}"#
            files["specs/Kite.json"] = #"{"apis":[{"method":"POST","endpoint":"","return":"Kite","params":[\#(tail),\#(tail)]}]}"#
            try await Self.folder(files) { root in
                var command = Meta.APISpec.Command(specs: root, description: root + "/out.json")
                let error = await #expect(throws: Meta.APISpec.Command.Error.self) { try await command.run() }
                #expect(error?.description.hasPrefix("the description cannot be read back: ") == true)
            }
        }

        @Test
        func `looks for the files where a package keeps them`() {
            let command = Meta.APISpec.Command()
            #expect(command.specs == "Tests/Fixtures/api_specs")
            #expect(command.description == "Tests/Fixtures/openapi.json")
        }

        #if os(macOS) || os(Linux) || os(Windows)
            static func text(_ bytes: [UInt8]) -> String {
                String(decoding: bytes, as: UTF8.self).replacing("\r\n", with: "\n")
            }

            @Test
            func `writes the description of a folder of files and says what it does not hold`() async throws {
                try await Self.folder(Self.whole) { root in
                    let result = try await #require(processExitsWith: .success, observing: [\.standardOutputContent]) { [root = root as String] in
                        await Meta.APISpec.Command.main(["--specs", root, "--description", root + "/out.json"])
                    }
                    #expect(
                        Self.text(result.standardOutputContent) == """
                            1 operations read, 1 unreadable
                            unreadable: Kite GET 'tails': another operation of the node has the same method and address
                            whether the reply is a paged list is not said: GET /{kite_id}/tails
                            which fields a reply always holds is not said: Boat
                            not applied: Kite exclude_creation_endpoint

                            """
                    )
                    let bytes = try File(try File.Path(root + "/out.json")).read.bytes()
                    let reading = try Meta.APISpec.Reading(Meta.APISpec.Command.files(in: root))
                    #expect(try IETF.RFC.`8259`.Decode.parse(bytes) == reading.document.value)
                    let text = String(decoding: bytes, as: UTF8.self)
                    #expect(text.hasPrefix("{\n  \"openapi\": \"3.1.0\",\n"))
                    #expect(text.hasSuffix("\n}\n"))
                }
            }

            @Test
            func `tells how it is called`() async throws {
                let result = try await #require(processExitsWith: .success, observing: [\.standardOutputContent]) {
                    await Meta.APISpec.Command.main(["--help"])
                }
                #expect(
                    Self.text(result.standardOutputContent).split(whereSeparator: \.isWhitespace).joined(separator: " ") == """
                        USAGE: specs [--specs <folder>] [--description <file>] \
                        OVERVIEW: Write the OpenAPI description of Meta's API description files, and name what they do not say. \
                        OPTIONS: --specs <folder> Meta's api_specs folder, as published (default: Tests/Fixtures/api_specs). \
                        --description <file> The description that is written (default: Tests/Fixtures/openapi.json). \
                        -h, --help Show help information.
                        """
                )
            }
        #endif
    }
#endif
