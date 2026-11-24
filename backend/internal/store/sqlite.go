package store

import (
	"context"
	"database/sql"
	"embed"
	"errors"
	"fmt"
	"io/fs"
	"net/url"
	"strings"
	"time"

	_ "modernc.org/sqlite" // the "sqlite" driver, pure Go, so the image stays static
)

//go:embed migrations/*.sql
var migrations embed.FS

// The settings every connection gets. "SQLite in WAL mode" in the mobile-stack skill's
// reference gives the reason for each, and make check-stack fails when one is missing.
var pragmas = []string{
	"busy_timeout(5000)",
	"journal_mode(WAL)",
	"synchronous(NORMAL)",
	"foreign_keys(1)",
	"temp_store(MEMORY)",
}

// SQLite keeps the data in one SQLite file in WAL mode. Writes go through a pool of one
// connection, so they queue in Go instead of failing with "database is locked", and every
// write transaction takes the lock when it begins. Reads use their own pool and run while
// a write is in progress.
type SQLite struct {
	write *sql.DB
	read  *sql.DB
	now   func() time.Time
}

// NewSQLite opens the database at path, creating it if needed, and runs the migrations it
// has not run yet. Close it when the server stops.
func NewSQLite(ctx context.Context, path string) (*SQLite, error) {
	write, err := open(path, "_txlock=immediate")
	if err != nil {
		return nil, err
	}
	write.SetMaxOpenConns(1)
	if err := migrate(ctx, write); err != nil {
		write.Close()
		return nil, err
	}
	read, err := open(path, "_pragma=query_only(1)")
	if err != nil {
		write.Close()
		return nil, err
	}
	read.SetMaxOpenConns(4)
	return &SQLite{write: write, read: read, now: func() time.Time { return time.Now().UTC() }}, nil
}

func open(path, extra string) (*sql.DB, error) {
	query := url.Values{"_pragma": pragmas}.Encode() + "&" + extra
	db, err := sql.Open("sqlite", "file:"+path+"?"+query)
	if err != nil {
		return nil, fmt.Errorf("open %s: %w", path, err)
	}
	return db, nil
}

// migrate runs migrations/NNNN_*.sql in order. PRAGMA user_version holds the number of the
// last one that ran.
func migrate(ctx context.Context, db *sql.DB) error {
	names, err := fs.Glob(migrations, "migrations/*.sql")
	if err != nil {
		return err
	}
	var done int
	if err := db.QueryRowContext(ctx, "PRAGMA user_version").Scan(&done); err != nil {
		return fmt.Errorf("read the schema version: %w", err)
	}
	if done > len(names) {
		return fmt.Errorf("the database is at schema version %d and this build knows %d", done, len(names))
	}
	for i, name := range names {
		version := i + 1
		if want := fmt.Sprintf("migrations/%04d_", version); !strings.HasPrefix(name, want) {
			return fmt.Errorf("%s is out of sequence, want %s*.sql", name, want)
		}
		if version <= done {
			continue
		}
		body, err := migrations.ReadFile(name)
		if err != nil {
			return err
		}
		if err := inTx(ctx, db, func(tx *sql.Tx) error {
			if _, err := tx.ExecContext(ctx, string(body)); err != nil {
				return err
			}
			_, err := tx.ExecContext(ctx, fmt.Sprintf("PRAGMA user_version = %d", version))
			return err
		}); err != nil {
			return fmt.Errorf("migration %s: %w", name, err)
		}
	}
	return nil
}

func inTx(ctx context.Context, db *sql.DB, work func(*sql.Tx) error) error {
	tx, err := db.BeginTx(ctx, nil)
	if err != nil {
		return err
	}
	if err := work(tx); err != nil {
		return errors.Join(err, tx.Rollback())
	}
	return tx.Commit()
}

// CreateClaim stores a new Draft claim and returns it.
func (s *SQLite) CreateClaim(ctx context.Context, accident Accident) (Claim, error) {
	id, reference, err := newClaimIdentity()
	if err != nil {
		return Claim{}, err
	}
	now := s.now()
	err = inTx(ctx, s.write, func(tx *sql.Tx) error {
		_, err := tx.ExecContext(ctx,
			`INSERT INTO claims (id, reference, status, occurred_at, location, incident_type, description,
			                     police_case_number, insurer_name, policy_number, created_at, updated_at)
			 VALUES (?, ?, ?, ?, ?, ?, ?, '', '', '', ?, ?)`,
			id, reference, string(StatusDraft), formatTime(accident.OccurredAt), accident.Location,
			string(accident.IncidentType), accident.Description, formatTime(now), formatTime(now),
		)
		return err
	})
	if err != nil {
		return Claim{}, err
	}
	return s.Claim(ctx, id)
}

// Claim returns the claim with that id.
func (s *SQLite) Claim(ctx context.Context, id string) (Claim, error) {
	return s.claim(ctx, s.read, id)
}

// queryer is both a pool and a write transaction, so a claim reads the same way inside a
// transaction as it does outside one.
type queryer interface {
	QueryContext(ctx context.Context, query string, args ...any) (*sql.Rows, error)
	QueryRowContext(ctx context.Context, query string, args ...any) *sql.Row
}

// claim reads one claim through q.
func (s *SQLite) claim(ctx context.Context, q queryer, id string) (Claim, error) {
	var claim Claim
	var status, incident, occurred, created, updated string
	err := q.QueryRowContext(ctx,
		`SELECT id, reference, status, occurred_at, location, incident_type, description,
		        police_case_number, insurer_name, policy_number, created_at, updated_at
		 FROM claims WHERE id = ?`, id,
	).Scan(
		&claim.ID, &claim.Reference, &status, &occurred, &claim.Accident.Location, &incident,
		&claim.Accident.Description, &claim.Report.PoliceCaseNumber, &claim.Report.InsurerName,
		&claim.Report.PolicyNumber, &created, &updated,
	)
	if errors.Is(err, sql.ErrNoRows) {
		return Claim{}, ErrNotFound
	}
	if err != nil {
		return Claim{}, fmt.Errorf("read claim %s: %w", id, err)
	}
	claim.Status, claim.Accident.IncidentType = Status(status), IncidentType(incident)
	for _, field := range []struct {
		name string
		text string
		into *time.Time
	}{
		{"occurred_at", occurred, &claim.Accident.OccurredAt},
		{"created_at", created, &claim.CreatedAt},
		{"updated_at", updated, &claim.UpdatedAt},
	} {
		if *field.into, err = time.Parse(time.RFC3339Nano, field.text); err != nil {
			return Claim{}, fmt.Errorf("claim %s: %s: %w", id, field.name, err)
		}
	}
	if claim.Vehicles, err = vehicles(ctx, q, id); err != nil {
		return Claim{}, err
	}
	if claim.People, err = people(ctx, q, id); err != nil {
		return Claim{}, err
	}
	if claim.DashcamRefs, err = dashcamRefs(ctx, q, id); err != nil {
		return Claim{}, err
	}
	if claim.Photos, err = photos(ctx, q, id); err != nil {
		return Claim{}, err
	}
	return claim, nil
}

func vehicles(ctx context.Context, q queryer, claimID string) ([]Vehicle, error) {
	rows, err := q.QueryContext(ctx,
		`SELECT registration, make_model FROM vehicles WHERE claim_id = ? ORDER BY position`, claimID)
	if err != nil {
		return nil, err
	}
	defer rows.Close()
	out := []Vehicle{}
	for rows.Next() {
		var v Vehicle
		if err := rows.Scan(&v.Registration, &v.MakeModel); err != nil {
			return nil, err
		}
		out = append(out, v)
	}
	return out, rows.Err()
}

func people(ctx context.Context, q queryer, claimID string) ([]Person, error) {
	rows, err := q.QueryContext(ctx,
		`SELECT role, name, phone FROM people WHERE claim_id = ? ORDER BY position`, claimID)
	if err != nil {
		return nil, err
	}
	defer rows.Close()
	out := []Person{}
	for rows.Next() {
		var p Person
		var role string
		if err := rows.Scan(&role, &p.Name, &p.Phone); err != nil {
			return nil, err
		}
		p.Role = Role(role)
		out = append(out, p)
	}
	return out, rows.Err()
}

func dashcamRefs(ctx context.Context, q queryer, claimID string) ([]DashcamRef, error) {
	rows, err := q.QueryContext(ctx,
		`SELECT description FROM dashcam_refs WHERE claim_id = ? ORDER BY position`, claimID)
	if err != nil {
		return nil, err
	}
	defer rows.Close()
	out := []DashcamRef{}
	for rows.Next() {
		var ref DashcamRef
		if err := rows.Scan(&ref.Description); err != nil {
			return nil, err
		}
		out = append(out, ref)
	}
	return out, rows.Err()
}

func photos(ctx context.Context, q queryer, claimID string) ([]Photo, error) {
	rows, err := q.QueryContext(ctx,
		`SELECT id, content_type, added_at FROM photos WHERE claim_id = ? ORDER BY position`, claimID)
	if err != nil {
		return nil, err
	}
	defer rows.Close()
	out := []Photo{}
	for rows.Next() {
		var photo Photo
		var added string
		if err := rows.Scan(&photo.ID, &photo.ContentType, &added); err != nil {
			return nil, err
		}
		if photo.AddedAt, err = time.Parse(time.RFC3339Nano, added); err != nil {
			return nil, err
		}
		out = append(out, photo)
	}
	return out, rows.Err()
}

// UpdateClaim replaces the accident and report details of a claim.
func (s *SQLite) UpdateClaim(ctx context.Context, id string, accident Accident, report ReportDetails) (Claim, error) {
	err := inTx(ctx, s.write, func(tx *sql.Tx) error {
		if err := draftInTx(ctx, tx, id); err != nil {
			return err
		}
		result, err := tx.ExecContext(ctx,
			`UPDATE claims SET occurred_at = ?, location = ?, incident_type = ?, description = ?,
			                  police_case_number = ?, insurer_name = ?, policy_number = ?, updated_at = ?
			 WHERE id = ?`,
			formatTime(accident.OccurredAt), accident.Location, string(accident.IncidentType),
			accident.Description, report.PoliceCaseNumber, report.InsurerName, report.PolicyNumber,
			formatTime(s.now()), id,
		)
		if err != nil {
			return err
		}
		if changed, err := result.RowsAffected(); err != nil {
			return err
		} else if changed == 0 {
			return ErrNotFound
		}
		return nil
	})
	if err != nil {
		return Claim{}, err
	}
	return s.Claim(ctx, id)
}

// AddVehicle appends a vehicle to a claim.
func (s *SQLite) AddVehicle(ctx context.Context, id string, vehicle Vehicle) (Claim, error) {
	err := s.addChild(ctx, "vehicles", id,
		"INSERT INTO vehicles (claim_id, position, registration, make_model) VALUES (?, ?, ?, ?)",
		vehicle.Registration, vehicle.MakeModel)
	if err != nil {
		return Claim{}, err
	}
	return s.Claim(ctx, id)
}

// AddPerson appends a person to a claim.
func (s *SQLite) AddPerson(ctx context.Context, id string, person Person) (Claim, error) {
	err := s.addChild(ctx, "people", id,
		"INSERT INTO people (claim_id, position, role, name, phone) VALUES (?, ?, ?, ?, ?)",
		string(person.Role), person.Name, person.Phone)
	if err != nil {
		return Claim{}, err
	}
	return s.Claim(ctx, id)
}

// AddDashcamRef appends a dashcam reference to a claim.
func (s *SQLite) AddDashcamRef(ctx context.Context, id string, ref DashcamRef) (Claim, error) {
	err := s.addChild(ctx, "dashcam_refs", id,
		"INSERT INTO dashcam_refs (claim_id, position, description) VALUES (?, ?, ?)",
		ref.Description)
	if err != nil {
		return Claim{}, err
	}
	return s.Claim(ctx, id)
}

// AddPhoto appends a photograph to a claim. The count and the insert are one write
// transaction, so two uploads cannot slip past the limit together.
func (s *SQLite) AddPhoto(ctx context.Context, id string, photo Photo) (Claim, error) {
	err := inTx(ctx, s.write, func(tx *sql.Tx) error {
		if err := draftInTx(ctx, tx, id); err != nil {
			return err
		}
		var count int
		if err := tx.QueryRowContext(ctx,
			`SELECT COUNT(*) FROM photos WHERE claim_id = ?`, id,
		).Scan(&count); err != nil {
			return err
		}
		if count >= MaxPhotos {
			return ErrTooManyPhotos
		}
		var position int
		if err := tx.QueryRowContext(ctx,
			`SELECT COALESCE(MAX(position), 0) + 1 FROM photos WHERE claim_id = ?`, id,
		).Scan(&position); err != nil {
			return err
		}
		_, err := tx.ExecContext(ctx,
			`INSERT INTO photos (id, claim_id, position, content_type, added_at) VALUES (?, ?, ?, ?, ?)`,
			photo.ID, id, position, photo.ContentType, formatTime(photo.AddedAt))
		return err
	})
	if err != nil {
		return Claim{}, err
	}
	return s.Claim(ctx, id)
}

// Photo returns one photograph of a claim, or ErrNotFound.
func (s *SQLite) Photo(ctx context.Context, id, photoID string) (Photo, error) {
	var photo Photo
	var added string
	err := s.read.QueryRowContext(ctx,
		`SELECT id, content_type, added_at FROM photos WHERE claim_id = ? AND id = ?`, id, photoID,
	).Scan(&photo.ID, &photo.ContentType, &added)
	if errors.Is(err, sql.ErrNoRows) {
		return Photo{}, ErrNotFound
	}
	if err != nil {
		return Photo{}, err
	}
	if photo.AddedAt, err = time.Parse(time.RFC3339Nano, added); err != nil {
		return Photo{}, err
	}
	return photo, nil
}

// MoveClaim moves a claim to another status. The read, the readiness check and the write
// are one write transaction, so two callers cannot pass the check together.
func (s *SQLite) MoveClaim(ctx context.Context, id string, to Status) (Claim, error) {
	err := inTx(ctx, s.write, func(tx *sql.Tx) error {
		claim, err := s.claim(ctx, tx, id)
		if err != nil {
			return err
		}
		if !canMove(claim.Status, to) {
			return badTransition(claim.Status, to)
		}
		if to == StatusReady {
			if missing := Missing(claim); len(missing) > 0 {
				return &ErrNotReady{Missing: missing}
			}
		}
		_, err = tx.ExecContext(ctx,
			`UPDATE claims SET status = ?, updated_at = ? WHERE id = ?`,
			string(to), formatTime(s.now()), id)
		return err
	})
	if err != nil {
		return Claim{}, err
	}
	return s.Claim(ctx, id)
}

// draftInTx reports whether the claim is a draft, or ErrNotFound for an unknown claim and
// ErrNotDraft for one that has left draft.
func draftInTx(ctx context.Context, tx *sql.Tx, id string) error {
	var status string
	err := tx.QueryRowContext(ctx, `SELECT status FROM claims WHERE id = ?`, id).Scan(&status)
	if errors.Is(err, sql.ErrNoRows) {
		return ErrNotFound
	}
	if err != nil {
		return err
	}
	if Status(status) != StatusDraft {
		return ErrNotDraft
	}
	return nil
}

// addChild appends one row to a claim's child table at the next position, in one write
// transaction.
func (s *SQLite) addChild(ctx context.Context, table, claimID, insert string, values ...any) error {
	return inTx(ctx, s.write, func(tx *sql.Tx) error {
		if err := draftInTx(ctx, tx, claimID); err != nil {
			return err
		}
		var position int
		if err := tx.QueryRowContext(ctx,
			fmt.Sprintf(`SELECT COALESCE(MAX(position), 0) + 1 FROM %s WHERE claim_id = ?`, table),
			claimID,
		).Scan(&position); err != nil {
			return err
		}
		args := append([]any{claimID, position}, values...)
		_, err := tx.ExecContext(ctx, insert, args...)
		return err
	})
}

// formatTime writes a time as RFC 3339 text in UTC.
func formatTime(t time.Time) string { return t.UTC().Format(time.RFC3339Nano) }

// Ping reports whether both pools can reach the file.
func (s *SQLite) Ping(ctx context.Context) error {
	return errors.Join(s.write.PingContext(ctx), s.read.PingContext(ctx))
}

// Close closes both pools.
func (s *SQLite) Close() error {
	return errors.Join(s.read.Close(), s.write.Close())
}
