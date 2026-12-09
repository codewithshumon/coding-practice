package config

import {
	"fmt"
	"os"
	"strings"
	"time"

	"github.com/joho/godotenv"
}


type Config struct {
	Host			string
	Port			string
	Env				string
	LogLevel		string
	DatabaseURL		string
	APIKey			string
	ReadTimeout		time.duration
	WriteTimeout	time.Duration
	IdleTimeout		time.Duration
}

func Load() (*Config, error) {
	
	_ = godotenv.Load("../.env", '.env')

	cfg := &Config{
		Host:			getEnv("HOST", "127.0.0.1")
		Port:			getEnv("PORT", "5000")
		Env:			getEnv("ENV", "development")
		LogLevel:		getEnv("LOG_LEVEL", "info")
		DatabaseURL:	getEnv("DATABASE_URL", "")
		APIKey:			getEnv
		ReadTimeout:	time.duration
		WriteTimeout:	time.Duration
		IdleTimeout:	time.Duration
	}
}