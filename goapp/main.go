package main

import (
	"log/slog"

	laravel "go.laravel.com"

	"github.com/laravel-recipes/go-classic/php"

	"app/bootstrap"
)

func main() {
	phpApp, stop := php.Boot(slog.Default())
	defer stop()

	laravel.Run(bootstrap.Options(phpApp))
}
