package database

import (
	"fmt"
	"log"
	"math/rand"
	"time"

	"go-benchmark/models"

	"gorm.io/gorm"
)

// SeedDatabase seeds the database with benchmark data
// - 10,000 users
// - 100 categories
// - 50,000 products
// - 100,000 orders
// - ~300,000 order items
func SeedDatabase() error {
	db := GetDB()

	// Check if already seeded
	var count int64
	db.Model(&models.User{}).Count(&count)
	if count > 0 {
		log.Println("Database already seeded, skipping...")
		return nil
	}

	log.Println("Starting benchmark data seeding...")

	if err := seedCategories(db); err != nil {
		return err
	}
	if err := seedUsers(db); err != nil {
		return err
	}
	if err := seedProducts(db); err != nil {
		return err
	}
	if err := seedOrders(db); err != nil {
		return err
	}

	log.Println("Benchmark seeding completed!")
	return nil
}

func seedCategories(db *gorm.DB) error {
	log.Println("Seeding 100 categories...")

	categories := make([]models.Category, 0, 100)
	now := time.Now()

	// Create 20 parent categories
	for i := uint(1); i <= 20; i++ {
		categories = append(categories, models.Category{
			ID:        i,
			Name:      fmt.Sprintf("Category %d", i),
			ParentID:  nil,
			CreatedAt: now,
			UpdatedAt: now,
		})
	}

	// Create 80 child categories
	for i := uint(21); i <= 100; i++ {
		parentID := uint(rand.Intn(20) + 1)
		categories = append(categories, models.Category{
			ID:        i,
			Name:      fmt.Sprintf("Subcategory %d", i),
			ParentID:  &parentID,
			CreatedAt: now,
			UpdatedAt: now,
		})
	}

	return db.CreateInBatches(categories, 100).Error
}

func seedUsers(db *gorm.DB) error {
	log.Println("Seeding 10,000 users...")

	batchSize := 1000
	password := "$2y$12$K4hNNV5VZ4Tm6VF5c6Sv3ueZR1sVz0l5Q3nT5kGN9Wz9Y0yTJ6I4K" // bcrypt hash

	for batch := 0; batch < 10; batch++ {
		users := make([]models.User, 0, batchSize)
		start := batch*batchSize + 1

		for i := start; i < start+batchSize; i++ {
			createdAt := time.Now().AddDate(0, 0, -rand.Intn(365))
			users = append(users, models.User{
				Name:      fmt.Sprintf("User %d", i),
				Email:     fmt.Sprintf("user%d@benchmark.test", i),
				Password:  password,
				CreatedAt: createdAt,
				UpdatedAt: createdAt,
			})
		}

		if err := db.CreateInBatches(users, 500).Error; err != nil {
			return err
		}
		log.Printf("Users batch %d/10 complete\n", batch+1)
	}

	return nil
}

func seedProducts(db *gorm.DB) error {
	log.Println("Seeding 50,000 products...")

	batchSize := 5000
	descriptions := []string{
		"A high-quality product designed for everyday use.",
		"Premium item with exceptional durability and performance.",
		"Best-selling item with excellent customer reviews.",
		"Professional-grade equipment for serious users.",
		"Affordable option without compromising on quality.",
	}

	for batch := 0; batch < 10; batch++ {
		products := make([]models.Product, 0, batchSize)
		start := batch*batchSize + 1

		for i := start; i < start+batchSize; i++ {
			createdAt := time.Now().AddDate(0, 0, -rand.Intn(180))
			products = append(products, models.Product{
				Name:        fmt.Sprintf("Product %d", i),
				Description: fmt.Sprintf("%s SKU: PROD-%d", descriptions[rand.Intn(len(descriptions))], i),
				Price:       float64(rand.Intn(99900)+100) / 100, // 1.00 to 999.99
				Stock:       rand.Intn(1000),
				CategoryID:  uint(rand.Intn(100) + 1),
				CreatedAt:   createdAt,
				UpdatedAt:   createdAt,
			})
		}

		if err := db.CreateInBatches(products, 1000).Error; err != nil {
			return err
		}
		log.Printf("Products batch %d/10 complete\n", batch+1)
	}

	return nil
}

func seedOrders(db *gorm.DB) error {
	log.Println("Seeding 100,000 orders with ~300,000 items...")

	batchSize := 5000
	statuses := []string{"pending", "processing", "shipped", "delivered", "cancelled"}

	for batch := 0; batch < 20; batch++ {
		orders := make([]models.Order, 0, batchSize)
		allItems := make([]models.OrderItem, 0, batchSize*3)
		start := batch*batchSize + 1

		for i := start; i < start+batchSize; i++ {
			orderDate := time.Now().AddDate(0, 0, -rand.Intn(365))
			itemCount := rand.Intn(5) + 1 // 1-5 items
			total := 0.0

			// Create items for this order
			for j := 0; j < itemCount; j++ {
				price := float64(rand.Intn(49900)+100) / 100
				quantity := rand.Intn(5) + 1
				total += price * float64(quantity)

				allItems = append(allItems, models.OrderItem{
					OrderID:   uint(i),
					ProductID: uint(rand.Intn(50000) + 1),
					Quantity:  quantity,
					Price:     price,
					CreatedAt: orderDate,
					UpdatedAt: orderDate,
				})
			}

			orders = append(orders, models.Order{
				ID:        uint(i),
				UserID:    uint(rand.Intn(10000) + 1),
				Total:     total,
				Status:    statuses[rand.Intn(len(statuses))],
				CreatedAt: orderDate,
				UpdatedAt: orderDate,
			})
		}

		// Insert orders first
		if err := db.CreateInBatches(orders, 1000).Error; err != nil {
			return err
		}

		// Insert items
		if err := db.CreateInBatches(allItems, 2000).Error; err != nil {
			return err
		}

		log.Printf("Orders batch %d/20 complete (%d items)\n", batch+1, len(allItems))
	}

	return nil
}
