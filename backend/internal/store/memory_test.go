package store_test

import (
	"testing"

	"asphalt/backend/internal/store"
	"asphalt/backend/internal/store/storetest"
)

func TestMemoryKeepsTheContract(t *testing.T) {
	storetest.Run(t, func(t *testing.T) store.Store { return store.NewMemory() })
}
