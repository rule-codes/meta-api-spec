#if OpenAPI
    extension Meta.APISpec {

        public struct Reading: Sendable {

            public var document: OpenAPI.Document

            public var operations: [String]

            public var unreadable: [Meta.APISpec.Unreadable]

            public var gaps: [Meta.APISpec.Gap]
        }
    }

    extension Meta.APISpec.Reading {

        public init(_ files: Meta.APISpec.Files) throws(Meta.APISpec.Reading.Error) {
            var writer = Meta.APISpec.Writer(files)
            let value = writer.document()
            let document: OpenAPI.Document
            do throws(OpenAPI.Error) {
                document = try OpenAPI.Document(value)
            } catch {
                throw .description(error)
            }
            self.init(
                document: document,
                operations: writer.paths.operations,
                unreadable: writer.unreadable,
                gaps: writer.gaps
            )
        }
    }

    extension Meta.APISpec.Reading: Swift.Equatable {}
    extension Meta.APISpec.Reading: Swift.Hashable {}
#endif
