package seeders

import (
	"context"

	laravel "go.laravel.com"

	"app/database/factories"
	"app/models"
)

var All = []laravel.Seeder{
	{Name: "database", Run: database, WithoutEvents: true},
	{Name: "staff", Run: staff, WithoutEvents: true},
}

func database(ctx context.Context) error {
	// _, err := factories.User.CreateMany(ctx, 10)

	name := "Tolu Adeyemi"
	_, err := factories.User.Create(ctx, func(user *models.User) {
		user.Name = &name
		user.Contact = "+2348120001122"
		user.ContactType = models.ContactPhone
	})

	return err
}
