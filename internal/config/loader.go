package config

import (
	"bytes"
	"errors"
	"fmt"
	"io"
	"os"
	"path/filepath"
	"runtime"

	"github.com/TillmanBuildsTech/serv/pkg/api"
	"gopkg.in/yaml.v3"
)

// CurrentVersion is the newest config schema version this build understands.
const CurrentVersion = 1

func Load(path string) (*api.ServiceConfig, error) {
	data, err := os.ReadFile(path)
	if err != nil {
		return nil, fmt.Errorf("reading config file: %w", err)
	}
	return Parse(data)
}

// Parse decodes a config document. Unknown keys are an error, so typos such
// as "start_typ" fail loudly instead of silently falling back to defaults.
func Parse(data []byte) (*api.ServiceConfig, error) {
	var cfg api.ServiceConfig
	dec := yaml.NewDecoder(bytes.NewReader(data))
	dec.KnownFields(true)
	if err := dec.Decode(&cfg); err != nil && !errors.Is(err, io.EOF) {
		return nil, fmt.Errorf("parsing config: %w", err)
	}
	if cfg.Version < 0 || cfg.Version > CurrentVersion {
		return nil, fmt.Errorf("unsupported config version %d (this serv supports up to %d; upgrade serv or fix the version field)", cfg.Version, CurrentVersion)
	}
	ApplyDefaults(&cfg)
	return &cfg, nil
}

func DefaultConfigPath(serviceName string) string {
	return filepath.Join(ConfigRoot(), serviceName, "config.yaml")
}

// ConfigRoot returns the per-OS directory holding one subdirectory per
// serv-managed service (overridable with SERV_CONFIG_DIR).
func ConfigRoot() string {
	if dir := os.Getenv("SERV_CONFIG_DIR"); dir != "" {
		return dir
	}
	switch runtime.GOOS {
	case "windows":
		programData := os.Getenv("PROGRAMDATA")
		if programData == "" {
			programData = `C:\ProgramData`
		}
		return filepath.Join(programData, "serv")
	case "darwin":
		home, _ := os.UserHomeDir()
		return filepath.Join(home, "Library", "Application Support", "serv")
	default:
		return filepath.Join("/etc", "serv")
	}
}
