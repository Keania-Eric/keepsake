# Database

- [Introduction](/go/docs/database/sections/1-introduction.md)
- [Configuration](/go/docs/database/sections/2-configuration.md)
    - [Drivers](/go/docs/database/sections/2-configuration.md)
    - [SQLite](/go/docs/database/sections/2-configuration.md)
    - [Defining more connections](/go/docs/database/sections/2-configuration.md)
    - [Time precision](/go/docs/database/sections/2-configuration.md)
    - [Driver options](/go/docs/database/sections/2-configuration.md)
    - [Short-lived passwords](/go/docs/database/sections/2-configuration.md)
- [Running queries](/go/docs/database/sections/3-running-queries.md)
    - [Running a select query](/go/docs/database/sections/3-running-queries.md)
    - [Running insert, update, and delete statements](/go/docs/database/sections/3-running-queries.md)
    - [Binding values](/go/docs/database/sections/3-running-queries.md)
    - [Mapping rows to structs](/go/docs/database/sections/3-running-queries.md)
    - [Returning inserted IDs](/go/docs/database/sections/3-running-queries.md)
    - [JSON columns and types of your own](/go/docs/database/sections/3-running-queries.md)
    - [Enums, UUIDs, and IP addresses](/go/docs/database/sections/3-running-queries.md)
    - [Dates, times, and decimals](/go/docs/database/sections/3-running-queries.md)
    - [Streaming results](/go/docs/database/sections/3-running-queries.md)
    - [Handling errors](/go/docs/database/sections/3-running-queries.md)
- [Transactions](/go/docs/database/sections/4-transactions.md)
    - [Handling deadlocks](/go/docs/database/sections/4-transactions.md)
    - [Work after the commit](/go/docs/database/sections/4-transactions.md)
    - [Observing a transaction](/go/docs/database/sections/4-transactions.md)
    - [Managing a transaction yourself](/go/docs/database/sections/4-transactions.md)
    - [Concurrent work in a transaction](/go/docs/database/sections/4-transactions.md)
- [Using more than one database](/go/docs/database/sections/5-using-more-than-one-database.md)
    - [Opening databases at runtime](/go/docs/database/sections/5-using-more-than-one-database.md)
- [Read and write connections](/go/docs/database/sections/6-read-and-write-connections.md)
    - [Preventing stale reads across requests](/go/docs/database/sections/6-read-and-write-connections.md)
- [Logging queries](/go/docs/database/sections/7-logging-queries.md)
- [Listening for queries](/go/docs/database/sections/8-listening-for-queries.md)
- [Using database/sql directly](/go/docs/database/sections/9-using-databasesql-directly.md)
- [Testing](/go/docs/database/sections/10-testing.md)

## Sections (51.4 KB full document)

This document is split into addressable verbatim sections (< 35 KB each). The complete unsplit document is available at [full document (51.4 KB)](/go/docs/database/full.md).

### 1. Introduction (0.8 KB)
Laravel Go provides first-party support for PostgreSQL, MySQL, MariaDB, and SQLite using database/sql, with queries routed through models, the query builder, or raw SQL within contexts and transactions.
Mentions: `raw sql`, `database/sql`, `query builder`, `sql`, `raw`, `query`, `context`, `database connections`, `models`, `database`, `go`, `sqlite`, `mariadb`, `transactions`, `first-party`, `read replicas`
[Section 1 verbatim](/go/docs/database/sections/1-introduction.md)

### 2. Configuration (9.1 KB)
Configure database connections via DATABASE_URL in .env with driver auto-selection (postgres://, mysql://, mariadb://, sqlite:), and register drivers in bootstrap/app.go; short-lived passwords and RDS/Aurora IAM authentication supported.
Subheadings: Drivers · SQLite · Defining more connections · Time precision · Driver options · Short-lived passwords
Mentions: `configuration`, `aurora`, `max`, `iam authentication`, `sqlite`, `secrets manager`, `database url`, `datetime precision`, `microsecond precision`, `allowcleartextpasswords`, `mariadb`, `drivers`, `tls`, `driver`, `connection`, `pool`
Symbols: `DATABASE_URL`, `postgres://`, `mysql://`, `mariadb://`, `sqlite:`, `sqlite:///var/data/app.sqlite`, `DB_CONNECTION`, `DB_MAX_CONNECTIONS`, `MaxConnections`, `search_path`
[Section 2 verbatim](/go/docs/database/sections/2-configuration.md)

### 3. Running queries (18.8 KB)
Execute queries with db.Select, db.SelectOne, and db.Exec using ? placeholders for parameter binding; classify errors with db.FailureOf() to handle unique violations, foreign key violations, deadlocks, and connection failures consistently across drivers.
Subheadings: Running a select query · Running insert, update, and delete statements · Binding values · Mapping rows to structs · Returning inserted IDs · JSON columns and types of your own · Enums, UUIDs, and IP addresses · Dates, times, and decimals
Mentions: `running queries`, `queries`, `email`, `db.exec`, `db.select`, `audit logs`, `preferences`, `user summary`, `results`, `mapping rows`, `date.date`, `returning inserted`, `inserted ids`, `binding values`, `time.time`, `event subscribers`
Symbols: `db.SelectOne`, `SelectOne`, `*db.NotFoundError`, `db.SelectInto`, `db.SelectOneInto`, `db.SelectSets`, `RowsAffected`, `NULL`, `in ()`, `CreatedAt`
[Section 3 verbatim](/go/docs/database/sections/3-running-queries.md)

### 4. Transactions (10.9 KB)
Use db.Transaction to run functions atomically with automatic rollback on error, db.TransactionValue for returning values, and db.Concurrent() for concurrent work and nested transactions within a goroutine.
Subheadings: Handling deadlocks · Work after the commit · Observing a transaction · Managing a transaction yourself · Concurrent work in a transaction
Mentions: `transactions`, `email`, `db.exec`, `transaction`, `ctx`, `orderid`, `deadlocks`, `return err`, `database records`, `validation rules`, `transaction with attempts`, `aftercommit`, `background jobs`, `begin`, `rollback`, `func`
Symbols: `*db.NotFoundError`, `db.TransactionValue`, `db.TransactionValueWithAttempts`, `TransactionValue`, `db.InTransaction(ctx)`, `db.InTransaction`, `db.ErrTransactionEnded`, `db.ErrCursorOpen`, `TransactionWithAttempts`, `AfterCommit`
[Section 4 verbatim](/go/docs/database/sections/4-transactions.md)

### 5. Using more than one database (2.6 KB)
Route queries to named connections with db.Connection(ctx, name), open runtime databases with db.Open() for per-customer schemas, and conditionally write SQL based on driver dialect with db.Postgres, db.MySQL, db.MariaDB, db.SQLite.
Subheadings: Opening databases at runtime
Mentions: `database`, `db.select`, `raw sql`, `db.exec`, `ctx`, `reporting`, `pool`, `sql`, `case sensitive`, `context`, `region`, `connection`, `query`, `queries`, `query builder`, `raw`
Symbols: `db.MySQL`, `db.MariaDB`
[Section 5 verbatim](/go/docs/database/sections/5-using-more-than-one-database.md)

### 6. Read and write connections (3.8 KB)
Send SELECT queries to read replicas via DB_READ_HOSTS (host-only or full URLs) while writes use the primary, with per-connection primary override via DB_WRITE_URL and sticky writes within the same request.
Subheadings: Preventing stale reads across requests
Mentions: `write connections`, `database connections`, `writeurl`, `readhosts`, `lockforupdate`, `sharedlock`, `console`, `replica`, `hosts`, `preventstaledatabasereads`, `db`, `database url`, `replicas`, `raw queries`, `stale reads`, `writes`
Symbols: `DB_READ_HOSTS`, `DATABASE_URL`, `DB_WRITE_URL`, `WriteURL`, `ReadHosts`, `LockForUpdate`, `SharedLock`, `DB_STICKY`, `config.NeverSticky`, `db.ReadFromWriter`
[Section 6 verbatim](/go/docs/database/sections/6-read-and-write-connections.md)

### 7. Logging queries (0.6 KB)
Enable query logging with LOG_LEVEL=debug to see SQL, duration, and request IDs without exposed bound values in structured logs.
Mentions: `logging`, `queries`, `query logging`, `log level`, `request id`, `query`, `sql`, `application runs`, `runs`, `took`, `logs`, `text`, `postgres`
Symbols: `LOG_LEVEL`
[Section 7 verbatim](/go/docs/database/sections/7-logging-queries.md)

### 8. Listening for queries (1.3 KB)
Register a QueryListener in bootstrap/app.go to monitor every query across all connections, capturing SQL, duration, dialect, and connection name for performance reporting and observability.
Mentions: `queries`, `savepoints`, `listener`, `sql`, `rollbacks`, `transactions`, `query`, `rows`, `application runs`, `ctx`, `connection`, `func`, `context`, `go.laravel.com`, `runs`, `reporting`
Symbols: `QueryListener`, `db.ExecutedQuery`, `SQL`
[Section 8 verbatim](/go/docs/database/sections/8-listening-for-queries.md)

### 9. Using database/sql directly (1.1 KB)
Access underlying *sql.DB via db.From() or Pool() to use database/sql methods directly with libraries like sqlc; transactions join database/sql queries when called within db.Transaction.
Mentions: `database/sql`, `sql.db`, `query context`, `transaction`, `pool`, `library`, `queries`, `join`, `sql`, `web.abort`, `driver`, `sqlite`, `query`, `listeners`, `row`, `context`
Symbols: `ExecContext`, `QueryContext`, `QueryRowContext`, `PrepareContext`, `, and so on on PostgreSQL, and`, `on MySQL and SQLite. A missing row is`
[Section 9 verbatim](/go/docs/database/sections/9-using-databasesql-directly.md)

### 10. Testing (0.7 KB)
Use laraveltest.RefreshDatabase to provision isolated per-test databases, run migrations, and auto-rollback transactions; supports database assertions, seeding, and clean state between tests.
Mentions: `testing`, `go test`, `database assertions`, `seeding`, `transaction`, `database`, `ends`, `migrations`, `query`, `runs`, `requests`
Symbols: `laraveltest.RefreshDatabase`, `laravel_test_1`, `client.Context()`
[Section 10 verbatim](/go/docs/database/sections/10-testing.md)
