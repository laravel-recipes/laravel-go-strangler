<?php

namespace App\Providers;

use App\Jobs\ThankSigner;
use Illuminate\Support\Facades\Queue;
use Illuminate\Support\ServiceProvider;

class AppServiceProvider extends ServiceProvider
{
    /**
     * Register any application services.
     */
    public function register(): void
    {
        //
    }

    /**
     * Bootstrap any application services.
     */
    public function boot(): void
    {
        // Jobs ported to Laravel for Go go on the "go" queue, which only the
        // Go worker (`app queue:work`) takes. The PHP worker keeps "default".
        Queue::route(ThankSigner::class, queue: 'go');
    }
}
