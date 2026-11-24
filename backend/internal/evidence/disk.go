package evidence

import (
	"context"
	"errors"
	"io"
	"os"
	"path/filepath"
)

// Disk writes files under one folder on the data volume, such as /data/evidence.
type Disk struct {
	dir string
}

// NewDisk returns a Files that keeps its files under dir. It makes the folder when Put
// first needs it.
func NewDisk(dir string) *Disk {
	return &Disk{dir: dir}
}

// Put writes to a temporary file in the target's folder and renames it into place, so an
// upload cut off halfway never appears as a photograph.
func (d *Disk) Put(_ context.Context, name string, r io.Reader) error {
	target := filepath.Join(d.dir, filepath.FromSlash(name))
	folder := filepath.Dir(target)
	if err := os.MkdirAll(folder, 0o750); err != nil {
		return err
	}
	temp, err := os.CreateTemp(folder, ".upload-*")
	if err != nil {
		return err
	}
	defer os.Remove(temp.Name()) // does nothing once the rename has happened
	if _, err := io.Copy(temp, r); err != nil {
		temp.Close()
		return err
	}
	if err := temp.Close(); err != nil {
		return err
	}
	return os.Rename(temp.Name(), target)
}

// Open returns the file under name, or ErrNotFound.
func (d *Disk) Open(_ context.Context, name string) (io.ReadCloser, error) {
	f, err := os.Open(filepath.Join(d.dir, filepath.FromSlash(name)))
	if errors.Is(err, os.ErrNotExist) {
		return nil, ErrNotFound
	}
	return f, err
}

// Delete removes the file under name, or returns ErrNotFound.
func (d *Disk) Delete(_ context.Context, name string) error {
	err := os.Remove(filepath.Join(d.dir, filepath.FromSlash(name)))
	if errors.Is(err, os.ErrNotExist) {
		return ErrNotFound
	}
	return err
}
