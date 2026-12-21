package bootstrap

import (
	laravel "go.laravel.com"
	"go.laravel.com/auth"
	"go.laravel.com/config"
	"go.laravel.com/db"
	"go.laravel.com/db/postgres"
	"go.laravel.com/inertia"
	"go.laravel.com/middleware"
	"go.laravel.com/web"

	"app/commands"
	"app/database/migrations"
	"app/database/schema"
	"app/database/seeders"
	"app/jobs"
	"app/listeners"
	"app/models"
	"app/resources"
	"app/routes"
	"app/services"
)

func Options() laravel.Options {
	return laravel.Options{
		Routes: laravel.Routes{
			Web:       routes.Web,
			API:       routes.API,
			Channels:  routes.Channels,
			Health:    "/up",
			APIPrefix: "/api/v1",
		},
		Middleware: func(m *laravel.Middleware, cfg *config.Config) {
			// The app's browser build uploads photos to the local disk's signed
			// URLs (development); S3 buckets answer CORS with their own policy.
			m.Replace(middleware.HandleCORS{Paths: []string{"api/*", "storage/private/local/*"}})

			// Staff sign in with the email they're known by (users.contact).
			m.Web.Append(auth.Session[models.User]{Username: "contact"})

			m.Web.Append(inertia.Middleware{
				Share:          share,
				ErrorPage:      "Error",
				EncryptHistory: true,
			})
		},
		Views: resources.Views,
		Users: []laravel.UserProvider{laravel.Users[models.User](models.Users{})},

		Drivers:    []db.Driver{postgres.Driver},
		Migrations: migrations.All,
		Schema:     schema.Dumps,
		Seeders:    seeders.All,

		Commands:  commands.All,
		Schedule:  commands.Schedule,
		Listeners: listeners.All,
		Jobs:      jobs.All,

		Services: laravel.BuildServices(services.New),
	}
}

func share(r *web.Request) (inertia.Props, error) {
	props := inertia.Props{
		"name":   config.From(r).App.Name,
		"status": r.Session().Get("status"),
	}
	if u := models.CurrentUser(r); u != nil && u.IsStaff() {
		props["auth.staff"] = map[string]string{"name": deref(u.Name), "email": u.Contact, "role": string(*u.Role)}
	}

	return props, nil
}

func deref(s *string) string {
	if s == nil {
		return ""
	}

	return *s
}
