# Workflows

- [Introduction](/go/docs/workflows/sections/1-introduction.md)
    - [How a run advances](/go/docs/workflows/sections/1-introduction.md)
- [Setup](/go/docs/workflows/sections/2-setup.md)
    - [The workflow tables](/go/docs/workflows/sections/2-setup.md)
    - [Choosing a store](/go/docs/workflows/sections/2-setup.md)
- [Defining workflows](/go/docs/workflows/sections/3-defining-workflows.md)
- [Starting runs](/go/docs/workflows/sections/4-starting-runs.md)
    - [Starting a run once](/go/docs/workflows/sections/4-starting-runs.md)
    - [Attributes](/go/docs/workflows/sections/4-starting-runs.md)
    - [Deleting a run's data](/go/docs/workflows/sections/4-starting-runs.md)
- [Steps](/go/docs/workflows/sections/5-steps.md)
    - [Retries and timeouts](/go/docs/workflows/sections/5-steps.md)
    - [Permanent step failures](/go/docs/workflows/sections/5-steps.md)
    - [Parallel steps](/go/docs/workflows/sections/5-steps.md)
- [Rules for `Handle`](/go/docs/workflows/sections/6-rules-for-handle.md)
    - [Changing a workflow with runs in flight](/go/docs/workflows/sections/6-rules-for-handle.md)
- [Sleeping](/go/docs/workflows/sections/7-sleeping.md)
- [Waiting and resuming](/go/docs/workflows/sections/8-waiting-and-resuming.md)
    - [Early resumes](/go/docs/workflows/sections/8-waiting-and-resuming.md)
    - [Typed tokens](/go/docs/workflows/sections/8-waiting-and-resuming.md)
    - [Resume URLs](/go/docs/workflows/sections/8-waiting-and-resuming.md)
    - [Inboxes](/go/docs/workflows/sections/8-waiting-and-resuming.md)
- [Inspecting and cancelling runs](/go/docs/workflows/sections/9-inspecting-and-cancelling-runs.md)
    - [Commands](/go/docs/workflows/sections/9-inspecting-and-cancelling-runs.md)
- [Events](/go/docs/workflows/sections/10-events.md)
- [Writing a store](/go/docs/workflows/sections/11-writing-a-store.md)
- [Testing](/go/docs/workflows/sections/12-testing.md)
    - [Faking starts](/go/docs/workflows/sections/12-testing.md)
    - [Running a workflow in a test](/go/docs/workflows/sections/12-testing.md)
    - [Testing waits and resumes](/go/docs/workflows/sections/12-testing.md)

## Sections (51.0 KB full document)

This document is split into addressable verbatim sections (< 35 KB each). The complete unsplit document is available at [full document (51.0 KB)](/go/docs/workflows/full.md).

### 1. Introduction (2.1 KB)
Workflows let you write multi-step processes that span days as a single Go method, with Laravel persisting each step and carrying runs across sleeps, webhooks, deploys, and worker restarts.
Subheadings: How a run advances
Mentions: `email`, `onboarduser`, `sendwelcomeemail`, `countprojects`, `sendtips`, `run advances`, `two weeks`, `return err`, `func`, `delayed jobs`, `ctx`, `worker`, `workflows`, `sending`, `jobs`, `error`
[Section 1 verbatim](/go/docs/workflows/sections/1-introduction.md)

### 2. Setup (2.4 KB)
Register workflows in workflows.go and bootstrap/app.go, create five workflow tables with workflow.CreateTables, and choose a store (database, memory, or custom) via WORKFLOW_STORE env variable.
Subheadings: The workflow tables · Choosing a store
Mentions: `workflow store`, `workflow`, `package migrations`, `workflows`, `approveexpense`, `workflow tables`, `register`, `database store`, `resumes`, `laravel keeps`, `connection`, `go`, `register method`, `ctx`, `database`, `testing`
Symbols: `workflow.CreateTables`, `workflow_runs`, `workflow_steps`, `workflow_waits`, `workflow_resumes`, `workflow_attributes`, `DB_WORKFLOW_CONNECTION`, `WORKFLOW_STORE`, `WORKFLOW_STORE=dynamodb`, `app.WorkflowStore`
[Section 2 verbatim](/go/docs/workflows/sections/2-setup.md)

### 3. Defining workflows (3.3 KB)
Define workflows as structs with json-tagged fields in the workflows directory, implement Handle(*workflow.Run) error, optionally add WorkflowName(), WorkflowOptions(), and Failed() methods for custom naming, queue routing, and failure handling.
Mentions: `workflows`, `receipt`, `updateerr`, `checkout`, `creating jobs`, `durable operations`, `sendreceipt`, `ctx`, `func`, `error`, `failed`, `orderid`, `renaming`, `durable`, `json`, `fails`
Symbols: `workflow:show`, `WorkflowName`, `WorkflowOptions`, `workflow.RunFailed`
[Section 3 verbatim](/go/docs/workflows/sections/3-defining-workflows.md)

### 4. Starting runs (4.4 KB)
Start workflows with workflow.Start() to save the run and queue its first advance, optionally specifying connection, queue, delay, or DelayUntil time; runs started in db.Transaction wait for commit.
Subheadings: Starting a run once · Attributes · Deleting a run's data
Mentions: `runs`, `delayuntil`, `webhook`, `accountid`, `tenant`, `userid`, `attributes`, `attribute`, `context values`, `go`, `sensitive`, `ends`, `web.abort`, `output`, `dispatch`, `starts`
Symbols: `DelayUntil`, `workflow.StartOnce`, `StartOnce`, `workflow.StartedNew`, `workflow.StartedExisting`, `workflow.StartedOnCommit`, `workflow:list --attribute`, `workflow:show`, `RunInfo.Attributes`, `workflow:prune`
[Section 4 verbatim](/go/docs/workflows/sections/4-starting-runs.md)

### 5. Steps (6.7 KB)
Use run.Step() to execute and cache a function's result, run.Do() for side effects, run.Go() for goroutines, and name each step uniquely within a run; dispatch job batches and wait for their completion via tokens.
Subheadings: Retries and timeouts · Permanent step failures · Parallel steps
Mentions: `results`, `sync contacts`, `import finished`, `receipt`, `return err`, `ctx`, `importcontacts`, `ensuresuccessful`, `batch`, `last error`, `retry-after header`, `go`, `func`, `waits`, `wait for`, `error`
Symbols: `workflow:show`, `workflow.RetryAfter`, `workflow.RetryAt`, `res.RetryAfter`, `EnsureSuccessful`, `workflow.CurrentStep(ctx)`, `CurrentStep(ctx).Number`, `*workflow.StepFailedError`
[Section 5 verbatim](/go/docs/workflows/sections/5-steps.md)

### 6. Rules for `Handle` (2.2 KB)
Handle must do I/O only in steps, branch only on workflow fields and step results, give each step and sleep unique names, and run goroutines only through run.Go(); renaming steps triggers re-execution on existing runs.
Subheadings: Changing a workflow with runs in flight
Mentions: `rules`, `email`, `in flight`, `inboxes`, `wait for`, `sleep`, `goroutines`, `runs`, `fails`, `renaming`, `changing`, `defer`, `doesn`, `sleeping`, `random`, `waits`
Symbols: `run.ID()`, `run.StartedAt()`, `run.NewToken`
[Section 6 verbatim](/go/docs/workflows/sections/6-rules-for-handle.md)

### 7. Sleeping (0.8 KB)
Suspend runs with run.Sleep(duration), run.SleepUntil(time), or optionally name sleeps with workflow.Named(); sleeps are delayed queue jobs requiring a connection that supports delays.
Mentions: `sleeping`, `sqs fifo`, `return err`, `sleep`, `fifo queues`, `jobs`, `trial`, `fifo`, `fifo ordering`, `sqs`, `connection`, `queue connection`, `sync`, `numbers`, `lists`, `period`
Symbols: `run.SleepUntil`, `workflow:show`, `workflow:recover`
[Section 7 verbatim](/go/docs/workflows/sections/7-sleeping.md)

### 8. Waiting and resuming (13.1 KB)
Pause runs with run.WaitFor(token) until another part of your app calls workflow.Resume(ctx, token, value); use inboxes with run.NextWithin(token, timeout) to read multiple values or build resume/webhook URLs.
Subheadings: Early resumes · Typed tokens · Resume URLs · Inboxes
Mentions: `waiting`, `email`, `webhook`, `waitfor`, `decision`, `decision for`, `approve`, `approvelargeexpense`, `webhook urls`, `resumes`, `approveexpense`, `accepted`, `inboxes`, `orderid`, `receipt`, `web.abort`
Symbols: `run.WaitFor`, `WaitFor`, `workflow.ResumeDelivered`, `workflow.ResumeNotFound`, `workflow.ResumeOnCommit`, `StartOnce`, `run.WaitWithin`, `workflow.WaitingFor`, `workflow.ClaimToken`, `*workflow.TokenOwnedError`
[Section 8 verbatim](/go/docs/workflows/sections/8-waiting-and-resuming.md)

### 9. Inspecting and cancelling runs (5.0 KB)
Query runs with workflow.Find(), workflow.Runs(), and workflow.RunInfo for status, steps, and attributes; cancel or retry runs with workflow:cancel, workflow:list, workflow:show CLI commands.
Subheadings: Commands
Mentions: `runs`, `results`, `tenant`, `runinfo`, `every five minutes`, `web.abort`, `checkouts`, `workflow tables`, `web.fail`, `retry`, `failed`, `answered`, `go`, `func`, `status`, `outage`
Symbols: `workflow.RunInfo`, `RunInfo`, `WaitingFor`, `StepInfo.TimedOut`, `workflow.RunSummary`, `workflow:cancel`, `workflow.RunCancelled`, `workflow:show`, `RunInfo.Error`, `onboarding_run_id`
[Section 9 verbatim](/go/docs/workflows/sections/9-inspecting-and-cancelling-runs.md)

### 10. Events (1.3 KB)
Listen for workflow.RunCompleted, workflow.RunFailed, and workflow.RunCancelled events; each advance gets a tracing span named after the workflow with run ID and step details.
Mentions: `events`, `span`, `context values`, `trace`, `resumes`, `listeners`, `failed`, `error reporting`, `ctx`, `spans`, `error`, `tenant`, `context`, `fails`, `tracing`, `reporting`
Symbols: `workflow.RunCompleted`, `workflow.RunFailed`, `workflow.RunCancelled`
[Section 10 verbatim](/go/docs/workflows/sections/10-events.md)

### 11. Writing a store (4.7 KB)
Implement workflow.Store interface to persist runs in DynamoDB or other backends, handling atomic claims with Lease tokens, token assignment, value numbering, and wait-resume matching.
Mentions: `setattributes`, `resume`, `ctx`, `time.time`, `atomic operations`, `func`, `time.duration`, `dynamodb`, `workflow store`, `entries`, `error`, `register`, `unique key`, `string`, `false`, `workflow`
Symbols: `StopWaiting`, `SetAttributes`, `workflow.ErrLeaseLost`, `workflowtest.StoreContract`, `app.WorkflowStore`, `WORKFLOW_STORE`
[Section 11 verbatim](/go/docs/workflows/sections/11-writing-a-store.md)

### 12. Testing (3.8 KB)
Use workflowtest.New() to fake workflow starts, workflowtest.Start() to run workflows to completion or suspension, and run.Resume() to advance paused runs in tests with the memory store and sync queue.
Subheadings: Faking starts · Running a workflow in a test · Testing waits and resumes
Mentions: `testing`, `go test`, `assertcompletedwith`, `assertstepran`, `approve`, `email`, `assert failed`, `assertfailedwith`, `assertcancelled`, `assertretrying`, `assertstepnotran`, `assertsteptries`, `waitfor`, `orderid`, `workflow store`, `inboxes`
Symbols: `AssertStartedTimes`, `AssertNotStarted`, `AssertNothingStarted`, `AssertCompletedWith`, `AssertFailed`, `AssertFailedWith`, `AssertCancelled`, `AssertRetrying`, `AssertStepRan`, `AssertStepNotRan`
[Section 12 verbatim](/go/docs/workflows/sections/12-testing.md)
