<?php

namespace App\Listeners;

/**
 * Closes the Octane worker's Redis connections after each request, as
 * Octane's DisconnectFromDatabases does for SQL. Managed Redis such as Laravel
 * Cloud's Valkey drops idle connections, and Predis would otherwise fail the
 * next request with "Stream is already at the end".
 */
class DisconnectFromRedis
{
    public function handle($event): void
    {
        if (! $event->sandbox->resolved('redis')) {
            return;
        }

        foreach ($event->sandbox->make('redis')->connections() ?? [] as $connection) {
            method_exists($connection, 'disconnect')
                ? $connection->disconnect()
                : $connection->client()->disconnect();
        }
    }
}
