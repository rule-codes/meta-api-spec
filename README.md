# meta-api-spec

Not affiliated with or endorsed by Meta.

Use this package when you read the files in which Meta describes its Graph API to its Business SDKs, or when you generate a client of that API from them.

Class: standard.

Licence: AGPL 3.0 only, or the [commercial licence](https://rule.codes/licence), from €2,000 a year. The licence covers this reader. Meta's files are not part of it and are not in this repository: Meta's own licence applies to them and to what is made from them.

## Install

- `.package(url: "https://github.com/rule-codes/meta-api-spec", branch: "main")`
- `.product(name: "Meta API Spec", package: "meta-api-spec")`
- `.product(name: "Meta API Spec OpenAPI", package: "meta-api-spec")`, which needs `traits: ["OpenAPI"]` on the `.package` line
- `.product(name: "Meta API Spec Command", package: "meta-api-spec")`, which needs `traits: ["Command"]`

## Products

- `Meta API Spec` (library), the files read as values
- `Meta API Spec OpenAPI` (library), the files as one OpenAPI description, which `rule-codes/openapi` writes a client from
- `Meta API Spec Command` (library), the command `Meta.APISpec.Command.main()`, which writes that description from Meta's `api_specs` folder

## Traits

- `OpenAPI`
- `Command`

## Platforms

- macOS 27
- iOS 27
- tvOS 27
- watchOS 27
- visionOS 27

## Editions

Reads `api_specs` of [facebook/facebook-business-sdk-codegen](https://github.com/facebook/facebook-business-sdk-codegen): the node files, `enum_types.json`, `version.txt` and the changes `SDKCodegen.json` makes to them.

## What the description holds

An operation on a node is `/{node_id}`, and an edge is `/{node_id}/edge`. Each path item carries `x-place`, so that a generated client is grouped by node. Nodes whose names begin with the same words are grouped under those words: `AdAccount` is placed at `/ad/account/{ad_account_id}`. One member per node would be 419 at the root, more than the Swift compiler takes in an `@Interface`. A word that the generated code declares itself, such as `product` or `request`, is joined to the next one.

A body is form-encoded, and multipart where a parameter is a file, as Meta's own SDKs send it.

The files leave these unsaid, and the reader names each case instead of guessing:

- whether the reply of an edge is a paged list: its reply is left untyped;
- what a creating or changing call answers: the return type the files give is used;
- which fields a reply always holds: every field is optional;
- which fields an object that a call takes may hold, where the files give the object no fields: it is passed as any object. An object they do describe, which they do as a reply, is passed with that type;
- the description of some types the files name.

A person who knows one of these adds it to the `corrections` of the package's `profile.json`, which `rule-codes/openapi` merges over the description, with the source of each beside it:

```json
{
  "corrections": {
    "components": {"schemas": {"Kite": {"required": ["id"], "x-source": "where this was seen"}}}
  }
}
```

The command writes each gap, so that the list says what a correction can still add.

An operation with a `basePath` is named as unreadable: the files do not say where the node's id and the endpoint go in it.

## Interface

### Meta_API_Spec

- `Meta.APISpec` (enum)
- `Meta.APISpec.Enumeration` (struct)
- `Meta.APISpec.Error` (enum)
- `Meta.APISpec.Field` (struct)
- `Meta.APISpec.Files` (struct)
- `Meta.APISpec.Kind` (enum)
- `Meta.APISpec.Node` (struct)
- `Meta.APISpec.Operation` (struct)
- `Meta.APISpec.Operation.Method` (enum)
- `Meta.APISpec.Override` (struct)
- `Meta.APISpec.Override.Target` (enum)
- `Meta.APISpec.Parameter` (struct)

### Meta_API_Spec_OpenAPI

- `Meta.APISpec.Gap` (struct)
- `Meta.APISpec.Gap.Kind` (enum)
- `Meta.APISpec.Reading` (struct)
- `Meta.APISpec.Reading.Error` (enum)
- `Meta.APISpec.Unreadable` (struct)
- `Meta.APISpec.Unreadable.Reason` (enum)

### Meta_API_Spec_Command

- `Meta.APISpec.Command` (struct)
- `Meta.APISpec.Command.Error` (enum)
