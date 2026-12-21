package factories

import (
	"go.laravel.com/factory"

	"app/models"
)

var User = factory.New(func(fake *factory.Faker) models.User {
	name := fake.Name()

	return models.User{
		Name:        &name,
		Contact:     fake.Unique().Email(),
		ContactType: models.ContactEmail,
	}
})
