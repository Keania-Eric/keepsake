# Inertia

- [Introduction](/go/docs/inertia/sections/1-introduction.md)
- [The Inertia middleware](/go/docs/inertia/sections/2-the-inertia-middleware.md)
- [The root view](/go/docs/inertia/sections/3-the-root-view.md)
    - [Using another root view](/go/docs/inertia/sections/3-the-root-view.md)
- [Rendering pages](/go/docs/inertia/sections/4-rendering-pages.md)
    - [Props](/go/docs/inertia/sections/4-rendering-pages.md)
    - [Deferred props](/go/docs/inertia/sections/4-rendering-pages.md)
    - [Load when visible](/go/docs/inertia/sections/4-rendering-pages.md)
    - [Lazy and other props](/go/docs/inertia/sections/4-rendering-pages.md)
- [Shared data](/go/docs/inertia/sections/5-shared-data.md)
- [Links and prefetching](/go/docs/inertia/sections/6-links-and-prefetching.md)
    - [Prefetching](/go/docs/inertia/sections/6-links-and-prefetching.md)
- [Forms](/go/docs/inertia/sections/7-forms.md)
    - [Validation errors](/go/docs/inertia/sections/7-forms.md)
    - [Flash data](/go/docs/inertia/sections/7-forms.md)
    - [Redirects](/go/docs/inertia/sections/7-forms.md)
- [Polling](/go/docs/inertia/sections/8-polling.md)
- [Live props](/go/docs/inertia/sections/9-live-props.md)
    - [Set up the client](/go/docs/inertia/sections/9-live-props.md)
    - [Listen on one channel](/go/docs/inertia/sections/9-live-props.md)
    - [Throttle refreshes](/go/docs/inertia/sections/9-live-props.md)
    - [Broadcast new values](/go/docs/inertia/sections/9-live-props.md)
- [Error pages](/go/docs/inertia/sections/10-error-pages.md)
    - [Rendering an error as a page](/go/docs/inertia/sections/10-error-pages.md)
    - [Expired pages](/go/docs/inertia/sections/10-error-pages.md)
- [History encryption](/go/docs/inertia/sections/11-history-encryption.md)
- [Asset versioning](/go/docs/inertia/sections/12-asset-versioning.md)
- [Server-side rendering](/go/docs/inertia/sections/13-server-side-rendering.md)
- [Inspecting requests with DevTools](/go/docs/inertia/sections/14-inspecting-requests-with-devtools.md)
- [Testing pages](/go/docs/inertia/sections/15-testing-pages.md)
    - [Scoping assertions](/go/docs/inertia/sections/15-testing-pages.md)
    - [Testing partial reloads](/go/docs/inertia/sections/15-testing-pages.md)

## Sections (47.4 KB full document)

This document is split into addressable verbatim sections (< 35 KB each). The complete unsplit document is available at [full document (47.4 KB)](/go/docs/inertia/full.md).

### 1. Introduction (1.8 KB)
Inertia lets you build single-page applications by defining routes and handlers server-side that render React, Vue, or Svelte page components with props, eliminating the need for separate JSON APIs.
Mentions: `rendering pages`, `json api`, `persistent layouts`, `manual visits`, `scroll management`, `inertia`, `single-page application`, `component`, `react`, `svelte`, `javascript`, `fetching`, `vue`, `adapters`, `api`, `scroll`
[Section 1 verbatim](/go/docs/inertia/sections/1-introduction.md)

### 2. The Inertia middleware (1.7 KB)
Configure Inertia with inertia.Middleware in bootstrap/app.go, specifying shared data, error page components, root views, and options like all-errors validation and history encryption.
Mentions: `inertia`, `error page component`, `encryption history`, `rootid`, `auth.session`, `history encryption`, `error page`, `asset version`, `func`, `error`, `asset versioning`, `server error`, `status`, `root view`, `group`, `createinertiaapp`
Symbols: `AllErrors`, `createInertiaApp`, `RootID`
[Section 2 verbatim](/go/docs/inertia/sections/2-the-inertia-middleware.md)

### 3. The root view (2.4 KB)
The root view (resources/views/app.html) is an HTML template that bootstraps the frontend on initial visits, rendering the page component, props, head metadata, and optional view-only data via inertia.ViewData.
Subheadings: Using another root view
Mentions: `root view`, `helpers`, `laravel helpers`, `laravel head`, `html`, `vite build`, `body`, `debug mode`, `page component`, `component`, `dashboard`, `asset version`, `rebuilding`, `asset versioning`, `head metadata`, `inertia`
Symbols: `inertia.ViewData`, `RootView`
[Section 3 verbatim](/go/docs/inertia/sections/3-the-root-view.md)

### 4. Rendering pages (9.2 KB)
Return inertia.Render with a page component name and props from handlers, or use inertia.RenderPage with typed structs that satisfy inertia.Page for compile-time type checking.
Subheadings: Props · Deferred props · Load when visible · Lazy and other props
Mentions: `rendering pages`, `rendering`, `showuserpage`, `whenvisible`, `shared data`, `email`, `preserve big integers`, `can edit`, `whereeq`, `deferred`, `big integers`, `intersectionobserver`, `buffer prop`, `refresh`, `deferred props`, `props`
Symbols: `inertia.RenderPage`, `PreserveBigIntegers: true`, `inertia.PreserveBigIntegers(r)`, `PreserveBigIntegers`, `inertia.PreserveBigIntegers(r, false)`, `BigInt`, `.Rescue()`, `<WhenVisible>`, `IntersectionObserver`, `.Prepend()`
[Section 4 verbatim](/go/docs/inertia/sections/4-rendering-pages.md)

### 5. Shared data (2.5 KB)
Define shared data in inertia.Middleware's Share function to send data like the logged-in user to every page, with support for lazy evaluation and per-route sharing via inertia.Share.
Mentions: `shared data`, `shared`, `shares`, `shared prop`, `response carries`, `redirect`, `auth.can`, `logged-in user`, `logged-in`, `func`, `props`, `error`, `inertia`, `go`, `guests`, `belongs relationships`
Symbols: `models.CurrentUser`
[Section 5 verbatim](/go/docs/inertia/sections/5-shared-data.md)

### 6. Links and prefetching (1.6 KB)
Use Inertia's Link component for client-side navigation without full page reloads, and add the prefetch prop to cache destination pages on hover or mount for instant navigation.
Subheadings: Prefetching
Mentions: `prefetching`, `links`, `prefetch`, `cache for`, `dashboard`, `inertia link component`, `content negotiation`, `inertia link`, `link component`, `logout`, `incrementing`, `inertia`, `import`, `export default`, `feel`, `waiting`
Symbols: `GET`, `POST`, `DELETE`, `cacheFor`, `r.IsPrefetch()`
[Section 6 verbatim](/go/docs/inertia/sections/6-links-and-prefetching.md)

### 7. Forms (6.6 KB)
Inertia's Form component and useForm hook submit HTTP requests without page reloads, exposing validation errors, processing state, and support for file uploads and form resets.
Subheadings: Validation errors · Flash data · Redirects
Mentions: `forms`, `redirect`, `createpost`, `reactnode`, `toast`, `storepost`, `usepage`, `useform`, `helpers`, `allerrors`, `validation rules`, `flash data`, `form component`, `publish`, `div`, `onchange`
Symbols: `useForm`, `AllErrors: true`, `usePage().flash`, `PUT`, `PATCH`, `DELETE`, `GET`
[Section 7 verbatim](/go/docs/inertia/sections/7-forms.md)

### 8. Polling (1.1 KB)
Use the usePoll hook to refresh pages on a regular interval, with options to reload only specific props and manual start/stop control for real-time updates without WebSockets.
Mentions: `polling`, `usepoll`, `usepoll hook`, `refresh`, `stop polling`, `onclick`, `div`, `notifications`, `poll`, `export default`, `partial reload`, `interval`, `polling interval`, `import`, `inertia`, `dashboard`
Symbols: `usePoll`
[Section 8 verbatim](/go/docs/inertia/sections/8-polling.md)

### 9. Live props (5.5 KB)
Live props refresh when matching broadcast events occur, with optional BroadcastProps method to update prop values directly in the browser or trigger partial reloads for server-computed values.
Subheadings: Set up the client · Listen on one channel · Throttle refreshes · Broadcast new values
Mentions: `live props`, `props`, `refresh`, `liveon`, `broadcastprops`, `orderupdated`, `broadcaston`, `throttle refreshes`, `orderid`, `throttle`, `configureecho`, `partial reload`, `broadcast`, `broadcasts`, `event`, `orders`
Symbols: `BroadcastOn`, `OrderUpdated`, `createInertiaApp`, `echo()`, `laravel reverb:start`, `LiveOn`, `BroadcastProps`, `broadcast.ToOthers`
[Section 9 verbatim](/go/docs/inertia/sections/9-live-props.md)

### 10. Error pages (4.8 KB)
Name an error page component in ErrorPage field of inertia.Middleware to render 404s and errors with Inertia components matching your application layout, receiving status and message props.
Subheadings: Rendering an error as a page · Expired pages
Mentions: `error pages`, `error`, `redirect`, `error component`, `rendererror`, `carddeclined`, `withstatus`, `httpexception`, `expired pages`, `origin verification`, `refresh`, `error page`, `please try`, `csrf`, `csrf protection`, `expired`
Symbols: `ErrorPage`, `middleware.ErrCSRFTokenMismatch`, `renderError`, `Errors: web.Errors{Render: renderError}`, `GET`, `PUT`, `PATCH`, `DELETE`, `httpException`
[Section 10 verbatim](/go/docs/inertia/sections/10-error-pages.md)

### 11. History encryption (1.3 KB)
Enable EncryptHistory on inertia.Middleware to prevent users from accessing private pages via browser back button after logout, with per-page control via inertia.EncryptHistory and inertia.ClearHistory.
Mentions: `history encryption`, `history`, `encrypt history`, `encryption history`, `crypto api`, `invoices`, `browser history`, `history state`, `page props`, `go`, `logs`, `encryption key`, `false`, `encrypt`, `inertia`, `error page`
Symbols: `EncryptHistory`, `inertia.ClearHistory(r)`, `inertia.EncryptHistory(r)`
[Section 11 verbatim](/go/docs/inertia/sections/11-history-encryption.md)

### 12. Asset versioning (0.7 KB)
Inertia detects frontend asset version mismatches via Vite manifest hashing and triggers full page reloads automatically, with optional custom versioning via the Version function.
Mentions: `asset versioning`, `versioning`, `asset`, `asset version`, `vite build`, `assets`, `hashing`, `manifest`, `release`, `error page`, `vite`, `detects`, `git`, `func`, `javascript`, `inertia`
[Section 12 verbatim](/go/docs/inertia/sections/12-asset-versioning.md)

### 13. Server-side rendering (1.1 KB)
Enable INERTIA_SSR=true to render initial HTML on the server for instant page loads, building the SSR bundle with npm run build:ssr and running it alongside your application.
Mentions: `ssr`, `rendering`, `server-side`, `ssr server`, `inertia ssr`, `csr`, `npm run`, `initial page`, `search engines`, `npm`, `inertia`, `page load`, `engines`, `markup`, `runs`, `cloud`
Symbols: `npm run build:ssr`, `INERTIA_SSR_URL`
[Section 13 verbatim](/go/docs/inertia/sections/13-server-side-rendering.md)

### 14. Inspecting requests with DevTools (1.0 KB)
Use the Inertia DevTools browser extension to inspect props, status, and routes by setting INERTIA_DEVTOOLS_ENABLED=true, with optional INERTIA_DEVTOOLS_HOSTS for remote environments.
Mentions: `devtools`, `requests`, `inertia devtools`, `hosts`, `vite development server`, `dotenv`, `inertia`, `grouping`, `env`, `environment file`, `records`, `host`, `environment`, `subdomain`, `entries`, `remote`
Symbols: `INERTIA_DEVTOOLS_ENABLED=true`, `APP_ENV=local`, `INERTIA_DEVTOOLS_HOSTS`
[Section 14 verbatim](/go/docs/inertia/sections/14-inspecting-requests-with-devtools.md)

### 15. Testing pages (4.6 KB)
Test Inertia pages with AssertInertia, AssertProp, ReloadOnly, ReloadExcept, LoadDeferredProps, and LoadDeferredGroups to verify components, props, deferred loading, and partial reloads.
Subheadings: Scoping assertions · Testing partial reloads
Mentions: `testing pages`, `testing`, `go test`, `assertprop`, `assertpropcount`, `assertinertiamatches`, `assertinertia`, `scoping assertions`, `assert prop missing`, `assertdeferred`, `email`, `assertok`, `prop`, `named routes`, `assertmeta`, `nested props`
Symbols: `AssertInertia`, `AssertProp`, `AssertPropCount`, `AssertInertia(component)`, `AssertProp(path, want)`, `AssertPropMissing(path)`, `AssertPropCount(path, n)`, `AssertDeferred(props...)`, `AssertFlash(path, want)`, `AssertInertiaMatches(check)`
[Section 15 verbatim](/go/docs/inertia/sections/15-testing-pages.md)
