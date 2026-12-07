<?php

use Illuminate\Foundation\Inspiring;
use Illuminate\Support\Facades\Artisan;
use Illuminate\Support\Facades\Cache;
use Illuminate\Support\Facades\Schedule;

Artisan::command('inspire', function () {
    $this->comment(Inspiring::quote());
})->purpose('Display an inspiring quote');

// The schedule is owned by Laravel for Go (goapp/commands/schedule.go), which
// runs this file's remaining entries every minute with `artisan schedule:run`.
// Don't add `php artisan schedule:run` to cron. Moved so far: guestbook:stats,
// guestbook:thank (still a PHP command, timed in Go), and session pruning.

Schedule::call(function () {
    Cache::forever('scheduler:classic-heartbeat', now()->toDateTimeString());
})->name('classic-heartbeat')->everyMinute();

Schedule::command('model:prune')->daily();
