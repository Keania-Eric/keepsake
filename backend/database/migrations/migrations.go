package migrations

import "go.laravel.com/db"

var All = []db.Migration{
	{Name: "0001_01_01_000000_create_users_table", Run: createUsersTable},
	{Name: "0001_01_01_000001_create_sessions_table", Run: createSessionsTable},
	{Name: "0001_01_01_000002_create_cache_table", Run: createCacheTable},
	{Name: "0001_01_01_000003_create_jobs_table", Run: createJobsTable},
	{Name: "2026_12_21_000000_create_sign_in_codes_table", Run: createSignInCodesTable},
	{Name: "2026_12_21_000001_create_api_tokens_table", Run: createAPITokensTable},
	{Name: "2026_12_21_000002_create_social_accounts_table", Run: createSocialAccountsTable},
	{Name: "2026_12_22_000000_create_photos_table", Run: createPhotosTable},
	{Name: "2026_12_22_000001_create_books_table", Run: createBooksTable},
	{Name: "2026_12_22_000002_create_book_photos_table", Run: createBookPhotosTable},
	{Name: "2026_12_23_000000_create_orders_table", Run: createOrdersTable},
	{Name: "2026_12_24_000000_add_staff_to_users", Run: addStaffToUsers},
	{Name: "2026_12_24_000001_sessions_user_uuid", Run: sessionsUserUUID},
	{Name: "2026_12_24_000002_create_order_events", Run: createOrderEvents},
	{Name: "2026_12_24_000003_staff_roles_and_invitations", Run: staffRolesAndInvitations},
	{Name: "2026_12_24_000004_create_price_lists", Run: createPriceLists},
	{Name: "2026_12_24_000005_create_support", Run: createSupport},
	{Name: "2026_12_24_000006_widen_order_event_values", Run: widenOrderEventValues},
	{Name: "2026_12_25_000000_add_job_numbers", Run: addJobNumbers},
}
