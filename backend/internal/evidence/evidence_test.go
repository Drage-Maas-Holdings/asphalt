package evidence_test

import (
	"bytes"
	"context"
	"errors"
	"io"
	"testing"

	"asphalt/backend/internal/evidence"
)

// TestFilesKeepTheContract runs the same round trip against both adapters. Uploads are
// wired to Disk in the server, and the handler tests use Memory.
func TestFilesKeepTheContract(t *testing.T) {
	ctx := context.Background()
	const name = "0123456789abcdef0123456789abcdef/0123456789abcdef0123456789abcdef"
	want := []byte("abc")
	files := []struct {
		name    string
		adapter evidence.Files
	}{
		{"memory", evidence.NewMemory()},
		{"disk", evidence.NewDisk(t.TempDir())},
	}
	for _, f := range files {
		t.Run(f.name, func(t *testing.T) {
			if err := f.adapter.Put(ctx, name, bytes.NewReader(want)); err != nil {
				t.Fatalf("put: %v", err)
			}
			opened, err := f.adapter.Open(ctx, name)
			if err != nil {
				t.Fatalf("open: %v", err)
			}
			got, err := io.ReadAll(opened)
			opened.Close()
			if err != nil {
				t.Fatalf("read: %v", err)
			}
			if !bytes.Equal(got, want) {
				t.Fatalf("read %q, want %q", got, want)
			}
			if err := f.adapter.Delete(ctx, name); err != nil {
				t.Fatalf("delete: %v", err)
			}
			if _, err := f.adapter.Open(ctx, name); !errors.Is(err, evidence.ErrNotFound) {
				t.Fatalf("open after delete gave %v, want ErrNotFound", err)
			}
		})
	}
}
