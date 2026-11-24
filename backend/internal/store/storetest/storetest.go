// Package storetest is the contract every Store adapter passes. Each adapter has a test
// that calls Run with a function returning a fresh, empty store.
package storetest

import (
	"context"
	"errors"
	"fmt"
	"regexp"
	"testing"
	"time"

	"asphalt/backend/internal/store"
)

var (
	idPattern        = regexp.MustCompile(`^[0-9a-f]{32}$`)
	referencePattern = regexp.MustCompile(`^AS-[0-9A-Z]{6}$`)
)

// accident is the details every test creates a claim from.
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

// Run runs every contract test against stores made by fresh.
func Run(t *testing.T, fresh func(t *testing.T) store.Store) {
	t.Helper()
	ctx := context.Background()

	t.Run("a created claim reads back as a draft with an id and reference", func(t *testing.T) {
		s := fresh(t)
		want := accident(t)
		created, err := s.CreateClaim(ctx, want)
		if err != nil {
			t.Fatal(err)
		}
		got, err := s.Claim(ctx, created.ID)
		if err != nil {
			t.Fatal(err)
		}
		if got.Status != store.StatusDraft {
			t.Fatalf("status %q, want draft", got.Status)
		}
		if !got.Accident.OccurredAt.Equal(want.OccurredAt) ||
			got.Accident.Location != want.Location ||
			got.Accident.IncidentType != want.IncidentType {
			t.Fatalf("accident %+v, want %+v", got.Accident, want)
		}
		if !idPattern.MatchString(got.ID) {
			t.Fatalf("id %q, want 32 hex characters", got.ID)
		}
		if !referencePattern.MatchString(got.Reference) {
			t.Fatalf("reference %q, want AS- and 6 characters of 0-9 and A-Z", got.Reference)
		}
		second, err := s.CreateClaim(ctx, want)
		if err != nil {
			t.Fatal(err)
		}
		if second.ID == got.ID {
			t.Fatal("two claims share an id")
		}
	})

	t.Run("parties and dashcam references read back in order", func(t *testing.T) {
		s := fresh(t)
		created, err := s.CreateClaim(ctx, accident(t))
		if err != nil {
			t.Fatal(err)
		}
		vehicle, err := store.NewVehicle("CA 123-456", "Toyota Corolla")
		if err != nil {
			t.Fatal(err)
		}
		got, err := s.AddVehicle(ctx, created.ID, vehicle)
		if err != nil {
			t.Fatal(err)
		}
		if len(got.Vehicles) != 1 || got.Vehicles[0] != vehicle {
			t.Fatalf("after adding a vehicle got %+v", got.Vehicles)
		}
		want := []struct {
			role store.Role
			name string
		}{
			{store.RoleDriver, "Sam Dlamini"},
			{store.RolePassenger, "Alex Botha"},
			{store.RoleOtherParty, "Chris Naidoo"},
			{store.RoleWitness, "Lee Naidoo"},
		}
		for _, w := range want {
			person, err := store.NewPerson(w.role, w.name, "")
			if err != nil {
				t.Fatal(err)
			}
			if got, err = s.AddPerson(ctx, created.ID, person); err != nil {
				t.Fatal(err)
			}
		}
		ref, err := store.NewDashcamRef("SD card in the glovebox")
		if err != nil {
			t.Fatal(err)
		}
		if _, err := s.AddDashcamRef(ctx, created.ID, ref); err != nil {
			t.Fatal(err)
		}

		got, err = s.Claim(ctx, created.ID)
		if err != nil {
			t.Fatal(err)
		}
		if len(got.Vehicles) != 1 || got.Vehicles[0] != vehicle {
			t.Fatalf("vehicles %+v", got.Vehicles)
		}
		if len(got.People) != len(want) {
			t.Fatalf("got %d people, want %d: %+v", len(got.People), len(want), got.People)
		}
		for i, w := range want {
			if got.People[i].Role != w.role || got.People[i].Name != w.name {
				t.Fatalf("person %d is %+v, want %s %s", i, got.People[i], w.role, w.name)
			}
		}
		if len(got.DashcamRefs) != 1 || got.DashcamRefs[0] != ref {
			t.Fatalf("dashcam refs %+v", got.DashcamRefs)
		}
	})

	t.Run("a claim holds at most 20 photographs", func(t *testing.T) {
		s := fresh(t)
		created, err := s.CreateClaim(ctx, accident(t))
		if err != nil {
			t.Fatal(err)
		}
		for i := 0; i < store.MaxPhotos; i++ {
			photo := store.Photo{
				ID:          fmt.Sprintf("%032x", i),
				ContentType: "image/png",
				AddedAt:     time.Date(2026, 11, 20, 8, 15, i, 0, time.UTC),
			}
			if _, err := s.AddPhoto(ctx, created.ID, photo); err != nil {
				t.Fatalf("photo %d: %v", i, err)
			}
		}
		twentyFirst := store.Photo{
			ID:          fmt.Sprintf("%032x", store.MaxPhotos),
			ContentType: "image/jpeg",
			AddedAt:     time.Date(2026, 11, 20, 8, 16, 0, 0, time.UTC),
		}
		if _, err := s.AddPhoto(ctx, created.ID, twentyFirst); !errors.Is(err, store.ErrTooManyPhotos) {
			t.Fatalf("the 21st photograph gave %v, want ErrTooManyPhotos", err)
		}
		got, err := s.Claim(ctx, created.ID)
		if err != nil {
			t.Fatal(err)
		}
		if len(got.Photos) != store.MaxPhotos {
			t.Fatalf("the claim lists %d photographs, want %d", len(got.Photos), store.MaxPhotos)
		}
	})

	t.Run("a photograph reads back by id", func(t *testing.T) {
		s := fresh(t)
		created, err := s.CreateClaim(ctx, accident(t))
		if err != nil {
			t.Fatal(err)
		}
		want := store.Photo{
			ID:          "0123456789abcdef0123456789abcdef",
			ContentType: "image/jpeg",
			AddedAt:     time.Date(2026, 11, 20, 8, 15, 0, 0, time.UTC),
		}
		if _, err := s.AddPhoto(ctx, created.ID, want); err != nil {
			t.Fatal(err)
		}
		got, err := s.Photo(ctx, created.ID, want.ID)
		if err != nil {
			t.Fatal(err)
		}
		if got.ID != want.ID || got.ContentType != want.ContentType || !got.AddedAt.Equal(want.AddedAt) {
			t.Fatalf("photo %+v, want %+v", got, want)
		}
		const photoID = "fedcba9876543210fedcba9876543210"
		if _, err := s.Photo(ctx, created.ID, photoID); !errors.Is(err, store.ErrNotFound) {
			t.Fatalf("an unknown photo id gave %v, want ErrNotFound", err)
		}
		if _, err := s.Photo(ctx, photoID, want.ID); !errors.Is(err, store.ErrNotFound) {
			t.Fatalf("a photo under the wrong claim gave %v, want ErrNotFound", err)
		}
	})

	t.Run("updated report details read back", func(t *testing.T) {
		s := fresh(t)
		created, err := s.CreateClaim(ctx, accident(t))
		if err != nil {
			t.Fatal(err)
		}
		want := store.ReportDetails{
			PoliceCaseNumber: "CAS 123/11/2026",
			InsurerName:      "Example Insure",
			PolicyNumber:     "POL-0042",
		}
		if _, err := s.UpdateClaim(ctx, created.ID, created.Accident, want); err != nil {
			t.Fatal(err)
		}
		got, err := s.Claim(ctx, created.ID)
		if err != nil {
			t.Fatal(err)
		}
		if got.Report != want {
			t.Fatalf("report %+v, want %+v", got.Report, want)
		}
		if !got.Accident.OccurredAt.Equal(created.Accident.OccurredAt) ||
			got.Accident.Location != created.Accident.Location {
			t.Fatalf("the accident details changed: %+v", got.Accident)
		}
	})

	t.Run("an unknown claim id is not found", func(t *testing.T) {
		s := fresh(t)
		const id = "0123456789abcdef0123456789abcdef"
		vehicle, err := store.NewVehicle("CA 123-456", "Toyota Corolla")
		if err != nil {
			t.Fatal(err)
		}
		person, err := store.NewPerson(store.RoleDriver, "Sam Dlamini", "")
		if err != nil {
			t.Fatal(err)
		}
		ref, err := store.NewDashcamRef("SD card in the glovebox")
		if err != nil {
			t.Fatal(err)
		}
		checks := []struct {
			name string
			call func() (store.Claim, error)
		}{
			{"read", func() (store.Claim, error) { return s.Claim(ctx, id) }},
			{"update", func() (store.Claim, error) {
				return s.UpdateClaim(ctx, id, accident(t), store.ReportDetails{})
			}},
			{"add a vehicle", func() (store.Claim, error) { return s.AddVehicle(ctx, id, vehicle) }},
			{"add a person", func() (store.Claim, error) { return s.AddPerson(ctx, id, person) }},
			{"add a dashcam reference", func() (store.Claim, error) { return s.AddDashcamRef(ctx, id, ref) }},
		}
		for _, check := range checks {
			if _, err := check.call(); !errors.Is(err, store.ErrNotFound) {
				t.Errorf("%s gave %v, want ErrNotFound", check.name, err)
			}
		}
	})

	t.Run("a store answers ping", func(t *testing.T) {
		if err := fresh(t).Ping(ctx); err != nil {
			t.Fatal(err)
		}
	})
}
