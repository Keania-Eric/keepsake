# Authentication

- [Introduction](/go/docs/authentication/sections/1-introduction.md)
- [Setting up](/go/docs/authentication/sections/2-setting-up.md)
    - [Your user type](/go/docs/authentication/sections/2-setting-up.md)
    - [The session middleware](/go/docs/authentication/sections/2-setting-up.md)
    - [Finding users yourself](/go/docs/authentication/sections/2-setting-up.md)
    - [Naming pages](/go/docs/authentication/sections/2-setting-up.md)
- [Logging users in](/go/docs/authentication/sections/3-logging-users-in.md)
    - [Attempting a login](/go/docs/authentication/sections/3-logging-users-in.md)
    - [Throttling login attempts](/go/docs/authentication/sections/3-logging-users-in.md)
    - [Remembering users](/go/docs/authentication/sections/3-logging-users-in.md)
    - [Logging in a user you already have](/go/docs/authentication/sections/3-logging-users-in.md)
    - [Handling a failed login yourself](/go/docs/authentication/sections/3-logging-users-in.md)
- [Retrieving the logged-in user](/go/docs/authentication/sections/4-retrieving-the-logged-in-user.md)
- [Protecting routes](/go/docs/authentication/sections/5-protecting-routes.md)
    - [Redirecting guests](/go/docs/authentication/sections/5-protecting-routes.md)
    - [Pages for guests only](/go/docs/authentication/sections/5-protecting-routes.md)
- [Logging out](/go/docs/authentication/sections/6-logging-out.md)
    - [Logging out the current device](/go/docs/authentication/sections/6-logging-out.md)
    - [Logging out other devices](/go/docs/authentication/sections/6-logging-out.md)
- [Changing a password](/go/docs/authentication/sections/7-changing-a-password.md)
- [Stateless authentication](/go/docs/authentication/sections/8-stateless-authentication.md)
    - [Fallback guards](/go/docs/authentication/sections/8-stateless-authentication.md)
    - [Optional authentication](/go/docs/authentication/sections/8-stateless-authentication.md)
- [Events](/go/docs/authentication/sections/9-events.md)
- [Testing](/go/docs/authentication/sections/10-testing.md)

## Sections (34.0 KB full document)

This document is split into addressable verbatim sections (< 35 KB each). The complete unsplit document is available at [full document (34.0 KB)](/go/docs/authentication/full.md).

### 1. Introduction (1.0 KB)
Laravel's session-based authentication validates passwords, maintains login sessions with remember-me cookies, handles password reset and email verification, and uses middleware and user queries to identify users on each request.
Mentions: `email`, `session cookie`, `auth.session`, `from storage`, `request guard`, `social login`, `authentication`, `users table`, `queries`, `microsoft`, `social`, `verifying`, `google`, `addresses`, `perform`, `checking`
[Section 1 verbatim](/go/docs/authentication/sections/1-introduction.md)

### 2. Setting up (6.4 KB)
New Laravel applications include a User model implementing auth.Authenticatable with ID, password hash, and remember token methods, storing authentication state in the users table.
Subheadings: Your user type · The session middleware · Finding users yourself · Naming pages
Mentions: `email`, `auth.session`, `wherenull`, `authpassword`, `package migrations`, `finding users`, `naming pages`, `redirect`, `named routes`, `users table`, `session middleware`, `user model`, `logged-in`, `login`, `ctx`, `time.time`
Symbols: `remember_token`, `StartSession`, `auth.ModelUsers`, `suspended_at`, `RedirectIfAuthenticated`, `RequireVerifiedEmail`
[Section 2 verbatim](/go/docs/authentication/sections/2-setting-up.md)

### 3. Logging users in (8.4 KB)
The auth.Attempt and auth.AttemptThrottled functions validate email and password credentials, log users in with optional remember tokens, and dispatch LoginFailed and LoggedIn events.
Subheadings: Attempting a login · Throttling login attempts · Remembering users · Logging in a user you already have · Handling a failed login yourself
Mentions: `logging users`, `logging`, `email`, `auth.attempt`, `rememberfor`, `login form`, `failed login`, `auth.session`, `hash password rule`, `auth.login`, `signup`, `login`, `form field`, `rate.attempt`, `rate.clear`, `loginfailed`
Symbols: `auth.RedirectIntendedRoute`, `auth.RedirectIntended`, `BCRYPT_ROUNDS`, `auth.AttemptThrottled`, `remember_web`, `auth.ViaRemember`, `RememberFor`, `LoginFailed`, `suspended_at`, `SuspendedAt *time.Time`
[Section 3 verbatim](/go/docs/authentication/sections/3-logging-users-in.md)

### 4. Retrieving the logged-in user (3.3 KB)
Retrieve the authenticated user in handlers with r.User[models.User](), in context-based code with auth.User(), and in templates with the user function; jobs require auth.WithUser to access the authenticated user.
Mentions: `logged-in user`, `logged-in`, `retrieving`, `shared data`, `publishpost`, `ctx`, `currentuser`, `auth.authorize`, `context`, `func`, `listener`, `session middleware`, `go`, `abilities`, `job`, `import`
Symbols: `models.CurrentUser`, `auth.WithUser`
[Section 4 verbatim](/go/docs/authentication/sections/4-retrieving-the-logged-in-user.md)

### 5. Protecting routes (1.5 KB)
The auth.Authenticate middleware restricts access to logged-in users, redirects guests to the login route, stores intended URLs for post-login redirection, and returns 401 for JSON requests without authentication.
Subheadings: Redirecting guests · Pages for guests only
Mentions: `protecting routes`, `routes`, `redirect`, `login`, `redirecting guests`, `guests`, `route`, `logged-in`, `func`, `group`, `go`, `url`, `routing`, `attach`, `form`, `import`
Symbols: `GET`, `auth.RedirectIntended`, `auth.ErrUnauthenticated`, `auth.RedirectIfAuthenticated`
[Section 5 verbatim](/go/docs/authentication/sections/5-protecting-routes.md)

### 6. Logging out (3.0 KB)
auth.Logout clears session data, issues new session ID and CSRF token, invalidates remember-me cookies across all devices, and optionally integrates with Inertia history encryption to prevent browser back button access.
Subheadings: Logging out the current device · Logging out other devices
Mentions: `logging`, `logoutotherdevices`, `device`, `encryption history`, `current password`, `encrypt history`, `update password`, `csrf`, `csrf token`, `password`, `web.fail`, `history encryption`, `password hash`, `cookies`, `func`, `csrf protection`
Symbols: `inertia.ClearHistory`, `auth.LogoutCurrentDevice`, `auth.UpdatePassword`, `auth.CurrentPassword`, `UpdatePassword`
[Section 6 verbatim](/go/docs/authentication/sections/6-logging-out.md)

### 7. Changing a password (1.7 KB)
auth.UpdatePassword hashes and stores a new password while keeping the current device logged in and invalidating all other sessions via password fingerprint verification.
Mentions: `password`, `changing`, `update password`, `hash password rule`, `current password`, `unlocked`, `func`, `hash`, `form`, `web.fail`, `hashes`, `bcrypt`, `device`, `keeps`, `logged-in user`, `logged-in`
Symbols: `auth.UpdatePassword`
[Section 7 verbatim](/go/docs/authentication/sections/7-changing-a-password.md)

### 8. Stateless authentication (3.6 KB)
Request guards authenticate stateless API clients using bearer tokens, API keys, or signed credentials by inspecting requests and returning matching users, with auth.Via() chaining guards and optional session fallback.
Subheadings: Fallback guards · Optional authentication
Mentions: `stateless authentication`, `authentication`, `orsession`, `request guard`, `session guard`, `fallback-guards`, `logoutcurrentdevice`, `authentication middleware`, `guests`, `api token`, `auth.can`, `update password`, `validatecsrftoken`, `api tokens`, `guards`, `optional`
Symbols: `api_token`, `Authorization: Bearer`, `LogoutCurrentDevice`, `UpdatePassword`, `.OrSession()`, `ValidateCSRFToken`, `POST`, `PUT`, `PATCH`, `DELETE`
[Section 8 verbatim](/go/docs/authentication/sections/8-stateless-authentication.md)

### 9. Events (2.4 KB)
Laravel dispatches authentication events including Registered, AttemptingLogin, LoginFailed, LoggedIn, LoggedOut, CurrentDeviceLoggedOut, OtherDevicesLoggedOut, PasswordReset, and EmailVerified for listener subscription.
Mentions: `events`, `attemptthrottled`, `logoutcurrentdevice`, `password change`, `email`, `passwordreset`, `login`, `update password`, `reset token`, `verifyemail`, `reset email`, `resetpassword`, `listener`, `event`, `logout`, `logs`
Symbols: `auth.LoggedIn[models.User]`, `LoginThrottled`, `AttemptThrottled`, `AttemptingLogin`, `CredentialsValidated[U]`, `LoginFailed[U]`, `LoggedIn[U]`, `UserAuthenticated[U]`, `LoggedOut[U]`, `CurrentDeviceLoggedOut[U]`
[Section 9 verbatim](/go/docs/authentication/sections/9-events.md)

### 10. Testing (1.6 KB)
Test authenticated requests with client.ActingAs(&user), test login flow with credentials posting, and verify authentication state with AssertAuthenticated, AssertAuthenticatedAs(&user), and AssertGuest assertions.
Mentions: `testing`, `go test`, `actingas`, `assertauthenticatedas`, `email`, `assertcookiepresent`, `assertok`, `assertguest`, `failed login`, `login`, `logged-in user`, `request guard`, `logged-in`, `user factory`, `password`, `test client`
Symbols: `ActingAs`, `AssertAuthenticated`, `AssertAuthenticatedAs(&user)`, `AssertGuest`
[Section 10 verbatim](/go/docs/authentication/sections/10-testing.md)
