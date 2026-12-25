#if Command
    import Testing

    import File_System
    import File_System_Test_Support
    import Meta_API_Spec_Command

    @Suite
    struct `Meta.APISpec.Command Tests` {
        @Test
        func `writes the description of a folder of files`() async throws {
            try await File.Directory.temporary { (directory: File.Directory) async throws(any Swift.Error) in
                let root = String(directory.path)
                try File.Directory(try File.Path(root + "/specs")).create.recursive()
                func put(_ name: String, _ text: String) throws {
                    try File(try File.Path(root + "/" + name)).write.atomic(text)
                }
                try put("specs/version.txt", "v1.0\n")
                try put("specs/enum_types.json", "[]")
                try put("specs/Kite.json", ##"{"apis":[{"name":"#get","method":"GET","return":"Kite","params":[]}]}"##)
                try put("SDKCodegen.json", #"{"spec_overriding":{}}"#)
                var command = Meta.APISpec.Command(specs: root, description: root + "/out.openapi")
                try await command.run()
                let written = File(try File.Path(root + "/out.openapi"))
                #expect(written.stat.exists)
            }
        }
    }
#endif
