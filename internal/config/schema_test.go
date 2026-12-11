package config

import (
	"strings"
	"testing"

	"github.com/TillmanBuildsTech/serv/pkg/api"
	"gopkg.in/yaml.v3"
)

func TestParse_RejectsUnknownTopLevelKey(t *testing.T) {
	_, err := Parse([]byte("name: svc\nexecutable: /bin/true\nstart_typ: auto\n"))
	if err == nil {
		t.Fatal("expected error for unknown key start_typ")
	}
	if !strings.Contains(err.Error(), "start_typ") {
		t.Errorf("error should name the bad key, got: %v", err)
	}
}

func TestParse_RejectsUnknownNestedKey(t *testing.T) {
	_, err := Parse([]byte("name: svc\nstop_method:\n  console_timout: 1s\n"))
	if err == nil {
		t.Fatal("expected error for unknown nested key console_timout")
	}
	if !strings.Contains(err.Error(), "console_timout") {
		t.Errorf("error should name the bad key, got: %v", err)
	}
}

func TestParse_MissingVersionDefaultsToCurrent(t *testing.T) {
	cfg, err := Parse([]byte("name: svc\n"))
	if err != nil {
		t.Fatalf("unexpected error: %v", err)
	}
	if cfg.Version != CurrentVersion {
		t.Errorf("expected version %d, got %d", CurrentVersion, cfg.Version)
	}
}

func TestParse_ExplicitCurrentVersion(t *testing.T) {
	cfg, err := Parse([]byte("version: 1\nname: svc\n"))
	if err != nil {
		t.Fatalf("unexpected error: %v", err)
	}
	if cfg.Version != 1 {
		t.Errorf("expected version 1, got %d", cfg.Version)
	}
}

func TestParse_RejectsFutureVersion(t *testing.T) {
	_, err := Parse([]byte("version: 2\nname: svc\n"))
	if err == nil {
		t.Fatal("expected error for version newer than supported")
	}
	if !strings.Contains(err.Error(), "unsupported config version 2") {
		t.Errorf("unexpected error message: %v", err)
	}
}

func TestParse_RejectsNegativeVersion(t *testing.T) {
	if _, err := Parse([]byte("version: -1\nname: svc\n")); err == nil {
		t.Fatal("expected error for negative version")
	}
}

func TestParse_EmptyDocument(t *testing.T) {
	cfg, err := Parse([]byte(""))
	if err != nil {
		t.Fatalf("unexpected error for empty document: %v", err)
	}
	if cfg.Version != CurrentVersion {
		t.Errorf("expected version %d, got %d", CurrentVersion, cfg.Version)
	}
}

func TestParse_MarshalRoundTrip(t *testing.T) {
	cfg := &api.ServiceConfig{
		Version:    CurrentVersion,
		Name:       "svc",
		Executable: "/bin/true",
		StartType:  api.StartTypeManual,
	}
	data, err := yaml.Marshal(cfg)
	if err != nil {
		t.Fatalf("marshal: %v", err)
	}
	got, err := Parse(data)
	if err != nil {
		t.Fatalf("a marshaled config must parse strictly: %v\n%s", err, data)
	}
	if got.Version != CurrentVersion || got.Name != "svc" {
		t.Errorf("round trip lost fields: %+v", got)
	}
}
