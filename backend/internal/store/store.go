// Package store holds the domain types and the Store interface that the API calls.
//
// The API never names a database. Each backend is an adapter in this package that
// satisfies Store and passes the contract suite in storetest. cmd/server/main.go is the
// only file that picks an adapter.
package store

import (
	"context"
	"crypto/rand"
	"encoding/hex"
	"errors"
	"strings"
	"time"
)

// ErrNotFound is returned when a claim id is unknown.
var ErrNotFound = errors.New("claim not found")

// IncidentType is one of the fixed kinds of accident.
type IncidentType string

// The incident types, as DESIGN.md lists them.
const (
	IncidentCollision     IncidentType = "collision"
	IncidentSingleVehicle IncidentType = "single_vehicle"
	IncidentHitAndRun     IncidentType = "hit_and_run"
	IncidentParkedDamage  IncidentType = "parked_damage"
	IncidentOther         IncidentType = "other"
)

// ErrInvalidIncidentType is returned for an incident type outside the fixed list.
var ErrInvalidIncidentType = errors.New("the incident type must be collision, single_vehicle, hit_and_run, parked_damage or other")

// ParseIncidentType checks the incident type against the fixed list.
func ParseIncidentType(raw string) (IncidentType, error) {
	for _, known := range []IncidentType{
		IncidentCollision, IncidentSingleVehicle, IncidentHitAndRun, IncidentParkedDamage, IncidentOther,
	} {
		if IncidentType(raw) == known {
			return known, nil
		}
	}
	return "", ErrInvalidIncidentType
}

// Status is where a claim stands. Only the changes in DESIGN.md are allowed, and the
// store enforces them.
type Status string

// The claim statuses.
const (
	StatusDraft     Status = "draft"
	StatusReady     Status = "ready"
	StatusSubmitted Status = "submitted"
	StatusClosed    Status = "closed"
)

// Role is a person's part in the accident.
type Role string

// The person roles, as DESIGN.md lists them.
const (
	RoleDriver     Role = "driver"
	RolePassenger  Role = "passenger"
	RoleOtherParty Role = "other_party"
	RoleWitness    Role = "witness"
)

// ErrInvalidRole is returned for a role outside the fixed list.
var ErrInvalidRole = errors.New("the role must be driver, passenger, other_party or witness")

// ParseRole checks the role against the fixed list.
func ParseRole(raw string) (Role, error) {
	for _, known := range []Role{RoleDriver, RolePassenger, RoleOtherParty, RoleWitness} {
		if Role(raw) == known {
			return known, nil
		}
	}
	return "", ErrInvalidRole
}

// ErrInvalidAccident is returned when the accident details are not usable.
var ErrInvalidAccident = errors.New("the date and time must be real and not in the future, and the location is required")

// Accident is when and where the accident happened.
type Accident struct {
	OccurredAt   time.Time
	Location     string
	IncidentType IncidentType
	Description  string
}

// NewAccident trims the text and checks the date, the location and the incident type.
func NewAccident(occurredAt time.Time, location string, incidentType IncidentType, description string) (Accident, error) {
	location = strings.TrimSpace(location)
	if location == "" {
		return Accident{}, ErrInvalidAccident
	}
	if occurredAt.IsZero() || occurredAt.After(time.Now()) {
		return Accident{}, ErrInvalidAccident
	}
	if _, err := ParseIncidentType(string(incidentType)); err != nil {
		return Accident{}, err
	}
	return Accident{
		OccurredAt:   occurredAt.UTC(),
		Location:     location,
		IncidentType: incidentType,
		Description:  strings.TrimSpace(description),
	}, nil
}

// ReportDetails is what the police and the insurer know the claim by. All of it is
// optional, so there is nothing to check.
type ReportDetails struct {
	PoliceCaseNumber string
	InsurerName      string
	PolicyNumber     string
}

// ErrInvalidVehicle is returned when a vehicle has no registration or no make and model.
var ErrInvalidVehicle = errors.New("the registration and the make and model are required")

// Vehicle is a car in the accident.
type Vehicle struct {
	Registration string
	MakeModel    string
}

// NewVehicle trims the text and checks that both fields are filled in.
func NewVehicle(registration, makeModel string) (Vehicle, error) {
	registration, makeModel = strings.TrimSpace(registration), strings.TrimSpace(makeModel)
	if registration == "" || makeModel == "" {
		return Vehicle{}, ErrInvalidVehicle
	}
	return Vehicle{Registration: registration, MakeModel: makeModel}, nil
}

// ErrInvalidPerson is returned when a person has no name.
var ErrInvalidPerson = errors.New("the name is required")

// Person is someone involved in the accident: the driver, a passenger, another party or
// a witness.
type Person struct {
	Role  Role
	Name  string
	Phone string
}

// NewPerson trims the text and checks the role and the name.
func NewPerson(role Role, name, phone string) (Person, error) {
	name = strings.TrimSpace(name)
	if name == "" {
		return Person{}, ErrInvalidPerson
	}
	if _, err := ParseRole(string(role)); err != nil {
		return Person{}, err
	}
	return Person{Role: role, Name: name, Phone: strings.TrimSpace(phone)}, nil
}

// ErrInvalidDashcamRef is returned when a dashcam reference has no description.
var ErrInvalidDashcamRef = errors.New("the description is required")

// DashcamRef says where a dashcam's footage is kept.
type DashcamRef struct {
	Description string
}

// NewDashcamRef trims the description and checks that it is not empty.
func NewDashcamRef(description string) (DashcamRef, error) {
	description = strings.TrimSpace(description)
	if description == "" {
		return DashcamRef{}, ErrInvalidDashcamRef
	}
	return DashcamRef{Description: description}, nil
}

// MaxPhotos is the most photographs one claim may hold.
const MaxPhotos = 20

// ErrTooManyPhotos is returned when a claim already holds MaxPhotos photographs.
var ErrTooManyPhotos = errors.New("a claim holds at most 20 photographs")

// Photo is one photograph on a claim. Its bytes live in the evidence files, under the
// claim's id and the photo's id.
type Photo struct {
	ID          string
	ContentType string
	AddedAt     time.Time
}

// NewPhoto makes a photo with a random 128-bit id, as a claim's id is.
func NewPhoto(contentType string) (Photo, error) {
	var raw [16]byte
	if _, err := rand.Read(raw[:]); err != nil {
		return Photo{}, err
	}
	return Photo{ID: hex.EncodeToString(raw[:]), ContentType: contentType, AddedAt: time.Now().UTC()}, nil
}

// Claim is one accident claim with everything recorded on it.
type Claim struct {
	ID          string
	Reference   string
	Status      Status
	Accident    Accident
	Report      ReportDetails
	Vehicles    []Vehicle
	People      []Person
	DashcamRefs []DashcamRef
	Photos      []Photo
	CreatedAt   time.Time
	UpdatedAt   time.Time
}

// newClaimIdentity makes a random 128-bit id as 32 hex characters and a reference of AS-
// and 6 characters from 0-9 and A-Z. The id is the only access control, so it comes from
// crypto/rand.
func newClaimIdentity() (id, reference string, err error) {
	var raw [16]byte
	if _, err := rand.Read(raw[:]); err != nil {
		return "", "", err
	}
	var short [6]byte
	if _, err := rand.Read(short[:]); err != nil {
		return "", "", err
	}
	const alphabet = "0123456789ABCDEFGHIJKLMNOPQRSTUVWXYZ"
	label := make([]byte, len(short))
	for i, b := range short {
		label[i] = alphabet[int(b)%len(alphabet)]
	}
	return hex.EncodeToString(raw[:]), "AS-" + string(label), nil
}

// Store is every read and write the API needs. Its methods are operations, not queries.
type Store interface {
	// CreateClaim stores a new Draft claim and returns it.
	CreateClaim(ctx context.Context, accident Accident) (Claim, error)
	// Claim returns the claim with that id, or ErrNotFound.
	Claim(ctx context.Context, id string) (Claim, error)
	// UpdateClaim replaces the accident and report details of a claim and returns it.
	UpdateClaim(ctx context.Context, id string, accident Accident, report ReportDetails) (Claim, error)
	// AddVehicle appends a vehicle to a claim and returns the whole claim.
	AddVehicle(ctx context.Context, id string, vehicle Vehicle) (Claim, error)
	// AddPerson appends a person to a claim and returns the whole claim.
	AddPerson(ctx context.Context, id string, person Person) (Claim, error)
	// AddDashcamRef appends a dashcam reference to a claim and returns the whole claim.
	AddDashcamRef(ctx context.Context, id string, ref DashcamRef) (Claim, error)
	// AddPhoto appends a photograph to a claim and returns the whole claim, or
	// ErrTooManyPhotos when it already holds MaxPhotos.
	AddPhoto(ctx context.Context, id string, photo Photo) (Claim, error)
	// Photo returns one photograph of a claim, or ErrNotFound.
	Photo(ctx context.Context, id, photoID string) (Photo, error)
	// MoveClaim moves a claim to another status and returns the whole claim, or
	// ErrBadTransition for a change DESIGN.md does not list, or ErrNotReady when the move
	// is to Ready and details are missing.
	MoveClaim(ctx context.Context, id string, to Status) (Claim, error)
	// Ping reports whether the store can serve requests. /healthz calls it.
	Ping(ctx context.Context) error
}
