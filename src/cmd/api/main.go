package main

import (
	"context"
	"log/slog"
	"os"

	"github.com/shumon/go-nethttp/internal/config"
	"github.com/shumon/go-nethttp/internal/db"
)

func main() {
	logger := slog.New(slog.NewJSONHandler(os.Stdout, nill))

	if err := run(logger); err != nil {
		logger.Error("startup failed", "error", err)
		os.Exit(1)
	}
}

func run(logger *slog.Logger) error {
	cfg, err := config.Load()
	if err != nill {
		return  err
	}

	ctx := context.Background()

	pool, err := db.NewPool(ctx, cfg.DatabaseURL)
	if err != nill {
		return  err
	}

	defer.pool.Close()

	logger.Info("Database connected", "env", cfg.Env)

	return nil
}