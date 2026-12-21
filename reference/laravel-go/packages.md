# Package Development

- [Introduction](/go/docs/packages/sections/1-introduction.md)
- [Creating a package](/go/docs/packages/sections/2-creating-a-package.md)
- [The Register method](/go/docs/packages/sections/3-the-register-method.md)
    - [What a package can add](/go/docs/packages/sections/3-the-register-method.md)
    - [Registering additional packages](/go/docs/packages/sections/3-the-register-method.md)
    - [Custom registrar builders](/go/docs/packages/sections/3-the-register-method.md)
- [Installing a package](/go/docs/packages/sections/4-installing-a-package.md)
    - [Adding the module](/go/docs/packages/sections/4-installing-a-package.md)
    - [Listing the package](/go/docs/packages/sections/4-installing-a-package.md)
- [Configuration](/go/docs/packages/sections/5-configuration.md)
- [Services](/go/docs/packages/sections/6-services.md)
- [Routes](/go/docs/packages/sections/7-routes.md)
- [Middleware](/go/docs/packages/sections/8-middleware.md)
- [Views](/go/docs/packages/sections/9-views.md)
- [Assets](/go/docs/packages/sections/10-assets.md)
    - [Building assets with Vite](/go/docs/packages/sections/10-assets.md)
- [Migrations](/go/docs/packages/sections/11-migrations.md)
    - [Seeders](/go/docs/packages/sections/11-migrations.md)
- [Commands and scheduled tasks](/go/docs/packages/sections/12-commands-and-scheduled-tasks.md)
- [Feature flags](/go/docs/packages/sections/13-feature-flags.md)
- [Errors](/go/docs/packages/sections/14-errors.md)
- [Logging](/go/docs/packages/sections/15-logging.md)
- [Checks at startup](/go/docs/packages/sections/16-checks-at-startup.md)
- [Testing packages](/go/docs/packages/sections/17-testing-packages.md)

## Sections (34.8 KB full document)

This document is split into addressable verbatim sections (< 35 KB each). The complete unsplit document is available at [full document (34.8 KB)](/go/docs/packages/full.md).

### 1. Introduction (0.8 KB)
Packages are reusable Go modules that implement laravel.Package and add settings, services, routes, views, assets, migrations, and more to Laravel applications through the Register method.
Mentions: `laravel packages`, `go module`, `inspiring`, `laravel package`, `go`, `register method`, `routes`, `views`, `quotes`, `provider`, `register`, `module`, `assets`, `serves`, `sdk`, `admin`
[Section 1 verbatim](/go/docs/packages/sections/1-introduction.md)

### 2. Creating a package (0.2 KB)
Create a Go module with go mod init, then add Laravel as a dependency with go get to establish the foundation for building a Laravel package.
Mentions: `go.laravel.com`, `go`, `module`, `shell`
[Section 2 verbatim](/go/docs/packages/sections/2-creating-a-package.md)

### 3. The Register method (8.2 KB)
The Register method on a type implementing laravel.Package is the entry point where packages read settings and add all functionality to the application during startup.
Subheadings: What a package can add · Registering additional packages · Custom registrar builders
Mentions: `register method`, `register`, `workflowstore`, `slackactions`, `quotes`, `loghandler`, `featurestore`, `notification channels`, `viewfuncs`, `console`, `log handler`, `sessionstore`, `cachestores`, `sessionstores`, `queueconnection`, `queueconnections`
Symbols: `Env()`, `Config()`, `API`, `ViewFuncs`, `db:seed`, `LogHandler`, `CacheStore`, `SessionStore`, `FeatureStore`, `WorkflowStore`
[Section 3 verbatim](/go/docs/packages/sections/3-the-register-method.md)

### 4. Installing a package (1.8 KB)
Install Laravel packages in two steps: add the module with go get, then list the package in bootstrap/app.go's Packages slice to activate it.
Subheadings: Adding the module · Listing the package
Mentions: `installing`, `application startup`, `module`, `packages`, `go`, `laravel package`, `go.mod`, `latest version`, `go.laravel.com`, `import`, `root directory`, `block`, `eager loading`, `views`, `alongside`, `migrations`
[Section 4 verbatim](/go/docs/packages/sections/4-installing-a-package.md)

### 5. Configuration (2.4 KB)
Read package settings from environment variables via app.Env() and support configuration callbacks via New() to let applications override defaults in code.
Mentions: `configuration`, `quotes`, `config struct`, `register`, `func`, `header`, `built-in`, `inspiring`, `environment`, `go`, `functions`, `env`, `fill`, `string`, `error`, `api`
Symbols: `app.Env()`, `builtIn`, `INSPIRE_HEADER=maybe`
[Section 5 verbatim](/go/docs/packages/sections/5-configuration.md)

### 6. Services (1.2 KB)
Register package values with app.Services and provide a From() helper so handlers, jobs, and commands can retrieve the package's service from their context.
Mentions: `quotes`, `services of`, `register`, `ctx`, `reach`, `func`, `panics`, `context`, `belongs to`, `jobs`, `go`, `random`, `didn`, `holds`, `belongs relationships`, `worker`
Symbols: `laravel.ServicesOf`
[Section 6 verbatim](/go/docs/packages/sections/6-services.md)

### 7. Routes (1.6 KB)
Add routes to web, API, or bare groups using app.Web(), app.API(), or app.Bare(); namespace route names and channel patterns with your package name to avoid collisions.
Mentions: `routes`, `webhook`, `route files`, `api prefix`, `quotes`, `func`, `group`, `csrf`, `presence channels`, `channels`, `broadcasts`, `api`, `shaped`, `route`, `go`, `random`
[Section 7 verbatim](/go/docs/packages/sections/7-routes.md)

### 8. Middleware (0.8 KB)
Register global, web, or API middleware with app.Middleware and conditionally apply it based on package configuration read during the Register method.
Mentions: `middleware`, `addinspiration`, `response headers`, `quotes`, `register`, `checking`, `global`, `func`, `attach`, `receives`, `header`, `headers`, `go`, `api`
Symbols: `AddInspiration`, `m.Remove(inspire.AddInspiration{})`
[Section 8 verbatim](/go/docs/packages/sections/8-middleware.md)

### 9. Views (1.4 KB)
Embed views with //go:embed, register them under a namespace with app.Views, and reference them using the namespace::name syntax in applications.
Mentions: `views`, `vendorasset`, `helpers`, `html/template`, `laravel helpers`, `quotes`, `web.view`, `csrf field`, `go`, `func`, `route`, `var`, `register`, `return err`, `document`, `answers`
Symbols: `csrfField`, `vendorAsset`, `inspire::quote`, `laravel vendor:publish inspire quote`
[Section 9 verbatim](/go/docs/packages/sections/9-views.md)

### 10. Assets (2.6 KB)
Embed stylesheets, scripts, and images with //go:embed, register them with app.Assets, and reference them via vendorAsset helper; build Vite assets before release and commit the dist directory.
Subheadings: Building assets with Vite
Mentions: `assets`, `vendorasset`, `app.js`, `package assets`, `defineconfig`, `cache busting`, `building assets`, `asset versioning`, `vite`, `register`, `vite build`, `admin dashboard`, `go`, `var`, `return err`, `css`
Symbols: `vendorAsset`
[Section 10 verbatim](/go/docs/packages/sections/10-assets.md)

### 11. Migrations (1.3 KB)
Ship database migrations in a migrations package, list them in an All variable, and register with app.Migrations; also provide seeders with app.Seeders for required initial data.
Subheadings: Seeders
Mentions: `migrations`, `seeders`, `seeder`, `invoices`, `test database`, `rows`, `go`, `runs`, `module`, `database`, `replace`, `db`, `writes`, `migrate`, `builds`, `table`
Symbols: `laraveltest.RefreshDatabase`, `make:migration`, `2026_11_11_090000_create_invoices_table`, `db:seed`, `billing:plans`
[Section 11 verbatim](/go/docs/packages/sections/11-migrations.md)

### 12. Commands and scheduled tasks (2.3 KB)
Register console commands via app.Commands with names starting with your package name, and schedule recurring jobs with app.Schedule and app.Jobs for email or background work.
Mentions: `scheduled tasks`, `artisan`, `listquotes`, `quotes`, `console`, `run recurring`, `creating jobs`, `email`, `inspiring`, `event subscribers`, `ctx`, `register`, `func`, `daily at`, `command`, `morning`
Symbols: `inspire:list`
[Section 12 verbatim](/go/docs/packages/sections/12-commands-and-scheduled-tasks.md)

### 13. Feature flags (0.7 KB)
Define feature flags with feature.Define, register them with app.Features using package-namespaced names, and check them in handlers with feature.Active().
Mentions: `feature flags`, `feature toggling`, `feature.define`, `feature.active`, `flag`, `quotes`, `func`, `roll`, `var`, `register`, `error`, `ctx`, `false`, `go`
Symbols: `feature.Active(r, NewPicker)`
[Section 13 verbatim](/go/docs/packages/sections/13-feature-flags.md)

### 14. Errors (1.7 KB)
Implement StatusCode() on error types for HTTP status mapping and pass web.Errors to app.Errors for custom error rendering, logging, and field filtering.
Mentions: `error`, `carddeclined`, `render`, `func`, `register`, `statuscode`, `old input`, `map`, `string`, `bug`, `precedence`, `rather`, `go`, `billing`, `reporting`, `numbers`
Symbols: `StatusCode`
[Section 14 verbatim](/go/docs/packages/sections/14-errors.md)

### 15. Logging (1.0 KB)
Use app.LogHandler to inject your package's slog.Handler so it receives every log record; use slog.NewMultiHandler to pass records to both your tracker and the application's handler.
Mentions: `logging`, `log channels`, `slog`, `application logs`, `func`, `receives`, `records`, `logs`, `register`, `sees`, `error`, `channels`, `ctx`, `context`, `go`
Symbols: `app.LogHandler`, `slog.NewMultiHandler`, `web.RequestID(ctx)`
[Section 15 verbatim](/go/docs/packages/sections/15-logging.md)

### 16. Checks at startup (1.1 KB)
Return errors from Register to prevent application startup when configuration is invalid; ensure Register is idempotent by assigning rather than appending to package state.
Mentions: `package checks`, `register`, `header`, `quotes`, `rather`, `break`, `identify`, `error`, `lists`, `migrations`, `func`, `immediately`, `builds`, `go`, `string`, `deploy`
[Section 16 verbatim](/go/docs/packages/sections/16-checks-at-startup.md)

### 17. Testing packages (4.8 KB)
Create a newApp helper that passes laravel.Options with your package to laraveltest.New, support test-specific overrides with variadic laraveltest.Option, and test startup checks with laravel.New directly.
Mentions: `testing packages`, `testing`, `go test`, `helpers`, `assertheadermissing`, `assertok`, `shared application`, `package migrations`, `startup check`, `nline`, `packages`, `func`, `application instance`, `default environment`, `fakes`, `go`
Symbols: `_test.go`, `inspire_test.go`, `inspire_test`, `_test`, `newApp`, `t.Parallel()`, `t.Helper()`, `helpers_test.go`, `package inspire_test`, `*_test.go`
[Section 17 verbatim](/go/docs/packages/sections/17-testing-packages.md)
