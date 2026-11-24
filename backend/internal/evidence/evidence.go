// Package evidence keeps the bytes of a claim's photographs, apart from the store that
// records them. The API streams uploads in through Files and reads them back out, so a
// photograph never travels through memory in one piece.
package evidence

import (
	"context"
	"errors"
	"io"
)

// ErrNotFound is returned when no file is kept under a name.
var ErrNotFound = errors.New("file not found")

// Files is where photograph bytes are kept. Names are "<claimID>/<photoID>".
type Files interface {
	// Put writes the reader's bytes under name, replacing any file already there.
	Put(ctx context.Context, name string, r io.Reader) error
	// Open returns the file under name, or ErrNotFound.
	Open(ctx context.Context, name string) (io.ReadCloser, error)
	// Delete removes the file under name, or returns ErrNotFound.
	Delete(ctx context.Context, name string) error
}
