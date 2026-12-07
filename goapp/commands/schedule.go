package commands

import (
	"context"
	"time"

	"go.laravel.com/cache"
	"go.laravel.com/db"
	"go.laravel.com/schedule"
)

// Schedule is the app's whole schedule: Laravel for Go's scheduler owns cron
// (`app schedule:run` every minute, or `app schedule:work`), and Laravel
// Classic's scheduler no longer runs on its own.
func Schedule(ctx context.Context, s *schedule.Schedule) {
	// Moved to Go...
	s.Command("guestbook:stats").Hourly()
	s.Call("sessions:prune", func(ctx context.Context) error {
		deleted, err := db.Table("sessions").Where("last_activity", "<", time.Now().Add(-24*time.Hour).Unix()).Delete(ctx)
		if err != nil {
			return err
		}
		// Laravel PHP's guestbook page shows this, read from the shared cache.
		return cache.Put(ctx, "scheduler:sessions-pruned", map[string]any{
			"at": time.Now().UTC().Format(time.DateTime), "deleted": deleted,
		}, 24*time.Hour)
	}).Hourly()

	// Laravel Classic commands, timed here, run with the embedded PHP...
	s.Command("artisan guestbook:thank").EveryMinute().WithoutOverlapping()

	// ...and whatever is still in Laravel Classic's routes/console.php, such
	// as closures and Schedule::job entries not ported yet. Once that file
	// schedules nothing, delete this task.
	s.Command("artisan schedule:run").EveryMinute().Name("classic schedule")
}
