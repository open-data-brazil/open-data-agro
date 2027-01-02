package main

import (
	"bytes"
	"strings"
	"testing"
)

func TestProcessorRootCommandsAndVersion(t *testing.T) {
	t.Parallel()

	root := newRootCmd()
	for _, name := range []string{"version", "promote", "smoke", "quality", "sync-postgres"} {
		if cmd, _, err := root.Find([]string{name}); err != nil || cmd.Name() != name {
			t.Errorf("missing subcommand %q: cmd=%v err=%v", name, cmd, err)
		}
	}
	var out bytes.Buffer
	root.SetOut(&out)
	root.SetArgs([]string{"version"})
	if err := root.Execute(); err != nil {
		t.Fatalf("version command: %v", err)
	}
	if got := strings.TrimSpace(out.String()); got != "processor "+version {
		t.Fatalf("version output: got %q", got)
	}
}
