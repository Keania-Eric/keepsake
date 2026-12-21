# HTTP Client

- [Introduction](/go/docs/http-client/sections/1-introduction.md)
- [Making requests](/go/docs/http-client/sections/2-making-requests.md)
    - [Responses](/go/docs/http-client/sections/2-making-requests.md)
    - [Request data](/go/docs/http-client/sections/2-making-requests.md)
    - [Attaching files](/go/docs/http-client/sections/2-making-requests.md)
    - [Headers](/go/docs/http-client/sections/2-making-requests.md)
    - [Authentication](/go/docs/http-client/sections/2-making-requests.md)
    - [Base URLs and reusable clients](/go/docs/http-client/sections/2-making-requests.md)
    - [URL parameters](/go/docs/http-client/sections/2-making-requests.md)
    - [Timeouts](/go/docs/http-client/sections/2-making-requests.md)
    - [Retries](/go/docs/http-client/sections/2-making-requests.md)
    - [Error handling](/go/docs/http-client/sections/2-making-requests.md)
- [Concurrent requests](/go/docs/http-client/sections/3-concurrent-requests.md)
- [Streaming responses](/go/docs/http-client/sections/4-streaming-responses.md)
    - [Server-sent events](/go/docs/http-client/sections/4-streaming-responses.md)
- [Configuring the client](/go/docs/http-client/sections/5-configuring-the-client.md)
    - [Transport options](/go/docs/http-client/sections/5-configuring-the-client.md)
    - [Dedicated clients](/go/docs/http-client/sections/5-configuring-the-client.md)
- [Logging](/go/docs/http-client/sections/6-logging.md)
- [Testing](/go/docs/http-client/sections/7-testing.md)
    - [Faking responses](/go/docs/http-client/sections/7-testing.md)
    - [Response sequences](/go/docs/http-client/sections/7-testing.md)
    - [Fake callbacks](/go/docs/http-client/sections/7-testing.md)
    - [Faking streamed responses](/go/docs/http-client/sections/7-testing.md)
    - [Inspecting requests](/go/docs/http-client/sections/7-testing.md)
    - [Stray requests](/go/docs/http-client/sections/7-testing.md)

## Sections (33.9 KB full document)

This document is split into addressable verbatim sections (< 35 KB each). The complete unsplit document is available at [full document (33.9 KB)](/go/docs/http-client/full.md).

### 1. Introduction (0.5 KB)
Laravel's HTTP client in Go provides built-in timeouts, automatic retries, error handling with web.Fail, and test faking to prevent network calls.
Mentions: `webhook`, `http client`, `net/http`, `test suite`, `suite`, `client`, `retries`, `retry mechanisms`, `failures`, `fake`, `web.fail`, `gives`, `github`, `timeout`, `provider`, `fetch`
[Section 1 verbatim](/go/docs/http-client/sections/1-introduction.md)

### 2. Making requests (15.3 KB)
Send requests using Get, Post, Put, Patch, Delete, or Head methods; responses are always returned regardless of status code, with errors only on connection failures.
Subheadings: Responses · Request data · Attaching files · Headers · Authentication · Base URLs and reusable clients · URL parameters · Timeouts
Mentions: `making requests`, `requests`, `base url`, `total timeout`, `status error`, `getjson`, `query param`, `withmime`, `photo form`, `acceptjson`, `url parameters`, `retry when`, `ensuresuccessful`, `githubuser`, `githubtoken`, `goroutines`
Symbols: `URL`, `Successful()`, `Redirect()`, `Failed()`, `ClientError()`, `ServerError()`, `Text()`, `JSON[T]()`, `EnsureSuccessful()`, `*StatusError`
[Section 2 verbatim](/go/docs/http-client/sections/2-making-requests.md)

### 3. Concurrent requests (1.9 KB)
Run multiple independent HTTP requests concurrently with task.Run or task.Map to avoid waiting for each request sequentially and optionally limit concurrency.
Mentions: `concurrent requests`, `requests`, `task.map`, `task.run`, `results`, `org`, `ctx`, `func`, `return err`, `release`, `web.fail`, `error`, `context`, `kubernetes`, `go`, `var`
[Section 3 verbatim](/go/docs/http-client/sections/3-concurrent-requests.md)

### 4. Streaming responses (3.0 KB)
Use Stream to handle large downloads or server-sent events (SSE) without loading entire responses into memory, supporting AI model streaming with Events parsing.
Subheadings: Server-sent events
Mentions: `streaming responses`, `streaming`, `responses`, `completion chunk`, `openai key`, `stream`, `server-sent events`, `defer`, `ai model`, `event-streams`, `web.fail`, `realtime`, `openai`, `openai whisper`, `sending`, `event`
Symbols: `*httpclient.ConnectionError`, `JSON`, `web.StreamEvents`
[Section 4 verbatim](/go/docs/http-client/sections/4-streaming-responses.md)

### 5. Configuring the client (4.0 KB)
Configure global client settings via laravel.Options (timeout, connect timeout, redirects, User-Agent) and build dedicated clients for specific integrations with custom transport options.
Subheadings: Transport options · Dedicated clients
Mentions: `client`, `before sending`, `check redirect`, `afterresponse`, `dedicated clients`, `transport`, `user agent`, `transport options`, `connecttimeout`, `root cas`, `redirect`, `redirect policy`, `user-agent`, `hooks`, `func`, `http client`
Symbols: `HTTP`, `BeforeSending`, `AfterResponse`, `req.GetBody`, `http.RoundTripper`, `CheckRedirect`, `http.ErrUseLastResponse`
[Section 5 verbatim](/go/docs/http-client/sections/5-configuring-the-client.md)

### 6. Logging (0.5 KB)
Requests log debug-level output showing method, URL, status, duration, or error; traces export with W3C traceparent headers and credentials are redacted from logs.
Mentions: `logging`, `w3c`, `trace context`, `log level`, `error messages`, `api keys`, `traces`, `logs`, `trace`, `span`, `retries`, `error`, `retry mechanisms`, `query string`, `join`, `shows`
Symbols: `duration_ms`, `LOG_LEVEL=debug`
[Section 6 verbatim](/go/docs/http-client/sections/6-logging.md)

### 7. Testing (7.6 KB)
Use httpclienttest.New to fake HTTP responses in tests, respond to URL patterns, record requests for assertions, prevent stray requests, and allow specific URLs through to the network.
Subheadings: Faking responses · Response sequences · Fake callbacks · Faking streamed responses · Inspecting requests · Stray requests
Mentions: `testing`, `go test`, `fake callbacks`, `preventstrayrequests`, `allowstrayrequests`, `withstatus`, `whenempty`, `faking responses`, `response sequences`, `assert sent`, `stray requests`, `respond`, `fake`, `withheader`, `withbody`, `failedconnection`
Symbols: `client.Context()`, `JSON`, `WithStatus`, `WithHeader`, `WithBody`, `httpclienttest.FailedConnection()`, `*httpclient.ConnectionError`, `httpclienttest.NewSequence`, `httpclient.ErrNotFaked`, `WhenEmpty`
[Section 7 verbatim](/go/docs/http-client/sections/7-testing.md)
