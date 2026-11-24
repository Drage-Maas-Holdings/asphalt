// Package api holds the routes. Handlers stay thin: they decode the request, build domain
// types from the store package, call Store methods and encode the answer.
package api

import (
	"bytes"
	"encoding/json"
	"errors"
	"fmt"
	"io"
	"log/slog"
	"net/http"
	"time"

	"asphalt/backend/internal/evidence"
	"asphalt/backend/internal/store"
)

// MaxBodyBytes is the largest request body the API reads.
const MaxBodyBytes = 1 << 20

// MaxPhotoBytes is the largest photograph the API accepts, 8 MiB.
const MaxPhotoBytes = 8 << 20

type claimJSON struct {
	ID               string        `json:"id"`
	Reference        string        `json:"reference"`
	Status           string        `json:"status"`
	Missing          []string      `json:"missing"`
	OccurredAt       time.Time     `json:"occurred_at"`
	Location         string        `json:"location"`
	IncidentType     string        `json:"incident_type"`
	Description      string        `json:"description"`
	PoliceCaseNumber string        `json:"police_case_number"`
	InsurerName      string        `json:"insurer_name"`
	PolicyNumber     string        `json:"policy_number"`
	Vehicles         []vehicleJSON `json:"vehicles"`
	People           []personJSON  `json:"people"`
	DashcamRefs      []dashcamJSON `json:"dashcam_refs"`
	Photos           []photoJSON   `json:"photos"`
	CreatedAt        time.Time     `json:"created_at"`
	UpdatedAt        time.Time     `json:"updated_at"`
}

type vehicleJSON struct {
	Registration string `json:"registration"`
	MakeModel    string `json:"make_model"`
}

type personJSON struct {
	Role  string `json:"role"`
	Name  string `json:"name"`
	Phone string `json:"phone"`
}

type dashcamJSON struct {
	Description string `json:"description"`
}

type photoJSON struct {
	ID          string    `json:"id"`
	ContentType string    `json:"content_type"`
	AddedAt     time.Time `json:"added_at"`
}

type personRequest struct {
	Role  string `json:"role"`
	Name  string `json:"name"`
	Phone string `json:"phone"`
}

type vehicleRequest struct {
	Registration string `json:"registration"`
	MakeModel    string `json:"make_model"`
}

type dashcamRequest struct {
	Description string `json:"description"`
}

type statusRequest struct {
	Status string `json:"status"`
}

// accidentRequest is the accident part of a claim, as the API takes it.
type accidentRequest struct {
	OccurredAt   string `json:"occurred_at"`
	Location     string `json:"location"`
	IncidentType string `json:"incident_type"`
	Description  string `json:"description"`
}

func (a accidentRequest) accident() (store.Accident, error) {
	occurredAt, err := time.Parse(time.RFC3339, a.OccurredAt)
	if err != nil {
		return store.Accident{}, fmt.Errorf("occurred_at must be an RFC 3339 date and time: %w", err)
	}
	return store.NewAccident(occurredAt, a.Location, store.IncidentType(a.IncidentType), a.Description)
}

type updateClaimRequest struct {
	OccurredAt       string `json:"occurred_at"`
	Location         string `json:"location"`
	IncidentType     string `json:"incident_type"`
	Description      string `json:"description"`
	PoliceCaseNumber string `json:"police_case_number"`
	InsurerName      string `json:"insurer_name"`
	PolicyNumber     string `json:"policy_number"`
}

func (u updateClaimRequest) accident() (store.Accident, error) {
	return accidentRequest{
		OccurredAt: u.OccurredAt, Location: u.Location,
		IncidentType: u.IncidentType, Description: u.Description,
	}.accident()
}

// New returns the API's handler. Everything it offers sits under /v1/, and /healthz sits
// outside it for the Kubernetes probes. Photograph bytes go through files.
func New(s store.Store, files evidence.Files, log *slog.Logger) http.Handler {
	mux := http.NewServeMux()
	mux.HandleFunc("GET /healthz", func(w http.ResponseWriter, r *http.Request) {
		if err := s.Ping(r.Context()); err != nil {
			log.Error("store ping failed", "err", err)
			writeProblem(w, http.StatusServiceUnavailable, "Service Unavailable", "")
			return
		}
		writeJSON(w, http.StatusOK, map[string]string{"status": "ok"})
	})
	mux.HandleFunc("POST /v1/claims", func(w http.ResponseWriter, r *http.Request) {
		var req accidentRequest
		if !decode(w, r, &req) {
			return
		}
		accident, err := req.accident()
		if err != nil {
			writeProblem(w, http.StatusUnprocessableEntity, "Unprocessable Content", err.Error())
			return
		}
		claim, err := s.CreateClaim(r.Context(), accident)
		if err != nil {
			storeFailed(w, log, err)
			return
		}
		writeJSON(w, http.StatusCreated, toJSON(claim))
	})
	mux.HandleFunc("GET /v1/claims/{id}", func(w http.ResponseWriter, r *http.Request) {
		claim, err := s.Claim(r.Context(), r.PathValue("id"))
		if err != nil {
			claimFailed(w, log, err)
			return
		}
		writeJSON(w, http.StatusOK, toJSON(claim))
	})
	mux.HandleFunc("PUT /v1/claims/{id}", func(w http.ResponseWriter, r *http.Request) {
		var req updateClaimRequest
		if !decode(w, r, &req) {
			return
		}
		accident, err := req.accident()
		if err != nil {
			writeProblem(w, http.StatusUnprocessableEntity, "Unprocessable Content", err.Error())
			return
		}
		report := store.ReportDetails{
			PoliceCaseNumber: req.PoliceCaseNumber,
			InsurerName:      req.InsurerName,
			PolicyNumber:     req.PolicyNumber,
		}
		claim, err := s.UpdateClaim(r.Context(), r.PathValue("id"), accident, report)
		if err != nil {
			claimFailed(w, log, err)
			return
		}
		writeJSON(w, http.StatusOK, toJSON(claim))
	})
	mux.HandleFunc("POST /v1/claims/{id}/vehicles", func(w http.ResponseWriter, r *http.Request) {
		var req vehicleRequest
		if !decode(w, r, &req) {
			return
		}
		vehicle, err := store.NewVehicle(req.Registration, req.MakeModel)
		if err != nil {
			writeProblem(w, http.StatusUnprocessableEntity, "Unprocessable Content", err.Error())
			return
		}
		claim, err := s.AddVehicle(r.Context(), r.PathValue("id"), vehicle)
		if err != nil {
			claimFailed(w, log, err)
			return
		}
		writeJSON(w, http.StatusCreated, toJSON(claim))
	})
	mux.HandleFunc("POST /v1/claims/{id}/dashcam", func(w http.ResponseWriter, r *http.Request) {
		var req dashcamRequest
		if !decode(w, r, &req) {
			return
		}
		ref, err := store.NewDashcamRef(req.Description)
		if err != nil {
			writeProblem(w, http.StatusUnprocessableEntity, "Unprocessable Content", err.Error())
			return
		}
		claim, err := s.AddDashcamRef(r.Context(), r.PathValue("id"), ref)
		if err != nil {
			claimFailed(w, log, err)
			return
		}
		writeJSON(w, http.StatusCreated, toJSON(claim))
	})
	mux.HandleFunc("POST /v1/claims/{id}/people", func(w http.ResponseWriter, r *http.Request) {
		var req personRequest
		if !decode(w, r, &req) {
			return
		}
		person, err := store.NewPerson(store.Role(req.Role), req.Name, req.Phone)
		if err != nil {
			writeProblem(w, http.StatusUnprocessableEntity, "Unprocessable Content", err.Error())
			return
		}
		claim, err := s.AddPerson(r.Context(), r.PathValue("id"), person)
		if err != nil {
			claimFailed(w, log, err)
			return
		}
		writeJSON(w, http.StatusCreated, toJSON(claim))
	})
	mux.HandleFunc("POST /v1/claims/{id}/photos", func(w http.ResponseWriter, r *http.Request) {
		claim, err := s.Claim(r.Context(), r.PathValue("id"))
		if err != nil {
			claimFailed(w, log, err)
			return
		}
		// Read the claim first, so a refused upload is not streamed onto the volume.
		if claim.Status != store.StatusDraft {
			writeProblem(w, http.StatusConflict, "Conflict", "a claim only takes photographs while it is a draft")
			return
		}
		if len(claim.Photos) >= store.MaxPhotos {
			writeProblem(w, http.StatusConflict, "Conflict", store.ErrTooManyPhotos.Error())
			return
		}
		body := http.MaxBytesReader(w, r.Body, MaxPhotoBytes)
		// Read the first bytes so the type comes from the content, not the caller's header,
		// then stream the rest into the files without holding it all in memory.
		head := make([]byte, 512)
		n, err := io.ReadFull(body, head)
		if err != nil && !errors.Is(err, io.EOF) && !errors.Is(err, io.ErrUnexpectedEOF) {
			writeProblem(w, http.StatusBadRequest, "Bad Request", "the photograph could not be read")
			return
		}
		contentType := http.DetectContentType(head[:n])
		if contentType != "image/jpeg" && contentType != "image/png" {
			writeProblem(w, http.StatusUnsupportedMediaType, "Unsupported Media Type",
				"a photograph must be a JPEG or a PNG, judged from its first bytes")
			return
		}
		photo, err := store.NewPhoto(contentType)
		if err != nil {
			storeFailed(w, log, err)
			return
		}
		name := claim.ID + "/" + photo.ID
		if err := files.Put(r.Context(), name, io.MultiReader(bytes.NewReader(head[:n]), body)); err != nil {
			var tooLarge *http.MaxBytesError
			if errors.As(err, &tooLarge) {
				writeProblem(w, http.StatusRequestEntityTooLarge, "Content Too Large", "a photograph is at most 8 MB")
				return
			}
			storeFailed(w, log, err)
			return
		}
		claim, err = s.AddPhoto(r.Context(), claim.ID, photo)
		if err != nil {
			if err := files.Delete(r.Context(), name); err != nil {
				log.Error("delete a photograph the store refused", "name", name, "err", err)
			}
			if errors.Is(err, store.ErrTooManyPhotos) {
				writeProblem(w, http.StatusConflict, "Conflict", err.Error())
				return
			}
			claimFailed(w, log, err)
			return
		}
		writeJSON(w, http.StatusCreated, toJSON(claim))
	})
	mux.HandleFunc("POST /v1/claims/{id}/status", func(w http.ResponseWriter, r *http.Request) {
		var req statusRequest
		if !decode(w, r, &req) {
			return
		}
		to, err := parseStatus(req.Status)
		if err != nil {
			writeProblem(w, http.StatusUnprocessableEntity, "Unprocessable Content", err.Error())
			return
		}
		claim, err := s.MoveClaim(r.Context(), r.PathValue("id"), to)
		if err != nil {
			claimFailed(w, log, err)
			return
		}
		writeJSON(w, http.StatusOK, toJSON(claim))
	})
	mux.HandleFunc("GET /v1/claims/{id}/photos/{photo}", func(w http.ResponseWriter, r *http.Request) {
		claimID, photoID := r.PathValue("id"), r.PathValue("photo")
		// The store check keeps a photo of another claim a 404, and names its type.
		photo, err := s.Photo(r.Context(), claimID, photoID)
		if errors.Is(err, store.ErrNotFound) {
			writeProblem(w, http.StatusNotFound, "Not Found", "no photograph with that id")
			return
		}
		if err != nil {
			storeFailed(w, log, err)
			return
		}
		f, err := files.Open(r.Context(), claimID+"/"+photoID)
		if errors.Is(err, evidence.ErrNotFound) {
			writeProblem(w, http.StatusNotFound, "Not Found", "no photograph with that id")
			return
		}
		if err != nil {
			storeFailed(w, log, err)
			return
		}
		defer f.Close()
		w.Header().Set("Content-Type", photo.ContentType)
		w.WriteHeader(http.StatusOK)
		if _, err := io.Copy(w, f); err != nil {
			log.Error("send a photograph", "claim", claimID, "photo", photoID, "err", err)
		}
	})
	return logRequests(log, http.HandlerFunc(func(w http.ResponseWriter, r *http.Request) {
		// ServeMux answers an unknown route or a method mismatch itself, in plain text.
		// The API answers every error as problem details, so check for a match first.
		if _, pattern := mux.Handler(r); pattern == "" {
			writeProblem(w, http.StatusNotFound, "Not Found", "no route for "+r.Method+" "+r.URL.Path)
			return
		}
		mux.ServeHTTP(w, r)
	}))
}

// toJSON turns a claim into the shape DESIGN.md describes. The lists are always arrays.
func toJSON(claim store.Claim) claimJSON {
	missing := store.Missing(claim)
	if missing == nil {
		missing = []string{}
	}
	out := claimJSON{
		ID:               claim.ID,
		Reference:        claim.Reference,
		Status:           string(claim.Status),
		Missing:          missing,
		OccurredAt:       claim.Accident.OccurredAt,
		Location:         claim.Accident.Location,
		IncidentType:     string(claim.Accident.IncidentType),
		Description:      claim.Accident.Description,
		PoliceCaseNumber: claim.Report.PoliceCaseNumber,
		InsurerName:      claim.Report.InsurerName,
		PolicyNumber:     claim.Report.PolicyNumber,
		Vehicles:         make([]vehicleJSON, 0, len(claim.Vehicles)),
		People:           make([]personJSON, 0, len(claim.People)),
		DashcamRefs:      make([]dashcamJSON, 0, len(claim.DashcamRefs)),
		Photos:           make([]photoJSON, 0, len(claim.Photos)),
		CreatedAt:        claim.CreatedAt,
		UpdatedAt:        claim.UpdatedAt,
	}
	for _, v := range claim.Vehicles {
		out.Vehicles = append(out.Vehicles, vehicleJSON{Registration: v.Registration, MakeModel: v.MakeModel})
	}
	for _, p := range claim.People {
		out.People = append(out.People, personJSON{Role: string(p.Role), Name: p.Name, Phone: p.Phone})
	}
	for _, d := range claim.DashcamRefs {
		out.DashcamRefs = append(out.DashcamRefs, dashcamJSON{Description: d.Description})
	}
	for _, p := range claim.Photos {
		out.Photos = append(out.Photos, photoJSON{ID: p.ID, ContentType: p.ContentType, AddedAt: p.AddedAt})
	}
	return out
}

// parseStatus checks the status against the four a claim has.
func parseStatus(raw string) (store.Status, error) {
	for _, known := range []store.Status{
		store.StatusDraft, store.StatusReady, store.StatusSubmitted, store.StatusClosed,
	} {
		if store.Status(raw) == known {
			return known, nil
		}
	}
	return "", errors.New("the status must be draft, ready, submitted or closed")
}

// claimFailed maps an unknown claim to 404, a refused edit or status change to 409 with the
// reason, and logs every other store failure.
func claimFailed(w http.ResponseWriter, log *slog.Logger, err error) {
	var notReady *store.ErrNotReady
	switch {
	case errors.Is(err, store.ErrNotFound):
		writeProblem(w, http.StatusNotFound, "Not Found", "no claim with that id")
	case errors.Is(err, store.ErrNotDraft):
		writeProblem(w, http.StatusConflict, "Conflict", err.Error())
	case errors.Is(err, store.ErrBadTransition):
		writeProblem(w, http.StatusConflict, "Conflict", err.Error())
	case errors.As(err, &notReady):
		writeProblem(w, http.StatusConflict, "Conflict", err.Error())
	default:
		storeFailed(w, log, err)
	}
}

// decode reads one JSON object with no unknown fields. It writes the problem and returns
// false when the body is not that.
func decode(w http.ResponseWriter, r *http.Request, into any) bool {
	dec := json.NewDecoder(http.MaxBytesReader(w, r.Body, MaxBodyBytes))
	dec.DisallowUnknownFields()
	if err := dec.Decode(into); err != nil {
		var tooLarge *http.MaxBytesError
		if errors.As(err, &tooLarge) {
			writeProblem(w, http.StatusRequestEntityTooLarge, "Content Too Large", "")
			return false
		}
		writeProblem(w, http.StatusBadRequest, "Bad Request", "the body must be one JSON object: "+err.Error())
		return false
	}
	if dec.More() {
		writeProblem(w, http.StatusBadRequest, "Bad Request", "the body must be one JSON object")
		return false
	}
	return true
}

// storeFailed logs the cause and tells the caller nothing about it.
func storeFailed(w http.ResponseWriter, log *slog.Logger, err error) {
	log.Error("store call failed", "err", err)
	writeProblem(w, http.StatusInternalServerError, "Internal Server Error", "")
}

type statusRecorder struct {
	http.ResponseWriter
	status int
}

func (s *statusRecorder) WriteHeader(code int) {
	s.status = code
	s.ResponseWriter.WriteHeader(code)
}

func logRequests(log *slog.Logger, next http.Handler) http.Handler {
	return http.HandlerFunc(func(w http.ResponseWriter, r *http.Request) {
		start := time.Now()
		rec := &statusRecorder{ResponseWriter: w, status: http.StatusOK}
		next.ServeHTTP(rec, r)
		if r.URL.Path == "/healthz" && rec.status == http.StatusOK {
			return // the probes call it every few seconds
		}
		log.Info("request", "method", r.Method, "path", r.URL.Path, "status", rec.status, "duration", time.Since(start))
	})
}
