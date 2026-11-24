package store

import (
	"context"
	"sync"
	"time"
)

// Memory keeps claims in a map. The handler tests use it, and it is the reference the
// contract suite checks SQLite against. The server never uses it.
type Memory struct {
	mu     sync.Mutex
	claims map[string]Claim
	now    func() time.Time
}

// NewMemory returns an empty store.
func NewMemory() *Memory {
	return &Memory{claims: map[string]Claim{}, now: func() time.Time { return time.Now().UTC() }}
}

// CreateClaim stores a new Draft claim and returns it.
func (m *Memory) CreateClaim(_ context.Context, accident Accident) (Claim, error) {
	m.mu.Lock()
	defer m.mu.Unlock()
	id, reference, err := newClaimIdentity()
	if err != nil {
		return Claim{}, err
	}
	now := m.now()
	claim := Claim{
		ID: id, Reference: reference, Status: StatusDraft, Accident: accident,
		CreatedAt: now, UpdatedAt: now,
	}
	m.claims[id] = claim
	return copyClaim(claim), nil
}

// Claim returns the claim with that id, or ErrNotFound.
func (m *Memory) Claim(_ context.Context, id string) (Claim, error) {
	m.mu.Lock()
	defer m.mu.Unlock()
	claim, ok := m.claims[id]
	if !ok {
		return Claim{}, ErrNotFound
	}
	return copyClaim(claim), nil
}

// UpdateClaim replaces the accident and report details of a claim.
func (m *Memory) UpdateClaim(_ context.Context, id string, accident Accident, report ReportDetails) (Claim, error) {
	m.mu.Lock()
	defer m.mu.Unlock()
	claim, ok := m.claims[id]
	if !ok {
		return Claim{}, ErrNotFound
	}
	if claim.Status != StatusDraft {
		return Claim{}, ErrNotDraft
	}
	claim.Accident, claim.Report, claim.UpdatedAt = accident, report, m.now()
	m.claims[id] = claim
	return copyClaim(claim), nil
}

// AddVehicle appends a vehicle to a claim.
func (m *Memory) AddVehicle(_ context.Context, id string, vehicle Vehicle) (Claim, error) {
	m.mu.Lock()
	defer m.mu.Unlock()
	claim, ok := m.claims[id]
	if !ok {
		return Claim{}, ErrNotFound
	}
	if claim.Status != StatusDraft {
		return Claim{}, ErrNotDraft
	}
	claim.Vehicles = append(claim.Vehicles, vehicle)
	claim.UpdatedAt = m.now()
	m.claims[id] = claim
	return copyClaim(claim), nil
}

// AddPerson appends a person to a claim.
func (m *Memory) AddPerson(_ context.Context, id string, person Person) (Claim, error) {
	m.mu.Lock()
	defer m.mu.Unlock()
	claim, ok := m.claims[id]
	if !ok {
		return Claim{}, ErrNotFound
	}
	if claim.Status != StatusDraft {
		return Claim{}, ErrNotDraft
	}
	claim.People = append(claim.People, person)
	claim.UpdatedAt = m.now()
	m.claims[id] = claim
	return copyClaim(claim), nil
}

// AddDashcamRef appends a dashcam reference to a claim.
func (m *Memory) AddDashcamRef(_ context.Context, id string, ref DashcamRef) (Claim, error) {
	m.mu.Lock()
	defer m.mu.Unlock()
	claim, ok := m.claims[id]
	if !ok {
		return Claim{}, ErrNotFound
	}
	if claim.Status != StatusDraft {
		return Claim{}, ErrNotDraft
	}
	claim.DashcamRefs = append(claim.DashcamRefs, ref)
	claim.UpdatedAt = m.now()
	m.claims[id] = claim
	return copyClaim(claim), nil
}

// AddPhoto appends a photograph to a claim.
func (m *Memory) AddPhoto(_ context.Context, id string, photo Photo) (Claim, error) {
	m.mu.Lock()
	defer m.mu.Unlock()
	claim, ok := m.claims[id]
	if !ok {
		return Claim{}, ErrNotFound
	}
	if claim.Status != StatusDraft {
		return Claim{}, ErrNotDraft
	}
	if len(claim.Photos) >= MaxPhotos {
		return Claim{}, ErrTooManyPhotos
	}
	claim.Photos = append(claim.Photos, photo)
	claim.UpdatedAt = m.now()
	m.claims[id] = claim
	return copyClaim(claim), nil
}

// Photo returns one photograph of a claim, or ErrNotFound.
func (m *Memory) Photo(_ context.Context, id, photoID string) (Photo, error) {
	m.mu.Lock()
	defer m.mu.Unlock()
	claim, ok := m.claims[id]
	if !ok {
		return Photo{}, ErrNotFound
	}
	for _, photo := range claim.Photos {
		if photo.ID == photoID {
			return photo, nil
		}
	}
	return Photo{}, ErrNotFound
}

// MoveClaim moves a claim to another status and returns it.
func (m *Memory) MoveClaim(_ context.Context, id string, to Status) (Claim, error) {
	m.mu.Lock()
	defer m.mu.Unlock()
	claim, ok := m.claims[id]
	if !ok {
		return Claim{}, ErrNotFound
	}
	if !canMove(claim.Status, to) {
		return Claim{}, badTransition(claim.Status, to)
	}
	if to == StatusReady {
		if missing := Missing(claim); len(missing) > 0 {
			return Claim{}, &ErrNotReady{Missing: missing}
		}
	}
	claim.Status, claim.UpdatedAt = to, m.now()
	m.claims[id] = claim
	return copyClaim(claim), nil
}

// Ping always succeeds.
func (m *Memory) Ping(_ context.Context) error { return nil }

// copyClaim copies the slices, so a caller cannot change what the store holds.
func copyClaim(claim Claim) Claim {
	claim.Vehicles = append([]Vehicle{}, claim.Vehicles...)
	claim.People = append([]Person{}, claim.People...)
	claim.DashcamRefs = append([]DashcamRef{}, claim.DashcamRefs...)
	claim.Photos = append([]Photo{}, claim.Photos...)
	return claim
}
