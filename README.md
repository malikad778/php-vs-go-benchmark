# PHP Laravel vs Go Fiber Benchmark

A real-world performance comparison between PHP (Laravel 11) and Go (Fiber) with a 500K+ record database.

## Results Summary

| Endpoint | PHP (ms) | Go (ms) | Difference |
|----------|----------|---------|------------|
| Health Check | ~100 | ~2 | Go 50x faster |
| Users (paginated) | ~130 | ~5 | Go 26x faster |
| Products | ~140 | ~11 | Go 13x faster |
| **Stats (heavy)** | **~30,000** | **~1,500** | **Go 20x faster** |

## System Specs (Test Environment)

- **OS:** Windows 11 Pro (Build 26100)
- **RAM:** 16 GB
- **PHP:** 8.2.12 + OPcache + JIT
- **Go:** 1.25.5 (compiled binary)
- **MySQL:** 8.0 (XAMPP)

## Database

500K+ records across 5 tables:
- 10,000 users
- 100 categories
- 50,000 products
- 100,000 orders
- ~300,000 order items

## Project Structure

```
├── php-benchmark/          # Laravel 11 + Octane
│   ├── app/Models/         # Eloquent models
│   ├── app/Http/Controllers/Api/
│   ├── database/migrations/
│   └── database/seeders/
│
├── go-benchmark/           # Go + Fiber + GORM
│   ├── models/
│   ├── handlers/
│   ├── database/
│   └── main.go
│
├── benchmark-reddit.ps1    # Benchmark script
└── README.md
```

## Quick Start

### Prerequisites
- PHP 8.2+ with Composer
- Go 1.21+
- MySQL 8.0

### Setup

1. **Create MySQL database:**
```sql
CREATE DATABASE benchmark;
```

2. **PHP Setup:**
```bash
cd php-benchmark
composer install
cp .env.example .env
# Edit .env with your MySQL credentials
php artisan migrate
php artisan db:seed --class=BenchmarkSeeder
php artisan serve --port=8000
```

3. **Go Setup:**
```bash
cd go-benchmark
go mod tidy
go run . -migrate -seed -port=8001
```

4. **Run Benchmark:**
```powershell
powershell -ExecutionPolicy Bypass -File benchmark-reddit.ps1
```

## API Endpoints

| Endpoint | Method | Description |
|----------|--------|-------------|
| `/api/health` | GET | Health check |
| `/api/users` | GET | Paginated users |
| `/api/users/{id}` | GET | User with orders |
| `/api/products` | GET | Products with category |
| `/api/products/search` | GET | Full-text search |
| `/api/stats` | GET | Complex aggregations (heavy) |
| `/api/orders` | POST | Create order |

## Notes

- Both implementations use their respective ORMs (Eloquent vs GORM)
- Same database schema and queries
- This compares frameworks devs actually use, not raw language performance
- PHP with FPM + nginx would improve concurrency but not single-request latency

## License

MIT
