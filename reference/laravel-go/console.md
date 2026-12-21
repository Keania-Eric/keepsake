# Console

- [Introduction](/go/docs/console/sections/1-introduction.md)
- [Writing commands](/go/docs/console/sections/2-writing-commands.md)
    - [Arguments and options](/go/docs/console/sections/2-writing-commands.md)
    - [Exit status](/go/docs/console/sections/2-writing-commands.md)
    - [Isolatable commands](/go/docs/console/sections/2-writing-commands.md)
- [Registering commands](/go/docs/console/sections/3-registering-commands.md)
- [Writing output](/go/docs/console/sections/4-writing-output.md)
    - [Styled text](/go/docs/console/sections/4-writing-output.md)
    - [Quiet and verbose output](/go/docs/console/sections/4-writing-output.md)
- [Prompting for input](/go/docs/console/sections/5-prompting-for-input.md)
    - [Validating answers](/go/docs/console/sections/5-prompting-for-input.md)
    - [Menus](/go/docs/console/sections/5-prompting-for-input.md)
    - [Searching](/go/docs/console/sections/5-prompting-for-input.md)
    - [Suggestions and multiline answers](/go/docs/console/sections/5-prompting-for-input.md)
    - [Running unattended](/go/docs/console/sections/5-prompting-for-input.md)
- [Showing progress](/go/docs/console/sections/6-showing-progress.md)
    - [Processing collections](/go/docs/console/sections/6-showing-progress.md)
    - [Running work with a spinner](/go/docs/console/sections/6-showing-progress.md)
- [Handling signals](/go/docs/console/sections/7-handling-signals.md)
    - [Long-running commands](/go/docs/console/sections/7-handling-signals.md)
- [Background work](/go/docs/console/sections/8-background-work.md)
- [Testing commands](/go/docs/console/sections/9-testing-commands.md)

## Sections (36.5 KB full document)

This document is split into addressable verbatim sections (< 35 KB each). The complete unsplit document is available at [full document (36.5 KB)](/go/docs/console/full.md).

### 1. Introduction (1.2 KB)
Console commands handle non-HTTP tasks like imports and maintenance with full access to config, services, and models through Laravel CLI or compiled binary.
Mentions: `console`, `cli`, `app migrate`, `log channels`, `command`, `run commands`, `laravel cli`, `csv`, `serve`, `http`, `artisan`, `route`, `production`, `console commands`, `database queries`, `runs`
[Section 1 verbatim](/go/docs/console/sections/1-introduction.md)

### 2. Writing commands (8.5 KB)
Create commands with Name, Description, and Run methods; define arguments and flags using flag.FlagSet; implement Isolation for single-instance locks with configurable expiration.
Subheadings: Arguments and options · Exit status · Isolatable commands
Mentions: `command`, `prune posts`, `publish posts`, `isolation`, `expiresafter`, `flags`, `exit status`, `exits`, `cli`, `publish`, `func`, `arguments`, `ctx`, `isolated`, `date.now`, `lock`
Symbols: `make:command`, `commands/prune_posts.go`, `flag.FlagSet`, `posts:prune`, `PrunePosts`, `The [posts:prune] command is already running.`, `users:import`, `ExpiresAfter`
[Section 2 verbatim](/go/docs/console/sections/2-writing-commands.md)

### 3. Registering commands (1.3 KB)
Register commands in commands/commands.go via the All slice; group by prefix shown in list; add aliases; packages may contribute commands that can be overridden.
Mentions: `command`, `publish posts`, `prune posts`, `console`, `task scheduling`, `lists`, `go`, `func`, `shows`, `console commands`, `var`, `string`, `artisan`, `prefix`, `schedule`, `error`
Symbols: `make:command`
[Section 3 verbatim](/go/docs/console/sections/3-registering-commands.md)

### 4. Writing output (3.5 KB)
Write colored messages to stderr (Info, Step, Success, Warn, Error) and results to stdout; use Table for formatted output, Paint for coloring cells by value.
Subheadings: Styled text · Quiet and verbose output
Mentions: `output`, `command`, `results`, `very verbose`, `styled text`, `command failures`, `newline`, `verbose output`, `standard output`, `go`, `markup`, `import`, `text`, `command output`, `return err`, `bold`
Symbols: `NewLine`, `c.Stdout()`, `VeryVerbose`
[Section 4 verbatim](/go/docs/console/sections/4-writing-output.md)

### 5. Prompting for input (8.5 KB)
Use Ask for text, Secret for hidden input, Confirm for yes/no; add Required or other validators; support suggestions, multiline answers; run unattended with --no-interaction.
Subheadings: Validating answers · Menus · Searching · Suggestions and multiline answers · Running unattended
Mentions: `prompting for input`, `prompting`, `input`, `email`, `hint`, `multi choice`, `staging`, `createuser`, `label`, `ctx`, `return err`, `confirmtoproceed`, `results`, `prompt`, `menus`, `answers`
Symbols: `ConfirmToProceed`, `APP_ENV`, `console.Required()`, `MultiChoice`, `console.Searchable()`, `c.MultiSelect`, `console.SuggestFunc`, `console.Multiline()`
[Section 5 verbatim](/go/docs/console/sections/5-prompting-for-input.md)

### 6. Showing progress (3.2 KB)
Display progress bars with known totals using Progress and Advance, or spinners with unknown totals; use ProgressEach to map a function over slices; group multiple bars with ProgressGroup.
Subheadings: Processing collections · Running work with a spinner
Mentions: `showing progress`, `prune posts`, `progress bar`, `spinner`, `progress each`, `wherenull`, `goroutines`, `hint`, `spinners`, `processing collections`, `ctx`, `return err`, `progress bars`, `func`, `loading`, `deleting`
Symbols: `c.ProgressEach`, `posts:prune`, `ProgressEach`, `*console.ProgressGroup`, `c.ProgressGroup`
[Section 6 verbatim](/go/docs/console/sections/6-showing-progress.md)

### 7. Handling signals (4.3 KB)
Trap OS signals (Ctrl+C, SIGTERM) via Signals method and console.ShutdownSignals(); long-running commands declare LongRunning and optionally enable ticks for periodic upkeep.
Subheadings: Long-running commands
Mentions: `handling signals`, `signals`, `watch feeds`, `prune posts`, `withticks`, `ctrl`, `checkpoint`, `host command`, `runonshutdown`, `exits`, `process manager`, `sigterm`, `ticks`, `func`, `command context`, `finishing`
Symbols: `SIGTERM`, `console.ShutdownSignals()`, `queue:work`, `LongRunning`, `WithTicks`, `laravel.CurrentHost(ctx)`, `HostCommand`, `RunOnShutdown`
[Section 7 verbatim](/go/docs/console/sections/7-handling-signals.md)

### 8. Background work (1.7 KB)
Start background work from commands by passing context to laravel.Background; Laravel waits up to SERVER_SHUTDOWN_TIMEOUT for completion before process exit.
Mentions: `background`, `jobs`, `announce post`, `background jobs`, `console`, `webhook`, `announce`, `ctx`, `exit status`, `func`, `waits`, `return err`, `announcing`, `server shutdown timeout`, `command`, `panics`
Symbols: `SERVER_SHUTDOWN_TIMEOUT`
[Section 8 verbatim](/go/docs/console/sections/8-background-work.md)

### 9. Testing commands (3.3 KB)
Test commands with laraveltest.New().Command(); answer prompts with Answer and AnswerSearch; simulate signals with Signal; commands run with test database in test process.
Mentions: `testing commands`, `testing`, `go test`, `asserterroroutputcontains`, `cli`, `assertexitcode`, `email`, `assertsuccessful`, `results`, `assertoutputcontains`, `assertoutputmissing`, `asserterroroutputmissing`, `assertnooutput`, `assert failed`, `command args`, `multi choice`
Symbols: `AssertOutputContains`, `AssertErrorOutputContains`, `AssertOutputMissing`, `AssertErrorOutputMissing`, `AssertNoOutput`, `AssertExitCode`, `AssertFailed`, `CommandArgs`, `MultiChoice`, `MultiSelect`
[Section 9 verbatim](/go/docs/console/sections/9-testing-commands.md)
