package evidence

import (
	"bytes"
	"context"
	"io"
	"sync"
)

// Memory keeps files in a map. The handler tests use it, and the server never does.
type Memory struct {
	mu    sync.Mutex
	files map[string][]byte
}

// NewMemory returns an empty Files.
func NewMemory() *Memory {
	return &Memory{files: map[string][]byte{}}
}

// Put reads the whole reader before it stores anything, so a failed upload leaves no file.
func (m *Memory) Put(_ context.Context, name string, r io.Reader) error {
	body, err := io.ReadAll(r)
	if err != nil {
		return err
	}
	m.mu.Lock()
	defer m.mu.Unlock()
	m.files[name] = body
	return nil
}

// Open returns the file under name, or ErrNotFound.
func (m *Memory) Open(_ context.Context, name string) (io.ReadCloser, error) {
	m.mu.Lock()
	defer m.mu.Unlock()
	body, ok := m.files[name]
	if !ok {
		return nil, ErrNotFound
	}
	return io.NopCloser(bytes.NewReader(body)), nil
}

// Delete removes the file under name, or returns ErrNotFound.
func (m *Memory) Delete(_ context.Context, name string) error {
	m.mu.Lock()
	defer m.mu.Unlock()
	if _, ok := m.files[name]; !ok {
		return ErrNotFound
	}
	delete(m.files, name)
	return nil
}
