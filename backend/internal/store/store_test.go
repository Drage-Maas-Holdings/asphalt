package store_test

import (
	"reflect"
	"testing"
	"time"

	"asphalt/backend/internal/store"
)

// accidentDetails are the details a claim is created with and readiness never asks about.
var accidentDetails = store.Accident{
	OccurredAt:   time.Date(2026, 11, 20, 8, 15, 0, 0, time.UTC),
	Location:     "N1 Bellville off-ramp",
	IncidentType: store.IncidentCollision,
}

func TestANewClaimIsMissingTheRequiredDetails(t *testing.T) {
	got := store.Missing(store.Claim{Accident: accidentDetails})
	want := []string{
		"a vehicle",
		"a driver",
		"an accident photograph",
		"the insurer's name",
		"the policy number",
	}
	if !reflect.DeepEqual(got, want) {
		t.Fatalf("missing %q, want %q", got, want)
	}
}

func TestACompleteClaimIsMissingNothing(t *testing.T) {
	claim := store.Claim{
		Accident: accidentDetails,
		Report: store.ReportDetails{
			InsurerName:  "Example Insure",
			PolicyNumber: "POL-0042",
		},
		Vehicles: []store.Vehicle{{Registration: "CA 123-456", MakeModel: "Toyota Corolla"}},
		People:   []store.Person{{Role: store.RoleDriver, Name: "Sam Dlamini"}},
		Photos:   []store.Photo{{ID: "0123456789abcdef0123456789abcdef", ContentType: "image/png"}},
	}
	if got := store.Missing(claim); len(got) != 0 {
		t.Fatalf("missing %q, want nothing", got)
	}
}
