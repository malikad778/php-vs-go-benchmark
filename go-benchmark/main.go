package main

import (
	"flag"
	"log"
	"os"

	"go-benchmark/database"
	"go-benchmark/handlers"

	"github.com/gofiber/fiber/v2"
	"github.com/gofiber/fiber/v2/middleware/cors"
	"github.com/gofiber/fiber/v2/middleware/logger"
	"github.com/gofiber/fiber/v2/middleware/recover"
)

func main() {
	// Parse command flags
	port := flag.String("port", "8001", "Port to run the server on")
	seed := flag.Bool("seed", false, "Seed the database with benchmark data")
	migrate := flag.Bool("migrate", false, "Run database migrations")
	flag.Parse()

	// Initialize database
	if err := database.InitDB(); err != nil {
		log.Fatalf("Failed to connect to database: %v", err)
	}
	log.Println("Database connected successfully")

	// Run migrations if requested
	if *migrate {
		log.Println("Running database migrations...")
		if err := database.AutoMigrate(); err != nil {
			log.Fatalf("Failed to migrate database: %v", err)
		}
		log.Println("Migrations completed")
	}

	// Seed if requested
	if *seed {
		if err := database.SeedDatabase(); err != nil {
			log.Fatalf("Failed to seed database: %v", err)
		}
	}

	// Create Fiber app with optimized config
	app := fiber.New(fiber.Config{
		Prefork:       false, // Set to true for production (uses all CPU cores)
		CaseSensitive: true,
		StrictRouting: true,
		ServerHeader:  "Go/Fiber Benchmark",
		AppName:       "Go Benchmark v1.0.0",
	})

	// Middleware
	app.Use(recover.New())
	app.Use(cors.New())

	// Conditional logger (disable for pure benchmarks)
	if os.Getenv("DISABLE_LOGGING") != "true" {
		app.Use(logger.New(logger.Config{
			Format: "[${time}] ${status} - ${latency} ${method} ${path}\n",
		}))
	}

	// API Routes
	api := app.Group("/api")
	{
		api.Get("/health", handlers.Health)
		api.Get("/users", handlers.Users)
		api.Get("/users/:id", handlers.UserDetail)
		api.Get("/products", handlers.Products)
		api.Get("/products/search", handlers.SearchProducts)
		api.Get("/stats", handlers.Stats)
		api.Post("/orders", handlers.CreateOrder)
	}

	// Start server
	log.Printf("Starting Go Fiber server on port %s...\n", *port)
	if err := app.Listen(":" + *port); err != nil {
		log.Fatalf("Failed to start server: %v", err)
	}
}
