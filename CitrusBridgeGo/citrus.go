package citruscore

import (
	"fmt"
	"os"
	"path/filepath"
	"sync"

	"github.com/metacubex/mihomo/config"
	C "github.com/metacubex/mihomo/constant"
	"github.com/metacubex/mihomo/hub"
	"github.com/metacubex/mihomo/hub/executor"
	"github.com/metacubex/mihomo/log"
)

type LogCallback interface {
	OnLog(level string, payload string)
}

var (
	mu       sync.Mutex
	running  bool
	logCb    LogCallback
	logStart sync.Once
)

func SetLogCallback(cb LogCallback) {
	mu.Lock()
	logCb = cb
	mu.Unlock()

	logStart.Do(func() {
		sub := log.Subscribe()
		go func() {
			for elm := range sub {
				mu.Lock()
				c := logCb
				mu.Unlock()
				if c != nil {
					c.OnLog(elm.LogLevel.String(), elm.Payload)
				}
			}
		}()
	})
}

func Start(homeDir string, configYaml string) error {
	mu.Lock()
	defer mu.Unlock()

	if homeDir != "" {
		_ = os.MkdirAll(homeDir, 0755)
		C.SetHomeDir(homeDir)
		cfgFile := filepath.Join(homeDir, "config.yaml")
		C.SetConfig(cfgFile)
		_ = config.Init(homeDir)
	}

	if err := hub.Parse([]byte(configYaml)); err != nil {
		return fmt.Errorf("hub.Parse: %w", err)
	}
	running = true
	return nil
}

func Stop() {
	mu.Lock()
	defer mu.Unlock()
	if running {
		executor.Shutdown()
		running = false
	}
}

func IsRunning() bool {
	mu.Lock()
	defer mu.Unlock()
	return running
}
