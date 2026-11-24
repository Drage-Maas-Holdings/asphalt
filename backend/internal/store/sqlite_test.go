package store_test

import (
	"context"
	"database/sql"
	"path/filepath"
	"sync"
	"testing"
	"time"

	"asphalt/backend/internal/store"
	"asphalt/backend/internal/store/storetest"
)

// accident is the details a claim is created from in this file.
func accident(t *testing.T) store.Accident {
	t.Helper()
	a, err := store.NewAccident(
		time.Date(2026, 11, 20, 8, 15, 0, 0, time.FixedZone("SAST", 2*60*60)),
		"N1 Bellville off-ramp", store.IncidentCollision, "",
	)
	if err != nil {
		t.Fatal(err)
	}
	return a
}

func TestSQLiteKeepsTheContract(t *testing.T) {
	storetest.Run(t, func(t *testing.T) store.Store { return opened(t)(store.NewSQLite(context.Background(), tempDB(t))) })
}

func TestSQLiteKeepsClaimsAcrossARestart(t *testing.T) {
	ctx := context.Background()
	path := tempDB(t)
	first := opened(t)(store.NewSQLite(ctx, path))
	claim, err := first.CreateClaim(ctx, accident(t))
	if err != nil {
		t.Fatal(err)
	}
	vehicle, err := store.NewVehicle("CA 123-456", "Toyota Corolla")
	if err != nil {
		t.Fatal(err)
	}
	if _, err := first.AddVehicle(ctx, claim.ID, vehicle); err != nil {
		t.Fatal(err)
	}
	driver, err := store.NewPerson(store.RoleDriver, "Sam Dlamini", "")
	if err != nil {
		t.Fatal(err)
	}
	if _, err := first.AddPerson(ctx, claim.ID, driver); err != nil {
		t.Fatal(err)
	}
	if err := first.Close(); err != nil {
		t.Fatal(err)
	}

	second := opened(t)(store.NewSQLite(ctx, path))
	got, err := second.Claim(ctx, claim.ID)
	if err != nil {
		t.Fatal(err)
	}
	if len(got.Vehicles) != 1 || got.Vehicles[0] != vehicle {
		t.Fatalf("after reopening vehicles %+v", got.Vehicles)
	}
	if len(got.People) != 1 || got.People[0] != driver {
		t.Fatalf("after reopening people %+v", got.People)
	}
}

func TestSQLiteWritesTakeTurnsWithoutLockErrors(t *testing.T) {
	ctx := context.Background()
	s := opened(t)(store.NewSQLite(ctx, tempDB(t)))
	a := accident(t)
	var wg sync.WaitGroup
	errs := make(chan error, 50)
	created := make(chan string, 50)
	for range 50 {
		wg.Go(func() {
			claim, err := s.CreateClaim(ctx, a)
			if err != nil {
				errs <- err
				return
			}
			created <- claim.ID
			if _, err := s.Claim(ctx, claim.ID); err != nil {
				errs <- err
			}
		})
	}
	wg.Wait()
	close(errs)
	close(created)
	for err := range errs {
		t.Error(err)
	}
	count := 0
	for range created {
		count++
	}
	if count != 50 {
		t.Fatalf("got %d claims, want 50", count)
	}
}

func TestSQLiteUsesWALMode(t *testing.T) {
	path := tempDB(t)
	opened(t)(store.NewSQLite(context.Background(), path))
	db, err := sql.Open("sqlite", "file:"+path)
	if err != nil {
		t.Fatal(err)
	}
	defer db.Close()
	var mode string
	if err := db.QueryRow("PRAGMA journal_mode").Scan(&mode); err != nil || mode != "wal" {
		t.Fatalf("journal_mode is %q, %v", mode, err)
	}
}

func tempDB(t *testing.T) string { return filepath.Join(t.TempDir(), "test.db") }

// opened fails the test when NewSQLite failed, and closes the store when the test ends.
func opened(t *testing.T) func(*store.SQLite, error) *store.SQLite {
	return func(s *store.SQLite, err error) *store.SQLite {
		t.Helper()
		if err != nil {
			t.Fatal(err)
		}
		t.Cleanup(func() { s.Close() })
		return s
	}
}
