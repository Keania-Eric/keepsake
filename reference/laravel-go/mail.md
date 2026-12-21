# Mail

- [Introduction](/go/docs/mail/sections/1-introduction.md)
- [Configuration](/go/docs/mail/sections/2-configuration.md)
    - [Mailers](/go/docs/mail/sections/2-configuration.md)
    - [Resend](/go/docs/mail/sections/2-configuration.md)
        - [Templates and topics](/go/docs/mail/sections/2-configuration.md)
    - [Amazon SES](/go/docs/mail/sections/2-configuration.md)
    - [Failing over](/go/docs/mail/sections/2-configuration.md)
    - [Defining your own mailers](/go/docs/mail/sections/2-configuration.md)
- [Writing mailables](/go/docs/mail/sections/3-writing-mailables.md)
    - [The message](/go/docs/mail/sections/3-writing-mailables.md)
- [Mail views](/go/docs/mail/sections/4-mail-views.md)
    - [Mail components](/go/docs/mail/sections/4-mail-views.md)
    - [Plain text versions](/go/docs/mail/sections/4-mail-views.md)
    - [Customizing the layout](/go/docs/mail/sections/4-mail-views.md)
    - [Customizing the components](/go/docs/mail/sections/4-mail-views.md)
    - [Previewing mail](/go/docs/mail/sections/4-mail-views.md)
- [Sending mail](/go/docs/mail/sections/5-sending-mail.md)
    - [Recipients](/go/docs/mail/sections/5-sending-mail.md)
    - [Queueing mail](/go/docs/mail/sections/5-sending-mail.md)
    - [Sending in the background](/go/docs/mail/sections/5-sending-mail.md)
- [Attachments](/go/docs/mail/sections/6-attachments.md)
    - [Inline images](/go/docs/mail/sections/6-attachments.md)
- [Tracing and logging](/go/docs/mail/sections/7-tracing-and-logging.md)
- [Writing a transport](/go/docs/mail/sections/8-writing-a-transport.md)
- [Testing](/go/docs/mail/sections/9-testing.md)

## Sections (36.1 KB full document)

This document is split into addressable verbatim sections (< 35 KB each). The complete unsplit document is available at [full document (36.1 KB)](/go/docs/mail/full.md).

### 1. Introduction (0.4 KB)
Laravel Go's mail package represents each email as a mailable type with a Build method that returns a message rendered from an HTML view, deliverable through Resend, Amazon SES, or custom transports.
Mentions: `email`, `amazon ses`, `reset links`, `mailable`, `transport`, `resend`, `amazon`, `deliver`, `similar`, `notifications`, `password`
[Section 1 verbatim](/go/docs/mail/sections/1-introduction.md)

### 2. Configuration (5.3 KB)
Configure the default mailer, sender address, queue connection, and logo URL via .env variables; choose between built-in mailers (resend, ses, log, failover) or register custom mailers in bootstrap/app.go.
Subheadings: Mailers · Resend · Amazon SES · Failing over · Defining your own mailers
Mentions: `configuration`, `email`, `amazon ses`, `mailers`, `failover mailer`, `mailer`, `mail mailer`, `resend`, `mail configuration`, `email sender`, `domains`, `env.testing`, `failover`, `queue`, `sender`, `cache failover`
Symbols: `MAIL_MAILER`, `MAIL_FROM_ADDRESS`, `MAIL_FROM_NAME`, `APP_NAME`, `MAIL_QUEUE_CONNECTION`, `MAIL_QUEUE`, `MAIL_LOGO_URL`, `RESEND_API_KEY`, `HTML`, `AWS_DEFAULT_REGION`
[Section 2 verbatim](/go/docs/mail/sections/2-configuration.md)

### 3. Writing mailables (3.6 KB)
Create mailable types in the mails package with a Build method that returns mail.Message specifying subject, view, data, attachments, inline images, headers, tags, and provider-specific options.
Subheadings: The message
Mentions: `mailables`, `email`, `replyto`, `invoice paid`, `textview`, `import finished`, `attachments`, `mailable`, `recipients`, `subject`, `inline images`, `inline`, `plain text emails`, `invoice`, `text`, `custom headers`
Symbols: `BCC`, `ReplyTo`, `MAIL_FROM_ADDRESS`, `MAIL_FROM_NAME`, `TextView`, `HTML`
[Section 3 verbatim](/go/docs/mail/sections/3-writing-mailables.md)

### 4. Mail views (8.2 KB)
Mail views use html/template files in resources/views and render within mail::layout to produce responsive emails; use mso() for Outlook conditionals, preview emails in browser with mail.Render(), and render components for HTML and text.
Subheadings: Mail components · Plain text versions · Customizing the layout · Customizing the components · Previewing mail
Mentions: `mail views`, `views`, `mail`, `email`, `istext`, `outlook`, `acme`, `html/template`, `layout`, `label`, `textview`, `email preferences`, `mail components`, `plain text emails`, `block`, `markup`
Symbols: `mail::layout`, `APP_NAME`, `APP_URL`, `csrfField`, `MAIL_LOGO_URL`, `isText`, `TextView`, `vendor:publish`, `mail::button`, `{{if isText}}`
[Section 4 verbatim](/go/docs/mail/sections/4-mail-views.md)

### 5. Sending mail (6.4 KB)
Send emails using mail.To(recipient).Queue(r, mailable) for reliability or mail.To(recipient).Send(ctx, mailable) for immediate sending; queue inside requests, background work for async sends that don't require retries, and Send automatically waits for transaction commits.
Subheadings: Recipients · Queueing mail · Sending in the background
Mentions: `sending email`, `sending`, `email`, `senddeliveryupdate`, `queue`, `mailaddress`, `recipients`, `invoice paid`, `resendwelcome`, `background jobs`, `mailable`, `ctx`, `pdf`, `should queue`, `billing address`, `transaction`
Symbols: `InvoicePaid`, `MailAddress`, `MAIL_QUEUE_CONNECTION`, `MAIL_QUEUE`, `laravel queue:failed`, `db.AfterCommit`
[Section 5 verbatim](/go/docs/mail/sections/5-sending-mail.md)

### 6. Attachments (4.1 KB)
Attach files using mail.AttachData(), AttachFile(), AttachDisk(), or AttachUpload(); display inline images by placing them in message.Inline map with content IDs referenced via cid: URLs in views.
Subheadings: Inline images
Mentions: `attachments`, `email`, `attachupload`, `attachdisk`, `attachfs`, `invoice paid`, `attachdata`, `attachfile`, `attachurl`, `withmime`, `attachment`, `pdf`, `storecontract`, `acme`, `queue`, `inline`
Symbols: `AttachData(data, name)`, `AttachUpload(upload, name)`, `AttachFile(path)`, `AttachDisk(disk, name)`, `AttachFS(fsys, name)`, `AttachURL(url)`, `AttachFile`, `AttachDisk`, `AttachFS`, `AttachURL`
[Section 6 verbatim](/go/docs/mail/sections/6-attachments.md)

### 7. Tracing and logging (0.8 KB)
Laravel traces each email in mail.render and mail.send spans capturing mailable type, mailer, transport, and recipient count; successful sends log at debug level and HTTP client fakes intercept provider requests in tests.
Mentions: `tracing`, `logging`, `email`, `span`, `traces`, `mailable`, `http client`, `mailer`, `mailers`, `spans`, `recipients`, `transport`, `resend`, `testing`, `client`, `http`
[Section 7 verbatim](/go/docs/mail/sections/7-tracing-and-logging.md)

### 8. Writing a transport (3.3 KB)
Implement custom transports with a Send(ctx, *mail.Email) error method; define provider-specific options as types with TransportOption() methods that encode to JSON and are read via email.Option[].
Mentions: `transport`, `email`, `postmark`, `messagestream`, `transportoption`, `queued mail`, `mailer`, `webhook retry`, `custom transport`, `ensuresuccessful`, `mail mailer`, `message options`, `register`, `subject`, `ctx`, `http client`
Symbols: `EnsureSuccessful`, `MAIL_MAILER`, `POSTMARK_TOKEN`, `app.Env()`, `TransportOption`
[Section 8 verbatim](/go/docs/mail/sections/8-writing-a-transport.md)

### 9. Testing (3.1 KB)
Use mailtest.New() to record sent and queued emails in tests; assert with AssertSent() or AssertQueued() passing mailable type and optional matcher functions; render mailables directly with mail.Render() to inspect HTML and text bodies.
Mentions: `testing`, `go test`, `email`, `mailable`, `queued mail`, `assert queued`, `testshippinganorderemailsthecustomer`, `assert queued times`, `queuedemail`, `hasto`, `hascc`, `hasbcc`, `queue`, `assert sent`, `fake`, `func`
Symbols: `AssertSent[T](match...)`, `AssertQueued[T](match...)`, `AssertSentTimes[T](count)`, `AssertQueuedTimes[T](count)`, `AssertNotSent[T]()`, `AssertNothingSent()`, `Sent[T]()`, `Queued[T]()`, `Emails()`, `QueuedEmails()`
[Section 9 verbatim](/go/docs/mail/sections/9-testing.md)
