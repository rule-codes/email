# email

Use this package when an app writes, sends or reads email.

Class: composition.

Licence: AGPL 3.0 only, or the [commercial licence](https://rule.codes/licence), from €1,000 a year.

## Install

- `.package(url: "https://github.com/rule-codes/email", branch: "main")`
- `.product(name: "Email", package: "email")`
- `.product(name: "Email Foundation Integration", package: "email")`
- `.product(name: "Email Received", package: "email")`
- `.product(name: "Email Account", package: "email")`
- `.product(name: "Email JSON", package: "email")`, which needs `traits: ["JSON"]` on the `.package` line
- `.product(name: "Email Form", package: "email")`, which needs `traits: ["Form"]` on the `.package` line

Module `Either` here has the same name as the one of pointfreeco/swift-prelude; to use both, write:

`.product(name: "Either", package: "swift-prelude", moduleAliases: ["Either": "PointFreeEither"])`

Module `Lazy` here has the same name as the one of guillermomuntaner/Burritos; to use both, write:

`.product(name: "Burritos", package: "Burritos", moduleAliases: ["Lazy": "BurritosLazy"])`

Module `Storage` here has the same name as the one of supabase/supabase-swift; to use both, write:

`.product(name: "Storage", package: "supabase-swift", moduleAliases: ["Storage": "SupabaseStorage"])`

Module `Tagged` here has the same name as the one of pointfreeco/swift-tagged; to use both, write:

`.product(name: "Tagged", package: "swift-tagged", moduleAliases: ["Tagged": "PointFreeTagged"])`

## Products

- `Email` (library)
- `Email Foundation Integration` (library)
- `Email Received` (library)
- `Email Account` (library)
- `Email JSON` (library)
- `Email Form` (library)

## Traits

- `EmailReceived`
- `JSON`
- `Form`

## Platforms

- macOS 27
- iOS 27
- tvOS 27
- watchOS 27
- visionOS 27

## Interface

### Email

- `Email` (struct)
- `Email.Address` (struct)
- `Email.Address.Error` (enum)
- `Email.Attachment` (struct)
- `Email.Attachment.Filename` (struct)
- `Email.Body` (enum)
- `Email.Body.Builder` (enum)
- `Email.Body.Error` (enum)
- `Email.Conversion` (enum)
- `Email.Conversion.Error` (enum)
- `Email.Error` (enum)

### Email_Account

- `Email.Account` (struct)
- `Email.Account.Error` (enum)

### Email_JSON

- `Email.Account.Coder` (struct)
- `Email.Address.Coder` (struct)

### Email_Received

- `Email.Received` (struct)
