# Laravel Go strangler

A working example of moving a Laravel PHP app to [Laravel for Go](https://github.com/laravel/go-framework) one piece at a time. The Go app serves the PHP app from the same process: routes, commands, jobs and scheduled tasks move to Go one at a time, and everything that hasn't moved still runs in PHP. Visitors share one session and one login across both. When nothing is left in PHP, delete it.

- [`app/`](app) is the Laravel PHP app being replaced (Laravel 13): a guestbook, session login and an account page.
- [`goapp/`](goapp) is the Laravel for Go app that serves it. It uses [go-classic](https://github.com/laravel-recipes/go-classic) to embed the PHP app and share its sessions, cache and queues, and a [php-embed](https://github.com/laravel-recipes/php-embed) build of PHP.

Every response has an `X-Served-By` header: `go`, `php` (classic mode, which boots Laravel per request), `php-octane` (an opted-in Octane route) or `php-static`.

## What has moved to Go so far

| Piece | PHP original | Go |
| --- | --- | --- |
| Routes | `POST /guestbook`, `POST /login` | `routes/web.go`, `handlers/` |
| Pages | `/guestbook`, `/account` (still in PHP) | `/go/guestbook`, `/go/account`, ports that read the same session and data |
| Command | `guestbook:stats` (deleted from PHP) | `commands/` |
| Job | `App\Jobs\ThankSigner` (PHP still dispatches it) | `jobs/thank_signer.go`; PHP routes it to the `go` queue with `Queue::route` |
| Schedule | `routes/console.php` | `commands/schedule.go` owns cron; unported entries run as `artisan …` tasks |
| Octane | `GET /guestbook` opted in | `routes/php.go` |

## Moving the next piece

- **A route:** write the handler in Go and add it to `routes/web.go`. It's more specific than the PHP wildcard in `routes/php.go`, so it wins at once. Delete the PHP route when you're sure.
- **A command:** port it to `commands/` and delete the PHP class. Until then, `./app artisan <command>` runs it in PHP.
- **A job:** port it with `JobName()` returning the PHP class name, then add `Queue::route(TheJob::class, queue: 'go')` to the PHP app. Go's worker takes the `go` queue only.
- **A scheduled task:** add it to `commands/schedule.go` and remove it from `routes/console.php`. The `artisan schedule:run` task runs what's left.
- **Octane:** to keep Octane speed for a PHP route whose code is Octane-safe, add `route.Handle("GET /path", app.Octane)` to `routes/php.go`.

Schema stays with the PHP app's migrations until a table's last writer moves to Go.

## Deploy to Laravel Cloud

Create an application from this repository. Cloud detects `goapp` as a Laravel Go app.

| Setting | Value |
| --- | --- |
| Application root directory | `goapp` |
| Build command | `./cloud-build.sh` |
| Start command | `./app` |
| Deploy command | `./app artisan migrate --force` |
| Resources | a Postgres or MySQL database, and a Valkey cache |
| Background process | `./app queue:work` |
| Scheduler | On |
| Variables | `SESSION_DRIVER=redis`, `QUEUE_CONNECTION=redis`, `REDIS_CACHE_DB=0` (Cloud's Valkey has one database) |

`cloud-build.sh` downloads the pinned php-embed release, links it into `./app`, installs the PHP app's Composer dependencies with that PHP, and copies the PHP app next to the binary. Both apps use the `APP_KEY` Cloud generates. Create a first user with a one-off command: `./app artisan tinker --execute="App\Models\User::create([...])"`.

## Run it locally

You need Go 1.27, PostgreSQL, Redis, and a php-embed build for your machine. Releases are Linux arm64 only, so elsewhere build one with php-embed's `build.sh` and pass it in:

```sh
cd goapp && PHP_EMBED_ARCHIVE=/path/to/php-embed-8.5.13-linux-x86_64.tar.gz ./build.sh
(cd ../app && ../goapp/.php/bin/php ../goapp/.php/composer.phar install)   # or your own composer
cp ../app/.env.example ../app/.env && cp .env.example .env               # point both at the same database and Redis
./app artisan migrate --seed
PORT=8000 ./run.sh      # the web server
./queue.sh              # the Go queue worker
./schedule.sh           # the scheduler, for Go and PHP tasks
```

Don't use SQLite: Go's SQLite driver and PHP's can't see each other's locks in one process.

## Limits

- Go and PHP share `.env` values through the process environment, so keys both read (`APP_KEY`, `APP_NAME`, `SESSION_*`) must agree.
- Octane routes pick up PHP code changes only after a restart.
- See [go-classic](https://github.com/laravel-recipes/go-classic#requirements-and-limits) for what the shared sessions, cache and queues cover.
