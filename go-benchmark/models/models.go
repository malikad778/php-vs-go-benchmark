package models

import (
	"time"
)

// User model - 10,000 records
type User struct {
	ID        uint      `json:"id" gorm:"primaryKey"`
	Name      string    `json:"name" gorm:"size:255"`
	Email     string    `json:"email" gorm:"size:255;uniqueIndex"`
	Password  string    `json:"-" gorm:"size:255"`
	CreatedAt time.Time `json:"created_at"`
	UpdatedAt time.Time `json:"updated_at"`
	Orders    []Order   `json:"orders,omitempty" gorm:"foreignKey:UserID"`
}

// Category model - 100 records (with self-referencing)
type Category struct {
	ID        uint       `json:"id" gorm:"primaryKey"`
	Name      string     `json:"name" gorm:"size:255"`
	ParentID  *uint      `json:"parent_id" gorm:"index"`
	CreatedAt time.Time  `json:"created_at"`
	UpdatedAt time.Time  `json:"updated_at"`
	Parent    *Category  `json:"parent,omitempty" gorm:"foreignKey:ParentID"`
	Children  []Category `json:"children,omitempty" gorm:"foreignKey:ParentID"`
	Products  []Product  `json:"products,omitempty" gorm:"foreignKey:CategoryID"`
}

// Product model - 50,000 records
type Product struct {
	ID          uint      `json:"id" gorm:"primaryKey"`
	Name        string    `json:"name" gorm:"size:255;index:idx_product_search,class:FULLTEXT"`
	Description string    `json:"description" gorm:"type:text;index:idx_product_search,class:FULLTEXT"`
	Price       float64   `json:"price" gorm:"type:decimal(10,2);index"`
	Stock       int       `json:"stock" gorm:"default:0"`
	CategoryID  uint      `json:"category_id" gorm:"index"`
	CreatedAt   time.Time `json:"created_at"`
	UpdatedAt   time.Time `json:"updated_at"`
	Category    *Category `json:"category,omitempty" gorm:"foreignKey:CategoryID"`
}

// Order model - 100,000 records
type Order struct {
	ID        uint        `json:"id" gorm:"primaryKey"`
	UserID    uint        `json:"user_id" gorm:"index"`
	Total     float64     `json:"total" gorm:"type:decimal(12,2)"`
	Status    string      `json:"status" gorm:"size:50;index;default:'pending'"`
	CreatedAt time.Time   `json:"created_at" gorm:"index"`
	UpdatedAt time.Time   `json:"updated_at"`
	User      *User       `json:"user,omitempty" gorm:"foreignKey:UserID"`
	Items     []OrderItem `json:"items,omitempty" gorm:"foreignKey:OrderID"`
}

// OrderItem model - 300,000 records
type OrderItem struct {
	ID        uint      `json:"id" gorm:"primaryKey"`
	OrderID   uint      `json:"order_id" gorm:"index:idx_order_product"`
	ProductID uint      `json:"product_id" gorm:"index:idx_order_product"`
	Quantity  int       `json:"quantity"`
	Price     float64   `json:"price" gorm:"type:decimal(10,2)"`
	CreatedAt time.Time `json:"created_at"`
	UpdatedAt time.Time `json:"updated_at"`
	Order     *Order    `json:"order,omitempty" gorm:"foreignKey:OrderID"`
	Product   *Product  `json:"product,omitempty" gorm:"foreignKey:ProductID"`
}
