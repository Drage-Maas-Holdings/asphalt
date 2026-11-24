package api_test

import (
	"encoding/json"
	"io"
	"log/slog"
	"net/http"
	"net/http/httptest"
	"reflect"
	"strings"
	"testing"

	"asphalt/backend/internal/api"
	"asphalt/backend/internal/store"
)

func newServer() http.Handler {
	return api.New(store.NewMemory(), slog.New(slog.NewTextHandler(io.Discard, nil)))
}

func call(t *testing.T, h http.Handler, method, path, body string) *httptest.ResponseRecorder {
	t.Helper()
	req := httptest.NewRequest(method, path, strings.NewReader(body))
	rec := httptest.NewRecorder()
	h.ServeHTTP(rec, req)
	return rec
}

// claimBody is the accident details the tests create a claim from.
const claimBody = `{"occurred_at": "2026-11-20T08:15:00+02:00", "location": "N1 Bellville off-ramp", "incident_type": "collision"}`

// createClaim creates a claim and returns its id.
func createClaim(t *testing.T, h http.Handler) string {
	t.Helper()
	rec := call(t, h, "POST", "/v1/claims", claimBody)
	if rec.Code != http.StatusCreated {
		t.Fatalf("create: status %d, body %s", rec.Code, rec.Body)
	}
	var created struct {
		ID string `json:"id"`
	}
	if err := json.Unmarshal(rec.Body.Bytes(), &created); err != nil {
		t.Fatal(err)
	}
	return created.ID
}

func TestHealthzAnswersOK(t *testing.T) {
	rec := call(t, newServer(), "GET", "/healthz", "")
	if rec.Code != http.StatusOK {
		t.Fatalf("status %d", rec.Code)
	}
}

func TestBadClaimInputIsProblemDetails(t *testing.T) {
	h := newServer()
	id := createClaim(t, h)
	cases := []struct {
		name, method, path, body string
		status                   int
	}{
		{"a date in 2999", "POST", "/v1/claims", `{"occurred_at": "2999-11-20T08:15:00+02:00", "location": "N1", "incident_type": "collision"}`, http.StatusUnprocessableEntity},
		{"a blank location", "POST", "/v1/claims", `{"occurred_at": "2026-11-20T08:15:00+02:00", "location": "  ", "incident_type": "collision"}`, http.StatusUnprocessableEntity},
		{"the incident type meteor", "POST", "/v1/claims", `{"occurred_at": "2026-11-20T08:15:00+02:00", "location": "N1", "incident_type": "meteor"}`, http.StatusUnprocessableEntity},
		{"a person with the role mechanic", "POST", "/v1/claims/" + id + "/people", `{"role": "mechanic", "name": "Sam Dlamini"}`, http.StatusUnprocessableEntity},
		{"an unknown field", "POST", "/v1/claims", `{"occurred_at": "2026-11-20T08:15:00+02:00", "location": "N1", "incident_type": "collision", "colour": "red"}`, http.StatusBadRequest},
		{"not JSON", "POST", "/v1/claims", `location=N1`, http.StatusBadRequest},
		{"two objects", "POST", "/v1/claims", `{"location": "N1"} {"location": "N2"}`, http.StatusBadRequest},
		{"a large body", "POST", "/v1/claims", `{"location": "` + strings.Repeat("a", api.MaxBodyBytes) + `"}`, http.StatusRequestEntityTooLarge},
	}
	for _, c := range cases {
		t.Run(c.name, func(t *testing.T) {
			rec := call(t, h, c.method, c.path, c.body)
			if rec.Code != c.status {
				t.Fatalf("status %d, want %d", rec.Code, c.status)
			}
			if got := rec.Header().Get("Content-Type"); got != "application/problem+json" {
				t.Fatalf("content type %q", got)
			}
			var p struct {
				Status int `json:"status"`
			}
			if err := json.Unmarshal(rec.Body.Bytes(), &p); err != nil || p.Status != c.status {
				t.Fatalf("body %s", rec.Body)
			}
		})
	}
}

func TestUnknownClaimsAndListingAreNotFound(t *testing.T) {
	h := newServer()
	for _, path := range []string{"/v1/claims/0123456789abcdef0123456789abcdef", "/v1/claims"} {
		rec := call(t, h, "GET", path, "")
		if rec.Code != http.StatusNotFound {
			t.Fatalf("GET %s: status %d, want 404", path, rec.Code)
		}
		if got := rec.Header().Get("Content-Type"); got != "application/problem+json" {
			t.Fatalf("GET %s: content type %q", path, got)
		}
	}
}

func TestPoliceDetailsAreOptional(t *testing.T) {
	h := newServer()
	id := createClaim(t, h)
	body := `{"occurred_at": "2026-11-20T08:15:00+02:00", "location": "N1 Bellville off-ramp",
		"incident_type": "collision", "police_case_number": "",
		"insurer_name": "Example Insure", "policy_number": "POL-0042"}`
	rec := call(t, h, "PUT", "/v1/claims/"+id, body)
	if rec.Code != http.StatusOK {
		t.Fatalf("update: status %d, body %s", rec.Code, rec.Body)
	}
	rec = call(t, h, "GET", "/v1/claims/"+id, "")
	if rec.Code != http.StatusOK {
		t.Fatalf("read: status %d, body %s", rec.Code, rec.Body)
	}
	var claim struct {
		PoliceCaseNumber string `json:"police_case_number"`
		InsurerName      string `json:"insurer_name"`
		PolicyNumber     string `json:"policy_number"`
	}
	if err := json.Unmarshal(rec.Body.Bytes(), &claim); err != nil {
		t.Fatal(err)
	}
	if claim.PoliceCaseNumber != "" {
		t.Fatalf("police case number %q, want it empty", claim.PoliceCaseNumber)
	}
	if claim.InsurerName != "Example Insure" || claim.PolicyNumber != "POL-0042" {
		t.Fatalf("got insurer %q and policy %q", claim.InsurerName, claim.PolicyNumber)
	}
}

// TestVehiclesAndDashcamRefsAreAdded covers the two routes AGENTS.md wants a test for,
// whose store methods the contract suite covers.
func TestVehiclesAndDashcamRefsAreAdded(t *testing.T) {
	h := newServer()
	id := createClaim(t, h)
	rec := call(t, h, "POST", "/v1/claims/"+id+"/vehicles", `{"registration": "CA 123-456", "make_model": "Toyota Corolla"}`)
	if rec.Code != http.StatusCreated {
		t.Fatalf("vehicle: status %d, body %s", rec.Code, rec.Body)
	}
	rec = call(t, h, "POST", "/v1/claims/"+id+"/dashcam", `{"description": "SD card in the glovebox"}`)
	if rec.Code != http.StatusCreated {
		t.Fatalf("dashcam: status %d, body %s", rec.Code, rec.Body)
	}
	rec = call(t, h, "GET", "/v1/claims/"+id, "")
	var claim struct {
		Vehicles []struct {
			Registration string `json:"registration"`
			MakeModel    string `json:"make_model"`
		} `json:"vehicles"`
		DashcamRefs []struct {
			Description string `json:"description"`
		} `json:"dashcam_refs"`
	}
	if err := json.Unmarshal(rec.Body.Bytes(), &claim); err != nil {
		t.Fatal(err)
	}
	if len(claim.Vehicles) != 1 || claim.Vehicles[0].Registration != "CA 123-456" ||
		claim.Vehicles[0].MakeModel != "Toyota Corolla" {
		t.Fatalf("vehicles %+v", claim.Vehicles)
	}
	if len(claim.DashcamRefs) != 1 || claim.DashcamRefs[0].Description != "SD card in the glovebox" {
		t.Fatalf("dashcam refs %+v", claim.DashcamRefs)
	}
}

func TestACreatedClaimReadsBack(t *testing.T) {
	h := newServer()
	rec := call(t, h, "POST", "/v1/claims", claimBody)
	if rec.Code != http.StatusCreated {
		t.Fatalf("create: status %d, body %s", rec.Code, rec.Body)
	}
	var created map[string]any
	if err := json.Unmarshal(rec.Body.Bytes(), &created); err != nil {
		t.Fatal(err)
	}
	if created["status"] != "draft" {
		t.Fatalf("status %v, want draft", created["status"])
	}
	id, _ := created["id"].(string)
	if id == "" {
		t.Fatalf("no id in %s", rec.Body)
	}
	rec = call(t, h, "GET", "/v1/claims/"+id, "")
	if rec.Code != http.StatusOK {
		t.Fatalf("read: status %d, body %s", rec.Code, rec.Body)
	}
	var read map[string]any
	if err := json.Unmarshal(rec.Body.Bytes(), &read); err != nil {
		t.Fatal(err)
	}
	if !reflect.DeepEqual(read, created) {
		t.Fatalf("read %v, want %v", read, created)
	}
}
