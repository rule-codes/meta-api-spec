#if Command
    public import Command
    public import Meta_API_Spec_OpenAPI
    import File_System

    extension Meta.APISpec {

        public struct Command: Sendable, Hashable, Command::Command.`Protocol` {

            public var specs: String

            public var description: String

            public init(
                specs: String = "Tests/Fixtures/api_specs",
                description: String = "Tests/Fixtures/openapi.json"
            ) {
                self.specs = specs
                self.description = description
            }
        }
    }

    extension Meta.APISpec.Command {

        public static func main() async -> Never {
            await Command::Command.main(Self.self, initial: Self())
        }

        public static var configuration: Command::Command.Configuration {
            .init(
                name: "specs",
                abstract: "Write the OpenAPI description of Meta's API description files, and name what they do not say."
            )
        }

        public static var schema: Command::Command.Schema.Definition<Self> {
            .init {
                Command::Command.Option(
                    \.specs,
                    name: .long(.literal("specs")),
                    placeholder: "folder",
                    help: .init(abstract: "Meta's api_specs folder, as published (default: Tests/Fixtures/api_specs).")
                )
                Command::Command.Option(
                    \.description,
                    name: .long(.literal("description")),
                    placeholder: "file",
                    help: .init(abstract: "The description that is written (default: Tests/Fixtures/openapi.json).")
                )
            }
        }

        public mutating func run() async throws(Meta.APISpec.Command.Error) {
            let files = try Self.files(in: specs)
            let reading: Meta.APISpec.Reading
            do throws(Meta.APISpec.Reading.Error) {
                reading = try Meta.APISpec.Reading(files)
            } catch {
                throw .reading(error)
            }
            let options = IETF.RFC.`8259`.Encode.Options(prettyPrint: true)
            let text = String(
                decoding: IETF.RFC.`8259`.Encode.encode(reading.document.value, options: options),
                as: UTF8.self
            )
            do {
                try File(try File.Path(description)).write.atomic(text + "\n")
            } catch {
                throw .file(description, error)
            }
            print("\(reading.operations.count) operations read, \(reading.unreadable.count) unreadable")
            for operation in reading.unreadable { print("unreadable: \(operation)") }
            for gap in reading.gaps { print(gap) }
            for override in files.unapplied { print("not applied: \(override.node) \(override.name)") }
        }

        public static func files(in folder: String) throws(Meta.APISpec.Command.Error) -> Meta.APISpec.Files {
            let specs = "\(folder)/specs"
            var found: [(name: String, path: String)] = []
            do {
                let directory = File.Directory(try File.Path(specs))
                try directory.walk.files { file in
                    if file.extension == "json" {
                        let path = String(file.path)
                        let name = path.split(separator: "/").last.map { String($0.dropLast(5)) } ?? path
                        found.append((name, path))
                    }
                    return .continue
                }
            } catch {
                throw .file(specs, error)
            }
            var nodes: [Meta.APISpec.Node] = []
            var enumerations: [Meta.APISpec.Enumeration] = []
            for (name, path) in found.sorted(by: { $0.name < $1.name }) {
                let value = try value(path)
                do throws(Meta.APISpec.Error) {
                    if name == "enum_types" {
                        enumerations = try Meta.APISpec.Enumeration.list(value)
                    } else {
                        nodes.append(try Meta.APISpec.Node(value, named: name))
                    }
                } catch {
                    throw .specs(path, error)
                }
            }
            let version = try text("\(specs)/version.txt")
            let codegen = try value("\(folder)/SDKCodegen.json")
            let overrides: [Meta.APISpec.Override]
            do throws(Meta.APISpec.Error) {
                overrides = try Meta.APISpec.Override.list(codegen)
            } catch {
                throw .specs("\(folder)/SDKCodegen.json", error)
            }
            return Meta.APISpec.Files(
                nodes: nodes,
                enumerations: enumerations,
                version: .init(String(version.filter { !$0.isWhitespace })),
                overrides: overrides
            )
        }

        private static func text(_ path: String) throws(Meta.APISpec.Command.Error) -> String {
            do {
                return String(decoding: try File(try File.Path(path)).read.bytes(), as: UTF8.self)
            } catch {
                throw .file(path, error)
            }
        }

        private static func value(_ path: String) throws(Meta.APISpec.Command.Error) -> IETF.RFC.`8259`.Value {
            do {
                return try IETF.RFC.`8259`.Decode.parse(try File(try File.Path(path)).read.bytes())
            } catch {
                throw .file(path, error)
            }
        }
    }
#endif
