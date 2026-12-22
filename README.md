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
- `.product(name: "Email Sending", package: "email")`
- `.product(name: "Email Outbox", package: "email")`
- `.product(name: "Email Test Support", package: "email")`
- `.product(name: "Email JSON", package: "email")`
- `.product(name: "Email Form", package: "email")`

## Products

- `Email` (library)
- `Email Foundation Integration` (library)
- `Email Received` (library)
- `Email Account` (library)
- `Email Sending` (library)
- `Email Outbox` (library)
- `Email Test Support` (library)
- `Email JSON` (library)
- `Email Form` (library)

## Traits

- `EmailReceived`
- `FileSystem`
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
- `Email.Body` (enum)
- `Email.Body.Builder` (enum)
- `Email.Conversion` (enum)
- `Email.Conversion.Error` (enum)
- `Email.Error` (enum)

### Email_Account

- `Email.Account` (struct)
- `Email.Account.Error` (enum)

### Email_JSON

- `Email.Address.Coder` (struct)

### Email_Outbox

- `Email.Outbox` (struct)

### Email_Received

- `Email.Received` (struct)
- `Email.Received.Attachment` (struct)

### Email_Sending

- `Email.Sender` (protocol)
- `Email.Undelivered` (struct)

### Email_Test_Support

- `Email.Mailbox` (class)
