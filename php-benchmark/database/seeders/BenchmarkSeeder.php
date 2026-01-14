<?php

namespace Database\Seeders;

use App\Models\Category;
use App\Models\Order;
use App\Models\OrderItem;
use App\Models\Product;
use App\Models\User;
use Illuminate\Database\Seeder;
use Illuminate\Support\Facades\DB;
use Illuminate\Support\Facades\Hash;

class BenchmarkSeeder extends Seeder
{
    /**
     * Seed the database with large dataset for benchmarking.
     * - 10,000 users
     * - 100 categories
     * - 50,000 products
     * - 100,000 orders
     * - 300,000 order items
     */
    public function run(): void
    {
        $this->command->info('Starting benchmark data seeding...');
        
        // Disable foreign key checks for faster seeding
        DB::statement('SET FOREIGN_KEY_CHECKS=0');
        
        $this->seedCategories();
        $this->seedUsers();
        $this->seedProducts();
        $this->seedOrders();
        
        DB::statement('SET FOREIGN_KEY_CHECKS=1');
        
        $this->command->info('Benchmark seeding completed!');
    }

    private function seedCategories(): void
    {
        $this->command->info('Seeding 100 categories...');
        
        $categories = [];
        $now = now();
        
        // Create 20 parent categories
        for ($i = 1; $i <= 20; $i++) {
            $categories[] = [
                'id' => $i,
                'name' => "Category $i",
                'parent_id' => null,
                'created_at' => $now,
                'updated_at' => $now,
            ];
        }
        
        // Create 80 child categories
        for ($i = 21; $i <= 100; $i++) {
            $categories[] = [
                'id' => $i,
                'name' => "Subcategory $i",
                'parent_id' => rand(1, 20),
                'created_at' => $now,
                'updated_at' => $now,
            ];
        }
        
        Category::insert($categories);
        $this->command->info('Categories seeded.');
    }

    private function seedUsers(): void
    {
        $this->command->info('Seeding 10,000 users...');
        
        $batchSize = 1000;
        $password = Hash::make('password');
        $now = now();
        
        for ($batch = 0; $batch < 10; $batch++) {
            $users = [];
            $start = $batch * $batchSize + 1;
            $end = $start + $batchSize;
            
            for ($i = $start; $i < $end; $i++) {
                $users[] = [
                    'name' => "User $i",
                    'email' => "user$i@benchmark.test",
                    'password' => $password,
                    'created_at' => $now->copy()->subDays(rand(0, 365)),
                    'updated_at' => $now,
                ];
            }
            
            User::insert($users);
            $this->command->info("Users batch " . ($batch + 1) . "/10 complete");
        }
    }

    private function seedProducts(): void
    {
        $this->command->info('Seeding 50,000 products...');
        
        $batchSize = 5000;
        $now = now();
        $descriptions = [
            'A high-quality product designed for everyday use.',
            'Premium item with exceptional durability and performance.',
            'Best-selling item with excellent customer reviews.',
            'Professional-grade equipment for serious users.',
            'Affordable option without compromising on quality.',
        ];
        
        for ($batch = 0; $batch < 10; $batch++) {
            $products = [];
            $start = $batch * $batchSize + 1;
            $end = $start + $batchSize;
            
            for ($i = $start; $i < $end; $i++) {
                $products[] = [
                    'name' => "Product $i",
                    'description' => $descriptions[array_rand($descriptions)] . " SKU: PROD-$i",
                    'price' => rand(100, 100000) / 100,
                    'stock' => rand(0, 1000),
                    'category_id' => rand(1, 100),
                    'created_at' => $now->copy()->subDays(rand(0, 180)),
                    'updated_at' => $now,
                ];
            }
            
            Product::insert($products);
            $this->command->info("Products batch " . ($batch + 1) . "/10 complete");
        }
    }

    private function seedOrders(): void
    {
        $this->command->info('Seeding 100,000 orders with ~300,000 items...');
        
        $batchSize = 5000;
        $now = now();
        $statuses = ['pending', 'processing', 'shipped', 'delivered', 'cancelled'];
        
        for ($batch = 0; $batch < 20; $batch++) {
            $orders = [];
            $orderItems = [];
            $start = $batch * $batchSize + 1;
            $end = $start + $batchSize;
            $orderIdCounter = $start;
            
            for ($i = $start; $i < $end; $i++) {
                $orderDate = $now->copy()->subDays(rand(0, 365));
                $total = 0;
                $itemCount = rand(1, 5); // Each order has 1-5 items (avg ~3)
                
                // Generate items for this order
                $itemsForThisOrder = [];
                for ($j = 0; $j < $itemCount; $j++) {
                    $price = rand(100, 50000) / 100;
                    $quantity = rand(1, 5);
                    $total += $price * $quantity;
                    
                    $itemsForThisOrder[] = [
                        'order_id' => $orderIdCounter,
                        'product_id' => rand(1, 50000),
                        'quantity' => $quantity,
                        'price' => $price,
                        'created_at' => $orderDate,
                        'updated_at' => $orderDate,
                    ];
                }
                
                $orders[] = [
                    'id' => $orderIdCounter,
                    'user_id' => rand(1, 10000),
                    'total' => round($total, 2),
                    'status' => $statuses[array_rand($statuses)],
                    'created_at' => $orderDate,
                    'updated_at' => $orderDate,
                ];
                
                $orderItems = array_merge($orderItems, $itemsForThisOrder);
                $orderIdCounter++;
            }
            
            // Insert orders first
            Order::insert($orders);
            
            // Insert items in smaller batches
            foreach (array_chunk($orderItems, 2000) as $itemChunk) {
                OrderItem::insert($itemChunk);
            }
            
            $this->command->info("Orders batch " . ($batch + 1) . "/20 complete (" . count($orderItems) . " items)");
        }
    }
}
