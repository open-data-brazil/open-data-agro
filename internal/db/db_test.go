package db

import (
	"errors"
	"fmt"
	"testing"

	"github.com/jackc/pgx/v5"
)

func TestSchemaMissingHelpers(t *testing.T) {
	t.Parallel()

	if !ErrPromotionSchemaMissing(errors.New(`relation "catalog.promotion_jobs" does not exist`)) {
		t.Fatal("expected promotion schema missing")
	}
	if ErrPromotionSchemaMissing(errors.New("unrelated")) || ErrPromotionSchemaMissing(nil) {
		t.Fatal("unexpected promotion schema error match")
	}
	if !ErrAnalyticsSchemaMissing(errors.New(`schema "analytics" does not exist`)) {
		t.Fatal("expected analytics schema missing")
	}
	if ErrAnalyticsSchemaMissing(errors.New("unrelated")) || ErrAnalyticsSchemaMissing(nil) {
		t.Fatal("unexpected analytics schema error match")
	}
}

func TestNullIfEmpty(t *testing.T) {
	t.Parallel()

	if nullIfEmpty("") != nil || nullIfEmpty("  ") != nil {
		t.Fatal("expected empty/whitespace to become nil")
	}
	if got := nullIfEmpty("2026-01-01"); got != "2026-01-01" {
		t.Fatalf("unexpected non-empty value: %#v", got)
	}
}

func TestCopyFromStringRows(t *testing.T) {
	t.Parallel()

	src := stringRowsToAny([][]string{{"a", "b"}, {"c", "d"}})
	var got [][]any
	for src.Next() {
		values, err := src.Values()
		if err != nil {
			t.Fatalf("Values: %v", err)
		}
		got = append(got, values)
	}
	if err := src.Err(); err != nil {
		t.Fatalf("Err: %v", err)
	}
	if len(got) != 2 || len(got[0]) != 2 || got[0][0] != "a" || got[1][1] != "d" {
		t.Fatalf("unexpected rows: %#v", got)
	}
	empty := &copyFromStringRows{idx: -1}
	if _, err := empty.Values(); err == nil {
		t.Fatal("expected out-of-range error before Next")
	}
}

func TestIsNoRows(t *testing.T) {
	t.Parallel()

	if !isNoRows(pgx.ErrNoRows) {
		t.Fatal("expected pgx.ErrNoRows to match")
	}
	if !isNoRows(fmt.Errorf("wrapped: %w", pgx.ErrNoRows)) {
		t.Fatal("expected wrapped pgx.ErrNoRows to match")
	}
	if isNoRows(errors.New("other error")) || isNoRows(nil) {
		t.Fatal("unexpected no-rows match")
	}
}
