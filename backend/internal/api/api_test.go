package api_test

import (
	"bytes"
	"encoding/json"
	"io"
	"log/slog"
	"net/http"
	"net/http/httptest"
	"reflect"
	"strings"
	"testing"

	"asphalt/backend/internal/api"
	"asphalt/backend/internal/evidence"
	"asphalt/backend/internal/store"
)

func newServer() http.Handler {
	return api.New(store.NewMemory(), evidence.NewMemory(), slog.New(slog.NewTextHandler(io.Discard, nil)))
}

func call(t *testing.T, h http.Handler, method, path, body string) *httptest.ResponseRecorder {
	t.Helper()
	req := httptest.NewRequest(method, path, strings.NewReader(body))
	rec := httptest.NewRecorder()
	h.ServeHTTP(rec, req)
	return rec
}

func callBytes(t *testing.T, h http.Handler, method, path string, body []byte) *httptest.ResponseRecorder {
	t.Helper()
	req := httptest.NewRequest(method, path, bytes.NewReader(body))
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

// onePixelPNG is a 1x1 PNG, enough for http.DetectContentType and an unchanged round trip.
var onePixelPNG = []byte{
	0x89, 0x50, 0x4e, 0x47, 0x0d, 0x0a, 0x1a, 0x0a,
	0x00, 0x00, 0x00, 0x0d, 0x49, 0x48, 0x44, 0x52,
	0x00, 0x00, 0x00, 0x01, 0x00, 0x00, 0x00, 0x01,
	0x08, 0x06, 0x00, 0x00, 0x00, 0x1f, 0x15, 0xc4,
	0x89, 0x00, 0x00, 0x00, 0x0a, 0x49, 0x44, 0x41,
	0x54, 0x78, 0x9c, 0x63, 0x00, 0x01, 0x00, 0x00,
	0x05, 0x00, 0x01, 0x0d, 0x0a, 0x2d, 0xb4, 0x00,
	0x00, 0x00, 0x00, 0x49, 0x45, 0x4e, 0x44, 0xae,
	0x42, 0x60, 0x82,
}

func TestAnUploadedPhotoIsServedBack(t *testing.T) {
	h := newServer()
	id := createClaim(t, h)
	rec := callBytes(t, h, "POST", "/v1/claims/"+id+"/photos", onePixelPNG)
	if rec.Code != http.StatusCreated {
		t.Fatalf("upload: status %d, body %s", rec.Code, rec.Body)
	}
	var claim struct {
		Photos []struct {
			ID          string `json:"id"`
			ContentType string `json:"content_type"`
		} `json:"photos"`
	}
	if err := json.Unmarshal(rec.Body.Bytes(), &claim); err != nil {
		t.Fatal(err)
	}
	if len(claim.Photos) != 1 || claim.Photos[0].ContentType != "image/png" {
		t.Fatalf("photos %+v, want one image/png", claim.Photos)
	}
	rec = call(t, h, "GET", "/v1/claims/"+id+"/photos/"+claim.Photos[0].ID, "")
	if rec.Code != http.StatusOK {
		t.Fatalf("download: status %d, body %s", rec.Code, rec.Body)
	}
	if got := rec.Header().Get("Content-Type"); got != "image/png" {
		t.Fatalf("content type %q, want image/png", got)
	}
	if !bytes.Equal(rec.Body.Bytes(), onePixelPNG) {
		t.Fatalf("downloaded %d bytes, want the %d uploaded", rec.Body.Len(), len(onePixelPNG))
	}
}

func TestRefusedPhotosAreProblemDetails(t *testing.T) {
	gif := []byte("GIF89a" + strings.Repeat("\x00", 16))
	tooLarge := make([]byte, 8<<20+1)
	copy(tooLarge, []byte{0xff, 0xd8, 0xff, 0xe0}) // the first bytes of a JPEG
	cases := []struct {
		name   string
		body   []byte
		filled int
		status int
	}{
		{"a GIF", gif, 0, http.StatusUnsupportedMediaType},
		{"plain text", []byte("not an image"), 0, http.StatusUnsupportedMediaType},
		{"a JPEG over 8 MB", tooLarge, 0, http.StatusRequestEntityTooLarge},
		{"a 21st photograph", onePixelPNG, 20, http.StatusConflict},
	}
	for _, c := range cases {
		t.Run(c.name, func(t *testing.T) {
			h := newServer()
			id := createClaim(t, h)
			for i := 0; i < c.filled; i++ {
				rec := callBytes(t, h, "POST", "/v1/claims/"+id+"/photos", onePixelPNG)
				if rec.Code != http.StatusCreated {
					t.Fatalf("photo %d: status %d, body %s", i, rec.Code, rec.Body)
				}
			}
			rec := callBytes(t, h, "POST", "/v1/claims/"+id+"/photos", c.body)
			if rec.Code != c.status {
				t.Fatalf("status %d, want %d, body %s", rec.Code, c.status, rec.Body)
			}
			if got := rec.Header().Get("Content-Type"); got != "application/problem+json" {
				t.Fatalf("content type %q, want application/problem+json", got)
			}
			var p struct {
				Status int    `json:"status"`
				Detail string `json:"detail"`
			}
			if err := json.Unmarshal(rec.Body.Bytes(), &p); err != nil || p.Status != c.status {
				t.Fatalf("body %s", rec.Body)
			}
			if p.Detail == "" {
				t.Fatalf("no message in %s", rec.Body)
			}
			rec = call(t, h, "GET", "/v1/claims/"+id, "")
			var claim struct {
				Photos []json.RawMessage `json:"photos"`
			}
			if err := json.Unmarshal(rec.Body.Bytes(), &claim); err != nil {
				t.Fatal(err)
			}
			if len(claim.Photos) != c.filled {
				t.Fatalf("the claim lists %d photographs, want %d", len(claim.Photos), c.filled)
			}
		})
	}
}

func TestPhotosAreServedOnlyUnderTheirClaim(t *testing.T) {
	h := newServer()
	claimA, claimB := createClaim(t, h), createClaim(t, h)
	rec := callBytes(t, h, "POST", "/v1/claims/"+claimA+"/photos", onePixelPNG)
	if rec.Code != http.StatusCreated {
		t.Fatalf("upload: status %d, body %s", rec.Code, rec.Body)
	}
	var uploaded struct {
		Photos []struct {
			ID string `json:"id"`
		} `json:"photos"`
	}
	if err := json.Unmarshal(rec.Body.Bytes(), &uploaded); err != nil {
		t.Fatal(err)
	}
	if len(uploaded.Photos) != 1 {
		t.Fatalf("photos %+v", uploaded.Photos)
	}
	photoID := uploaded.Photos[0].ID
	const unknown = "0123456789abcdef0123456789abcdef"
	for _, owner := range []string{claimB, unknown} {
		rec = call(t, h, "GET", "/v1/claims/"+owner+"/photos/"+photoID, "")
		if rec.Code != http.StatusNotFound {
			t.Fatalf("under %s: status %d, want 404, body %s", owner, rec.Code, rec.Body)
		}
		if got := rec.Header().Get("Content-Type"); got != "application/problem+json" {
			t.Fatalf("under %s: content type %q", owner, got)
		}
	}
	rec = call(t, h, "GET", "/v1/claims/"+claimA+"/photos/"+photoID, "")
	if rec.Code != http.StatusOK {
		t.Fatalf("under its own claim: status %d, body %s", rec.Code, rec.Body)
	}
}

// completeClaim creates a claim through the API and fills in every detail readiness needs.
func completeClaim(t *testing.T, h http.Handler) string {
	t.Helper()
	id := createClaim(t, h)
	steps := []struct{ method, path, body string }{
		{"POST", "/v1/claims/" + id + "/vehicles", `{"registration": "CA 123-456", "make_model": "Toyota Corolla"}`},
		{"POST", "/v1/claims/" + id + "/people", `{"role": "driver", "name": "Sam Dlamini"}`},
		{"PUT", "/v1/claims/" + id, `{"occurred_at": "2026-11-20T08:15:00+02:00",
			"location": "N1 Bellville off-ramp", "incident_type": "collision",
			"insurer_name": "Example Insure", "policy_number": "POL-0042"}`},
	}
	for _, step := range steps {
		if rec := call(t, h, step.method, step.path, step.body); rec.Code != http.StatusOK && rec.Code != http.StatusCreated {
			t.Fatalf("%s %s: status %d, body %s", step.method, step.path, rec.Code, rec.Body)
		}
	}
	if rec := callBytes(t, h, "POST", "/v1/claims/"+id+"/photos", onePixelPNG); rec.Code != http.StatusCreated {
		t.Fatalf("photo: status %d, body %s", rec.Code, rec.Body)
	}
	return id
}

func TestReadyNamesWhatIsMissing(t *testing.T) {
	h := newServer()
	id := createClaim(t, h)
	rec := call(t, h, "GET", "/v1/claims/"+id, "")
	if rec.Code != http.StatusOK {
		t.Fatalf("read: status %d, body %s", rec.Code, rec.Body)
	}
	var claim struct {
		Missing []string `json:"missing"`
	}
	if err := json.Unmarshal(rec.Body.Bytes(), &claim); err != nil {
		t.Fatal(err)
	}
	want := []string{
		"a vehicle", "a driver", "an accident photograph", "the insurer's name", "the policy number",
	}
	if !reflect.DeepEqual(claim.Missing, want) {
		t.Fatalf("missing %q, want %q", claim.Missing, want)
	}

	rec = call(t, h, "POST", "/v1/claims/"+id+"/status", `{"status": "ready"}`)
	if rec.Code != http.StatusConflict {
		t.Fatalf("ready: status %d, want 409, body %s", rec.Code, rec.Body)
	}
	if got := rec.Header().Get("Content-Type"); got != "application/problem+json" {
		t.Fatalf("content type %q, want application/problem+json", got)
	}
	var p struct {
		Status int    `json:"status"`
		Detail string `json:"detail"`
	}
	if err := json.Unmarshal(rec.Body.Bytes(), &p); err != nil || p.Status != http.StatusConflict {
		t.Fatalf("body %s", rec.Body)
	}
	if !strings.Contains(p.Detail, "a vehicle") {
		t.Fatalf("detail %q, want it to name a vehicle", p.Detail)
	}
}

func TestEditsOutsideDraftAreConflicts(t *testing.T) {
	h := newServer()
	id := completeClaim(t, h)
	rec := call(t, h, "POST", "/v1/claims/"+id+"/status", `{"status": "ready"}`)
	if rec.Code != http.StatusOK {
		t.Fatalf("ready: status %d, body %s", rec.Code, rec.Body)
	}
	edits := []struct {
		name, method, path, body string
		bytes                    []byte
	}{
		{"an update", "PUT", "/v1/claims/" + id, `{"occurred_at": "2026-11-20T08:15:00+02:00",
			"location": "N1 Bellville off-ramp", "incident_type": "collision",
			"insurer_name": "Other Insure", "policy_number": "POL-9999"}`, nil},
		{"a vehicle", "POST", "/v1/claims/" + id + "/vehicles",
			`{"registration": "CJ 987-654", "make_model": "VW Polo"}`, nil},
		{"a photograph", "POST", "/v1/claims/" + id + "/photos", "", onePixelPNG},
	}
	for _, edit := range edits {
		t.Run(edit.name, func(t *testing.T) {
			var rec *httptest.ResponseRecorder
			if edit.bytes != nil {
				rec = callBytes(t, h, edit.method, edit.path, edit.bytes)
			} else {
				rec = call(t, h, edit.method, edit.path, edit.body)
			}
			if rec.Code != http.StatusConflict {
				t.Fatalf("status %d, want 409, body %s", rec.Code, rec.Body)
			}
			if got := rec.Header().Get("Content-Type"); got != "application/problem+json" {
				t.Fatalf("content type %q, want application/problem+json", got)
			}
			var p struct {
				Status int `json:"status"`
			}
			if err := json.Unmarshal(rec.Body.Bytes(), &p); err != nil || p.Status != http.StatusConflict {
				t.Fatalf("body %s", rec.Body)
			}
		})
	}
	rec = call(t, h, "POST", "/v1/claims/"+id+"/status", `{"status": "archived"}`)
	if rec.Code != http.StatusUnprocessableEntity {
		t.Fatalf("an unknown status: status %d, want 422, body %s", rec.Code, rec.Body)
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
