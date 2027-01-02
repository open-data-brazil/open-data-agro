package main

import "testing"

func TestMVPDatasetIDs(t *testing.T) {
	t.Parallel()

	ids := mvpDatasetIDs()
	if len(ids) != 2 {
		t.Fatalf("mvpDatasetIDs: got %d entries want 2", len(ids))
	}
	for _, id := range []string{"conab.estimativa-graos", "conab.serie-historica-graos"} {
		if _, ok := ids[id]; !ok {
			t.Fatalf("missing MVP dataset %q", id)
		}
	}
}
