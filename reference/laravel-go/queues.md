# Queues

- [Introduction](/go/docs/queues/sections/1-introduction.md)
    - [Connections and queues](/go/docs/queues/sections/1-introduction.md)
- [Configuration](/go/docs/queues/sections/2-configuration.md)
    - [Drivers](/go/docs/queues/sections/2-configuration.md)
    - [The jobs table](/go/docs/queues/sections/2-configuration.md)
    - [Redis](/go/docs/queues/sections/2-configuration.md)
    - [Amazon SQS](/go/docs/queues/sections/2-configuration.md)
    - [Laravel Cloud](/go/docs/queues/sections/2-configuration.md)
    - [Defining your own connections](/go/docs/queues/sections/2-configuration.md)
- [Creating jobs](/go/docs/queues/sections/3-creating-jobs.md)
    - [Models in jobs](/go/docs/queues/sections/3-creating-jobs.md)
    - [Services in jobs](/go/docs/queues/sections/3-creating-jobs.md)
    - [Job names](/go/docs/queues/sections/3-creating-jobs.md)
- [Dispatching jobs](/go/docs/queues/sections/4-dispatching-jobs.md)
    - [Connections, queues, and delays](/go/docs/queues/sections/4-dispatching-jobs.md)
    - [Database transactions](/go/docs/queues/sections/4-dispatching-jobs.md)
    - [Synchronous dispatching](/go/docs/queues/sections/4-dispatching-jobs.md)
    - [Dispatching jobs in bulk](/go/docs/queues/sections/4-dispatching-jobs.md)
    - [Unique jobs](/go/docs/queues/sections/4-dispatching-jobs.md)
    - [Debounced jobs](/go/docs/queues/sections/4-dispatching-jobs.md)
- [Retries and timeouts](/go/docs/queues/sections/5-retries-and-timeouts.md)
    - [Limiting errors](/go/docs/queues/sections/5-retries-and-timeouts.md)
- [Inside a job](/go/docs/queues/sections/6-inside-a-job.md)
    - [Releasing, deleting, and failing](/go/docs/queues/sections/6-inside-a-job.md)
    - [Handling failures](/go/docs/queues/sections/6-inside-a-job.md)
- [Job middleware](/go/docs/queues/sections/7-job-middleware.md)
    - [Defining middleware](/go/docs/queues/sections/7-job-middleware.md)
    - [Assigning middleware to jobs](/go/docs/queues/sections/7-job-middleware.md)
- [Job chains](/go/docs/queues/sections/8-job-chains.md)
    - [Adding jobs to the chain](/go/docs/queues/sections/8-job-chains.md)
    - [Chain failures](/go/docs/queues/sections/8-job-chains.md)
- [Job batches](/go/docs/queues/sections/9-job-batches.md)
    - [The batches tables](/go/docs/queues/sections/9-job-batches.md)
    - [Batch callbacks](/go/docs/queues/sections/9-job-batches.md)
    - [Chains and batches](/go/docs/queues/sections/9-job-batches.md)
    - [Adding jobs and cancelling batches](/go/docs/queues/sections/9-job-batches.md)
    - [Inspecting batches](/go/docs/queues/sections/9-job-batches.md)
    - [Batch failures](/go/docs/queues/sections/9-job-batches.md)
    - [Pruning batches](/go/docs/queues/sections/9-job-batches.md)
- [Running the worker](/go/docs/queues/sections/10-running-the-worker.md)
    - [Worker options](/go/docs/queues/sections/10-running-the-worker.md)
    - [Worker concurrency](/go/docs/queues/sections/10-running-the-worker.md)
    - [Running workers in production](/go/docs/queues/sections/10-running-the-worker.md)
    - [Running workers on Laravel Cloud](/go/docs/queues/sections/10-running-the-worker.md)
    - [Restarting workers](/go/docs/queues/sections/10-running-the-worker.md)
    - [Pausing queues](/go/docs/queues/sections/10-running-the-worker.md)
    - [Counting jobs](/go/docs/queues/sections/10-running-the-worker.md)
- [Failed jobs](/go/docs/queues/sections/11-failed-jobs.md)
- [Events](/go/docs/queues/sections/12-events.md)
- [Writing a driver](/go/docs/queues/sections/13-writing-a-driver.md)
- [Testing](/go/docs/queues/sections/14-testing.md)
    - [Faking the queue](/go/docs/queues/sections/14-testing.md)
    - [Testing a job](/go/docs/queues/sections/14-testing.md)
    - [Testing chains](/go/docs/queues/sections/14-testing.md)
    - [Testing batches](/go/docs/queues/sections/14-testing.md)
    - [Testing the worker](/go/docs/queues/sections/14-testing.md)

## Sections (79.1 KB full document)

This document is split into addressable verbatim sections (< 35 KB each). The complete unsplit document is available at [full document (79.1 KB)](/go/docs/queues/full.md).

### 1. Introduction (1.7 KB)
Laravel queues defer long-running work to background workers across database, Redis, Amazon SQS, and Laravel Cloud connections using job structs with Handle methods.
Subheadings: Connections and queues
Mentions: `background jobs`, `queues`, `queued event listeners`, `redis server`, `worker`, `sqs`, `amazon sqs`, `listener`, `job`, `event listener`, `jobs`, `dispatch`, `connection`, `default queue`, `cloud managed`, `queue`
Symbols: `laravel queue:work`
[Section 1 verbatim](/go/docs/queues/sections/1-introduction.md)

### 2. Configuration (10.9 KB)
Configure queue connections, drivers, and defaults via QUEUE_CONNECTION and DB_QUEUE_* environment variables, defaulting to database connection or sync without a database.
Subheadings: Drivers · The jobs table · Redis · Amazon SQS · Laravel Cloud · Defining your own connections
Mentions: `configuration`, `ongroup`, `deduplicationid`, `queue`, `amazon sqs`, `block for`, `redisqueue`, `message group`, `sqs`, `sqs fifo`, `redis queue`, `failed jobs`, `aws credentials`, `fifo queues`, `payloads`, `job batches`
Symbols: `DATABASE_URL`, `QUEUE_CONNECTION`, `DB_QUEUE_CONNECTION`, `DB_QUEUE_TABLE`, `DB_QUEUE`, `REDIS_QUEUE_CONNECTION`, `REDIS_QUEUE`, `DB_QUEUE_FAILED_CONNECTION`, `DB_QUEUE_FAILED_TABLE`, `failed_jobs`
[Section 2 verbatim](/go/docs/queues/sections/2-configuration.md)

### 3. Creating jobs (7.4 KB)
Jobs are structs with Handle(ctx context.Context) error methods, registered in jobs.All, created with make:job, and may include models, services, and stable JobName methods.
Subheadings: Models in jobs · Services in jobs · Job names
Mentions: `creating jobs`, `jobs`, `failwhenmissingmodels`, `chargeinvoice`, `fulfillorder`, `sendwelcomeemail`, `email`, `jobname`, `episode id`, `include timestamps`, `podcastid`, `processpodcast`, `job`, `application packages`, `log values`, `summarize region`
Symbols: `make:job`, `FulfillOrder`, `store.PlaceOrder`, `store/fulfill_order.go`, `store.FulfillOrder{}`, `jobs.SendWelcomeEmail{User: user}`, `INFO`, `JobProcessed`, `queue.MissingModels`, `FailWhenMissingModels`
[Section 3 verbatim](/go/docs/queues/sections/3-creating-jobs.md)

### 4. Dispatching jobs (8.9 KB)
Dispatch jobs using queue.Dispatch to push onto default queue, with options for specific connections, delays, unique jobs, and bulk dispatching.
Subheadings: Connections, queues, and delays · Database transactions · Synchronous dispatching · Dispatching jobs in bulk · Unique jobs · Debounced jobs
Mentions: `dispatching jobs`, `dispatch`, `jobs`, `updatesearchindex`, `subscriber ids`, `uniquefor`, `debounceid`, `podcastid`, `job options`, `search index`, `synchronous dispatching`, `dispatchsync`, `uniqueid`, `maxwait`, `podcasts`, `unique jobs`
Symbols: `queue.JobID`, `queue.AttemptOf(ctx).ID()`, `queue.OnConnection`, `queue.OnQueue`, `queue.DelayUntil`, `OnQueue`, `JobID`, `queue.DispatchSync`, `DispatchSync`, `Unique: true`
[Section 4 verbatim](/go/docs/queues/sections/4-dispatching-jobs.md)

### 5. Retries and timeouts (3.3 KB)
Configure job retries, backoff delays, timeouts, and retry windows via JobOptions, with MaxErrors limiting failures during rapid self-releases.
Subheadings: Limiting errors
Mentions: `retries`, `retry mechanisms`, `maxerrors`, `job options`, `retryfor`, `backoff`, `unique jobs`, `uniquefor`, `maxwait`, `sync contacts`, `debounced jobs`, `job`, `default queue`, `queue`, `onqueue`, `podcasts`
Symbols: `JobOptions`, `OnQueue`, `RetryFor`, `MaxErrors`, `UniqueFor`, `DebounceFor`, `MaxWait`, `FailWhenMissingModels`, `*queue.TimeoutError`
[Section 5 verbatim](/go/docs/queues/sections/5-retries-and-timeouts.md)

### 6. Inside a job (2.8 KB)
Jobs inspect attempts via queue.AttemptOf(ctx), control lifecycle by returning queue.Delete(), queue.Release(), or queue.Fail(), and define Failed callbacks for cleanup.
Subheadings: Releasing, deleting, and failing · Handling failures
Mentions: `job`, `updateerr`, `retryfor`, `processpodcast`, `podcast`, `ctx`, `jobid`, `job options`, `podcasts`, `rate limit`, `releases`, `error`, `func`, `failed`, `fails`, `retries`
Symbols: `queue.AttemptOf(ctx)`, `Number()`, `ID()`, `JobID`, `Name()`, `Connection()`, `Queue()`, `RetryFor`, `queue.Delete()`, `*rate.TooManyAttemptsError`
[Section 6 verbatim](/go/docs/queues/sections/6-inside-a-job.md)

### 7. Job middleware (4.4 KB)
Job middleware functions wrap Handle execution to apply shared guards, rate limits, and atomic locks across multiple jobs without code duplication.
Subheadings: Defining middleware · Assigning middleware to jobs
Mentions: `job middleware`, `job`, `skip unverified users`, `mail rate limit`, `send newsletter`, `release on error`, `rate.attempt`, `email`, `ctx`, `retry errors`, `dispatchsync`, `func`, `job options`, `retryfor`, `userid`, `middleware`
Symbols: `*rate.TooManyAttemptsError`, `queue.AttemptOf(ctx)`, `SkipUnverifiedUsers(j.UserID)`, `SkipUnverifiedUsers`, `MailRateLimit`, `DispatchSync`
[Section 7 verbatim](/go/docs/queues/sections/7-job-middleware.md)

### 8. Job chains (4.7 KB)
Job chains execute jobs sequentially with queue.NewChain, skipping remaining jobs if any fail, and support Then and Catch callbacks at chain completion or failure.
Subheadings: Adding jobs to the chain · Chain failures
Mentions: `job chains`, `chain`, `job`, `podcastid`, `prependtochain`, `podcastfailed`, `updateerr`, `onconnection`, `onqueue`, `podcasts`, `job chaining`, `delayuntil`, `appendtochain`, `transcribepodcast`, `failwhenmissingmodels`, `delay`
Symbols: `queue.NewChain`, `OnConnection`, `OnQueue`, `DelayUntil`, `PrependToChain`, `AppendToChain`, `JobOptions`, `FailWhenMissingModels`, `*queue.MissingModelsError`
[Section 8 verbatim](/go/docs/queues/sections/8-job-chains.md)

### 9. Job batches (8.3 KB)
Job batches execute multiple jobs concurrently with queue.NewBatch, tracking progress and running Then and Catch callbacks once all jobs finish or fail.
Subheadings: The batches tables · Batch callbacks · Chains and batches · Adding jobs and cancelling batches · Inspecting batches · Batch failures · Pruning batches
Mentions: `batches`, `job batches`, `job`, `importid`, `import finished`, `podcastid`, `allowfailures`, `batchid`, `inspecting batches`, `importcsv`, `updateerr`, `splitimport`, `batch failures`, `retry batch`, `prune batches`, `batch`
Symbols: `queue.NewBatch`, `ImportCsv`, `queue.BatchID`, `OnConnection`, `OnQueue`, `DelayUntil`, `job_batches`, `job_batch_jobs`, `create_jobs_table`, `queue.CreateTables(ctx)`
[Section 9 verbatim](/go/docs/queues/sections/9-job-batches.md)

### 10. Running the worker (5.8 KB)
Start workers with laravel queue:work, configure via --queue and --connection flags, pause queues with queue:pause, and monitor depth with queue.Sizes.
Subheadings: Worker options · Worker concurrency · Running workers in production · Running workers on Laravel Cloud · Restarting workers · Pausing queues · Counting jobs
Mentions: `worker`, `worker concurrency`, `running workers`, `queue depth`, `concurrency`, `dev server`, `max jobs`, `max time`, `workingdirectory`, `job timeout`, `queue resume`, `worker processes`, `sigterm`, `workers`, `in flight`, `jobs`
Symbols: `queue:work`, `CONNECTION`, `SIGTERM`, `queue:restart`, `connection:queue`, `queue:continue`, `queue:pause`
[Section 10 verbatim](/go/docs/queues/sections/10-running-the-worker.md)

### 11. Failed jobs (1.7 KB)
Inspect, retry, or delete failed jobs with queue:failed, queue:retry, queue:forget, and queue:flush commands; Laravel Cloud tracks failures in dashboard instead.
Mentions: `failed jobs`, `failed`, `jobs`, `run queue`, `failed job`, `retry`, `queues`, `unique jobs`, `job`, `running commands`, `shell`, `table`, `fresh`, `payloads`, `inspect`, `cloud managed`
Symbols: `failed_jobs`, `queue:failed`, `queue:retry`, `queue:forget`, `queue:flush`, `queue:clear`
[Section 11 verbatim](/go/docs/queues/sections/11-failed-jobs.md)

### 12. Events (2.9 KB)
Workers dispatch queue.JobProcessed and queue.JobFailed events with job info, duration, outcome, and error details for monitoring and custom alerting.
Mentions: `events`, `jobfailed`, `non-nil`, `failwhenmissingmodels`, `dispatchsync`, `job`, `match on`, `retryfor`, `ctx`, `error`, `failed jobs`, `listener`, `listeners`, `jobs`, `failed`, `dispatch`
Symbols: `queue.JobProcessed`, `queue.JobFailed`, `queue.JobInfo`, `JobProcessed`, `queue.MissingModels`, `laravel.Listen(WarnAboutSlowJobs)`, `JobFailed`, `errors.AsType`, `*queue.TimeoutError`, `*queue.MissingModelsError`
[Section 12 verbatim](/go/docs/queues/sections/12-events.md)

### 13. Writing a driver (5.6 KB)
Implement queue.Driver and queue.Reserved interfaces to support custom backends like Cloudflare Queues, with concurrent-safe methods and queuetest.TestDriver validation.
Mentions: `driver`, `accountid`, `ackresult`, `cloudflare queues`, `lease id`, `pullresult`, `ack count`, `account id`, `cloudflare api`, `job storage`, `queue api`, `base url`, `delete messages`, `ctx`, `time.duration`, `queue`
Symbols: `queue.BulkPusher`, `app.Env()`, `QUEUE_CONNECTION=cloudflare`, `queuetest.TestDriver`
[Section 13 verbatim](/go/docs/queues/sections/13-writing-a-driver.md)

### 14. Testing (8.3 KB)
Fake queues with queuetest.New to intercept jobs without execution, test individual jobs with client.Attempt, and test workers end-to-end with laraveltest.Queue.
Subheadings: Faking the queue · Testing a job · Testing chains · Testing batches · Testing the worker
Mentions: `testing`, `go test`, `assert succeeded`, `assertchained`, `importid`, `splitimport`, `podcastid`, `batch`, `batches`, `podcasts`, `unique jobs`, `chained`, `assertnotpushed`, `assertnothingpushed`, `assertreleased`, `assertdeleted`
Symbols: `AssertNotPushed[T]()`, `AssertNothingPushed()`, `Pushed[T]()`, `ProcessPodcast`, `Number()`, `AssertSucceeded`, `AssertReleased`, `AssertReleasedAfter`, `AssertDeleted`, `AssertFailed`
[Section 14 verbatim](/go/docs/queues/sections/14-testing.md)
