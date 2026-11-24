package store

import (
	"errors"
	"fmt"
	"strings"
)

// ErrNotDraft is returned for every edit to a claim that is not a draft. DESIGN.md allows
// details to change only while a claim is a draft.
var ErrNotDraft = errors.New("a claim can only be changed while it is a draft")

// ErrBadTransition is returned for a status change DESIGN.md does not list.
var ErrBadTransition = errors.New("the status change is not allowed")

// transitions is every status change DESIGN.md allows, and nothing else may happen.
var transitions = map[Status][]Status{
	StatusDraft:     {StatusReady},
	StatusReady:     {StatusDraft, StatusSubmitted},
	StatusSubmitted: {StatusClosed},
}

// canMove reports whether DESIGN.md allows a claim to change from status to next.
func canMove(from, next Status) bool {
	for _, allowed := range transitions[from] {
		if allowed == next {
			return true
		}
	}
	return false
}

// badTransition names the change the store refused.
func badTransition(from, next Status) error {
	return fmt.Errorf("%w: %s to %s", ErrBadTransition, from, next)
}

// ErrNotReady is returned when a claim is moved to Ready while details are missing. Missing
// names them, in Missing's order.
type ErrNotReady struct {
	Missing []string
}

// Error names what is missing.
func (e *ErrNotReady) Error() string {
	return "the claim is not ready: missing " + strings.Join(e.Missing, ", ")
}

// The labels Missing uses, in the order it reports them.
const (
	missingVehicle     = "a vehicle"
	missingDriver      = "a driver"
	missingPhoto       = "an accident photograph"
	missingInsurerName = "the insurer's name"
	missingPolicy      = "the policy number"
)

// Missing is the one rule for what a claim still needs before it may be Ready: a vehicle, a
// driver, an accident photograph, the insurer's name and the policy number, in that order.
// It returns nothing when the claim has every one of them.
func Missing(claim Claim) []string {
	var missing []string
	if len(claim.Vehicles) == 0 {
		missing = append(missing, missingVehicle)
	}
	driver := false
	for _, person := range claim.People {
		if person.Role == RoleDriver {
			driver = true
			break
		}
	}
	if !driver {
		missing = append(missing, missingDriver)
	}
	if len(claim.Photos) == 0 {
		missing = append(missing, missingPhoto)
	}
	if claim.Report.InsurerName == "" {
		missing = append(missing, missingInsurerName)
	}
	if claim.Report.PolicyNumber == "" {
		missing = append(missing, missingPolicy)
	}
	return missing
}
