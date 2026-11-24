// Package storetest is the contract every Store adapter passes. Each adapter has a test
// that calls Run with a function returning a fresh, empty store.
package storetest

import (
	"context"
	"errors"
	"fmt"
	"reflect"
	"regexp"
	"slices"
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

// complete creates a claim with every detail readiness needs and returns its id.
func complete(t *testing.T, ctx context.Context, s store.Store) string {
	t.Helper()
	created, err := s.CreateClaim(ctx, accident(t))
	if err != nil {
		t.Fatal(err)
	}
	vehicle, err := store.NewVehicle("CA 123-456", "Toyota Corolla")
	if err != nil {
		t.Fatal(err)
	}
	if _, err := s.AddVehicle(ctx, created.ID, vehicle); err != nil {
		t.Fatal(err)
	}
	driver, err := store.NewPerson(store.RoleDriver, "Sam Dlamini", "")
	if err != nil {
		t.Fatal(err)
	}
	if _, err := s.AddPerson(ctx, created.ID, driver); err != nil {
		t.Fatal(err)
	}
	photo := store.Photo{
		ID:          "0123456789abcdef0123456789abcdef",
		ContentType: "image/png",
		AddedAt:     time.Date(2026, 11, 20, 8, 15, 0, 0, time.UTC),
	}
	if _, err := s.AddPhoto(ctx, created.ID, photo); err != nil {
		t.Fatal(err)
	}
	report := store.ReportDetails{InsurerName: "Example Insure", PolicyNumber: "POL-0042"}
	if _, err := s.UpdateClaim(ctx, created.ID, created.Accident, report); err != nil {
		t.Fatal(err)
	}
	return created.ID
}

// moveTo walks a complete claim along the listed changes until it is at status.
func moveTo(t *testing.T, ctx context.Context, s store.Store, id string, status store.Status) {
	t.Helper()
	order := []store.Status{store.StatusDraft, store.StatusReady, store.StatusSubmitted, store.StatusClosed}
	for _, next := range order[1 : slices.Index(order, status)+1] {
		if _, err := s.MoveClaim(ctx, id, next); err != nil {
			t.Fatalf("moving to %s: %v", status, err)
		}
	}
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

	t.Run("ready is refused while details are missing", func(t *testing.T) {
		s := fresh(t)
		created, err := s.CreateClaim(ctx, accident(t))
		if err != nil {
			t.Fatal(err)
		}
		_, err = s.MoveClaim(ctx, created.ID, store.StatusReady)
		var notReady *store.ErrNotReady
		if !errors.As(err, &notReady) {
			t.Fatalf("moving an incomplete claim to ready gave %v, want ErrNotReady", err)
		}
		if !slices.Contains(notReady.Missing, "a vehicle") {
			t.Fatalf("missing %q, want it to name a vehicle", notReady.Missing)
		}
		got, err := s.Claim(ctx, created.ID)
		if err != nil {
			t.Fatal(err)
		}
		if got.Status != store.StatusDraft {
			t.Fatalf("status %q after a refused move, want draft", got.Status)
		}
	})

	t.Run("only the listed status changes are allowed", func(t *testing.T) {
		cases := []struct {
			name    string
			from    store.Status
			to      store.Status
			allowed bool
		}{
			{"draft to ready", store.StatusDraft, store.StatusReady, true},
			{"ready to draft", store.StatusReady, store.StatusDraft, true},
			{"ready to submitted", store.StatusReady, store.StatusSubmitted, true},
			{"submitted to closed", store.StatusSubmitted, store.StatusClosed, true},
			{"draft to submitted", store.StatusDraft, store.StatusSubmitted, false},
			{"submitted to draft", store.StatusSubmitted, store.StatusDraft, false},
			{"closed to ready", store.StatusClosed, store.StatusReady, false},
		}
		for _, c := range cases {
			t.Run(c.name, func(t *testing.T) {
				s := fresh(t)
				id := complete(t, ctx, s)
				moveTo(t, ctx, s, id, c.from)
				got, err := s.MoveClaim(ctx, id, c.to)
				if c.allowed {
					if err != nil {
						t.Fatalf("%s to %s: %v", c.from, c.to, err)
					}
					if got.Status != c.to {
						t.Fatalf("%s to %s gave status %q", c.from, c.to, got.Status)
					}
					return
				}
				if !errors.Is(err, store.ErrBadTransition) {
					t.Fatalf("%s to %s gave %v, want ErrBadTransition", c.from, c.to, err)
				}
				after, err := s.Claim(ctx, id)
				if err != nil {
					t.Fatal(err)
				}
				if after.Status != c.from {
					t.Fatalf("a refused change left the claim %q, want %q", after.Status, c.from)
				}
			})
		}
	})

	t.Run("a claim outside draft refuses edits", func(t *testing.T) {
		s := fresh(t)
		id := complete(t, ctx, s)
		if _, err := s.MoveClaim(ctx, id, store.StatusReady); err != nil {
			t.Fatal(err)
		}
		before, err := s.Claim(ctx, id)
		if err != nil {
			t.Fatal(err)
		}
		vehicle, err := store.NewVehicle("CJ 987-654", "VW Polo")
		if err != nil {
			t.Fatal(err)
		}
		person, err := store.NewPerson(store.RolePassenger, "Alex Botha", "")
		if err != nil {
			t.Fatal(err)
		}
		ref, err := store.NewDashcamRef("SD card in the glovebox")
		if err != nil {
			t.Fatal(err)
		}
		extra := store.Photo{
			ID:          "fedcba9876543210fedcba9876543210",
			ContentType: "image/jpeg",
			AddedAt:     time.Date(2026, 11, 20, 9, 0, 0, 0, time.UTC),
		}
		edits := []struct {
			name string
			call func() (store.Claim, error)
		}{
			{"update", func() (store.Claim, error) {
				return s.UpdateClaim(ctx, id, accident(t), store.ReportDetails{
					InsurerName: "Other Insure", PolicyNumber: "POL-9999",
				})
			}},
			{"add a vehicle", func() (store.Claim, error) { return s.AddVehicle(ctx, id, vehicle) }},
			{"add a person", func() (store.Claim, error) { return s.AddPerson(ctx, id, person) }},
			{"add a dashcam reference", func() (store.Claim, error) { return s.AddDashcamRef(ctx, id, ref) }},
			{"add a photograph", func() (store.Claim, error) { return s.AddPhoto(ctx, id, extra) }},
		}
		for _, edit := range edits {
			if _, err := edit.call(); !errors.Is(err, store.ErrNotDraft) {
				t.Errorf("%s gave %v, want ErrNotDraft", edit.name, err)
			}
		}
		after, err := s.Claim(ctx, id)
		if err != nil {
			t.Fatal(err)
		}
		if !reflect.DeepEqual(after, before) {
			t.Fatalf("a refused edit changed the claim:\ngot  %+v\nwant %+v", after, before)
		}
	})

	t.Run("a store answers ping", func(t *testing.T) {
		if err := fresh(t).Ping(ctx); err != nil {
			t.Fatal(err)
		}
	})
}
