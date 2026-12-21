package routes

import (
	"net/http"

	"go.laravel.com/auth"
	"go.laravel.com/config"
	"go.laravel.com/routing"
	"go.laravel.com/web"

	"app/handlers/admincustomers"
	"app/handlers/admindashboard"
	"app/handlers/adminorderdeliveries"
	"app/handlers/adminorderjobs"
	"app/handlers/adminorderphotos"
	"app/handlers/adminorderprints"
	"app/handlers/adminorders"
	"app/handlers/adminorderstages"
	"app/handlers/adminprices"
	"app/handlers/adminsettings"
	"app/handlers/adminstaff"
	"app/handlers/adminsupport"
	"app/handlers/adminsupportnotes"
	"app/handlers/invitationacceptances"
	"app/handlers/paymentreturns"
	"app/handlers/staffinvitations"
	"app/handlers/staffsessions"
	"app/handlers/welcome"
	"app/support/staffonly"
)

func Web(route *routing.Router, cfg *config.Config) {
	route.Get("/", welcome.Show)
	// Paystack checkout's callback_url (handlers/orders.ReturnPath).
	route.Get("/payments/return", paymentreturns.Show)

	// Admin (staff only).
	admin := route.Prefix("/admin")
	admin.Middleware(auth.RedirectIfAuthenticated{}).Group(func(route *routing.Router) {
		route.Get("/login", staffsessions.Create).Name("login")
		route.Post("/login", staffsessions.Store)
		route.Get("/invitations/{token}", invitationacceptances.Create).Name("invitation")
		route.Post("/invitations/{token}", invitationacceptances.Store)
	})
	admin.Middleware(auth.Authenticate{}, staffonly.Middleware{}).Group(func(route *routing.Router) {
		route.Get("/", admindashboard.Show).Name("dashboard")
		route.Get("/orders", adminorders.Index).Name("admin.orders")
		route.Get("/orders/{order}", adminorders.Show).Name("admin.orders.show")
		route.Patch("/orders/{order}", adminorders.Update)
		route.Post("/orders/{order}/stages", adminorderstages.Store)
		route.Get("/orders/{order}/job", adminorderjobs.Show).Name("admin.orders.job")
		route.Get("/orders/{order}/photos", adminorderphotos.Show).Name("admin.orders.photos")
		route.Get("/orders/{order}/print/{file}", adminorderprints.Show).Name("admin.orders.print")
		route.Patch("/orders/{order}/delivery", adminorderdeliveries.Update)
		route.Get("/customers", admincustomers.Index).Name("admin.customers")
		route.Get("/customers/{customer}", admincustomers.Show).Name("admin.customers.show")
		route.Get("/support", adminsupport.Index).Name("admin.support")
		route.Get("/support/{report}", adminsupport.Show).Name("admin.support.show")
		route.Patch("/support/{report}", adminsupport.Update)
		route.Post("/support/{report}/notes", adminsupportnotes.Store)
		route.Get("/settings", adminsettings.Show).Name("admin.settings")
		route.Patch("/settings", adminsettings.Update)
		route.Get("/prices", adminprices.Index).Name("admin.prices")
		route.Post("/prices", adminprices.Store)
		route.Get("/staff", adminstaff.Index).Name("admin.staff")
		route.Patch("/staff/{user}", adminstaff.Update)
		route.Delete("/staff/{user}", adminstaff.Destroy)
		route.Post("/staff/invitations", staffinvitations.Store)
		route.Delete("/staff/invitations/{invitation}", staffinvitations.Destroy)
		route.Post("/logout", staffsessions.Destroy).Name("logout")
	})

	route.Fallback(func(*web.Request) *web.Response {
		return web.Abort(http.StatusNotFound)
	})
}
