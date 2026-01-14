package handlers

import (
	"go-benchmark/database"
	"go-benchmark/models"
	"math"
	"strconv"
	"time"

	"github.com/gofiber/fiber/v2"
	"gorm.io/gorm"
)

// Health check - Light
func Health(c *fiber.Ctx) error {
	return c.JSON(fiber.Map{
		"status":    "ok",
		"timestamp": time.Now().Format(time.RFC3339),
		"server":    "Go/Fiber",
	})
}

// Paginated users list - Medium
func Users(c *fiber.Ctx) error {
	page, _ := strconv.Atoi(c.Query("page", "1"))
	perPage, _ := strconv.Atoi(c.Query("per_page", "50"))
	if perPage > 100 {
		perPage = 100
	}

	var users []models.User
	var total int64

	db := database.GetDB()
	db.Model(&models.User{}).Count(&total)
	db.Select("id, name, email, created_at").
		Order("id").
		Offset((page - 1) * perPage).
		Limit(perPage).
		Find(&users)

	return c.JSON(fiber.Map{
		"data":         users,
		"current_page": page,
		"per_page":     perPage,
		"total":        total,
		"last_page":    int(math.Ceil(float64(total) / float64(perPage))),
	})
}

// User with orders - Heavy (joins)
func UserDetail(c *fiber.Ctx) error {
	id, err := strconv.Atoi(c.Params("id"))
	if err != nil {
		return c.Status(400).JSON(fiber.Map{"error": "Invalid user ID"})
	}

	var user models.User
	db := database.GetDB()

	result := db.Preload("Orders", func(db *gorm.DB) *gorm.DB {
		return db.Preload("Items.Product").Order("created_at DESC").Limit(10)
	}).First(&user, id)

	if result.Error != nil {
		return c.Status(404).JSON(fiber.Map{"error": "User not found"})
	}

	var totalOrders int64
	var totalSpent float64
	db.Model(&models.Order{}).Where("user_id = ?", id).Count(&totalOrders)
	db.Model(&models.Order{}).Where("user_id = ?", id).Select("COALESCE(SUM(total), 0)").Scan(&totalSpent)

	return c.JSON(fiber.Map{
		"user":         user,
		"total_orders": totalOrders,
		"total_spent":  totalSpent,
	})
}

// Paginated products with category - Medium
func Products(c *fiber.Ctx) error {
	page, _ := strconv.Atoi(c.Query("page", "1"))
	perPage, _ := strconv.Atoi(c.Query("per_page", "50"))
	if perPage > 100 {
		perPage = 100
	}

	var products []models.Product
	var total int64

	db := database.GetDB()
	db.Model(&models.Product{}).Count(&total)
	db.Preload("Category").
		Order("id").
		Offset((page - 1) * perPage).
		Limit(perPage).
		Find(&products)

	return c.JSON(fiber.Map{
		"data":         products,
		"current_page": page,
		"per_page":     perPage,
		"total":        total,
		"last_page":    int(math.Ceil(float64(total) / float64(perPage))),
	})
}

// Full-text search - Heavy
func SearchProducts(c *fiber.Ctx) error {
	query := c.Query("q", "")
	page, _ := strconv.Atoi(c.Query("page", "1"))
	perPage, _ := strconv.Atoi(c.Query("per_page", "50"))

	var products []models.Product
	var total int64

	db := database.GetDB()
	searchPattern := "%" + query + "%"

	searchQuery := db.Model(&models.Product{}).
		Where("name LIKE ? OR description LIKE ?", searchPattern, searchPattern)

	searchQuery.Count(&total)
	searchQuery.Preload("Category").
		Offset((page - 1) * perPage).
		Limit(perPage).
		Find(&products)

	return c.JSON(fiber.Map{
		"data":         products,
		"current_page": page,
		"per_page":     perPage,
		"total":        total,
		"last_page":    int(math.Ceil(float64(total) / float64(perPage))),
	})
}

// Complex aggregations - Very Heavy
func Stats(c *fiber.Ctx) error {
	db := database.GetDB()

	// User stats
	var totalUsers, usersWithOrders, usersWithoutOrders int64
	db.Model(&models.User{}).Count(&totalUsers)
	db.Model(&models.User{}).Where("id IN (SELECT DISTINCT user_id FROM orders)").Count(&usersWithOrders)
	usersWithoutOrders = totalUsers - usersWithOrders

	// Product stats
	var totalProducts int64
	var avgPrice, totalStock float64
	db.Model(&models.Product{}).Count(&totalProducts)
	db.Model(&models.Product{}).Select("COALESCE(AVG(price), 0)").Scan(&avgPrice)
	db.Model(&models.Product{}).Select("COALESCE(SUM(stock), 0)").Scan(&totalStock)

	// Products by category (top 10)
	type CategoryCount struct {
		ID            uint   `json:"id"`
		Name          string `json:"name"`
		ProductsCount int64  `json:"products_count"`
	}
	var productsByCategory []CategoryCount
	db.Model(&models.Category{}).
		Select("categories.id, categories.name, COUNT(products.id) as products_count").
		Joins("LEFT JOIN products ON products.category_id = categories.id").
		Group("categories.id").
		Order("products_count DESC").
		Limit(10).
		Scan(&productsByCategory)

	// Order stats
	var totalOrders int64
	var totalRevenue, avgOrderValue float64
	db.Model(&models.Order{}).Count(&totalOrders)
	db.Model(&models.Order{}).Select("COALESCE(SUM(total), 0)").Scan(&totalRevenue)
	db.Model(&models.Order{}).Select("COALESCE(AVG(total), 0)").Scan(&avgOrderValue)

	// Orders by status
	type StatusCount struct {
		Status  string  `json:"status"`
		Count   int64   `json:"count"`
		Revenue float64 `json:"revenue"`
	}
	var ordersByStatus []StatusCount
	db.Model(&models.Order{}).
		Select("status, COUNT(*) as count, SUM(total) as revenue").
		Group("status").
		Scan(&ordersByStatus)

	// Monthly revenue (last 12 months)
	type MonthlyRevenue struct {
		Month   string  `json:"month"`
		Orders  int64   `json:"orders"`
		Revenue float64 `json:"revenue"`
	}
	var monthlyRevenue []MonthlyRevenue
	db.Model(&models.Order{}).
		Select("DATE_FORMAT(created_at, '%Y-%m') as month, COUNT(*) as orders, SUM(total) as revenue").
		Group("month").
		Order("month DESC").
		Limit(12).
		Scan(&monthlyRevenue)

	// Top products by sales
	type TopProduct struct {
		ProductID   uint    `json:"product_id"`
		ProductName string  `json:"product_name"`
		TotalSold   int64   `json:"total_sold"`
		Revenue     float64 `json:"revenue"`
	}
	var topProducts []TopProduct
	db.Model(&models.OrderItem{}).
		Select("order_items.product_id, products.name as product_name, SUM(order_items.quantity) as total_sold, SUM(order_items.price * order_items.quantity) as revenue").
		Joins("LEFT JOIN products ON products.id = order_items.product_id").
		Group("order_items.product_id").
		Order("total_sold DESC").
		Limit(10).
		Scan(&topProducts)

	return c.JSON(fiber.Map{
		"users": fiber.Map{
			"total":          totalUsers,
			"with_orders":    usersWithOrders,
			"without_orders": usersWithoutOrders,
		},
		"products": fiber.Map{
			"total":       totalProducts,
			"avg_price":   math.Round(avgPrice*100) / 100,
			"total_stock": totalStock,
			"by_category": productsByCategory,
		},
		"orders": fiber.Map{
			"total":           totalOrders,
			"total_revenue":   math.Round(totalRevenue*100) / 100,
			"avg_order_value": math.Round(avgOrderValue*100) / 100,
			"by_status":       ordersByStatus,
			"monthly_revenue": monthlyRevenue,
		},
		"top_products": topProducts,
	})
}

// Create order (transaction) - Heavy write
func CreateOrder(c *fiber.Ctx) error {
	type OrderItemRequest struct {
		ProductID uint `json:"product_id"`
		Quantity  int  `json:"quantity"`
	}

	type CreateOrderRequest struct {
		UserID uint               `json:"user_id"`
		Items  []OrderItemRequest `json:"items"`
	}

	var req CreateOrderRequest
	if err := c.BodyParser(&req); err != nil {
		return c.Status(400).JSON(fiber.Map{"error": "Invalid request body"})
	}

	if req.UserID == 0 || len(req.Items) == 0 {
		return c.Status(400).JSON(fiber.Map{"error": "user_id and items are required"})
	}

	db := database.GetDB()

	// Transaction
	var order models.Order
	err := db.Transaction(func(tx *gorm.DB) error {
		// Verify user exists
		var user models.User
		if err := tx.First(&user, req.UserID).Error; err != nil {
			return err
		}

		// Create order
		order = models.Order{
			UserID: req.UserID,
			Total:  0,
			Status: "pending",
		}
		if err := tx.Create(&order).Error; err != nil {
			return err
		}

		var total float64
		for _, item := range req.Items {
			// Get product
			var product models.Product
			if err := tx.First(&product, item.ProductID).Error; err != nil {
				return err
			}

			// Create order item
			orderItem := models.OrderItem{
				OrderID:   order.ID,
				ProductID: product.ID,
				Quantity:  item.Quantity,
				Price:     product.Price,
			}
			if err := tx.Create(&orderItem).Error; err != nil {
				return err
			}

			total += product.Price * float64(item.Quantity)

			// Decrease stock
			if err := tx.Model(&product).Update("stock", gorm.Expr("stock - ?", item.Quantity)).Error; err != nil {
				return err
			}
		}

		// Update order total
		order.Total = total
		return tx.Save(&order).Error
	})

	if err != nil {
		return c.Status(500).JSON(fiber.Map{"error": err.Error()})
	}

	// Reload with items
	db.Preload("Items.Product").First(&order, order.ID)

	return c.Status(201).JSON(order)
}
