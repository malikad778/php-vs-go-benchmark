# PHP vs Go Benchmark - Reddit Edition
# =====================================

Write-Host ""
Write-Host "==================================================================" -ForegroundColor Cyan
Write-Host "       PHP Laravel Octane vs Go Fiber - Performance Test         " -ForegroundColor Cyan
Write-Host "                  Database: 500K+ Records                        " -ForegroundColor Cyan
Write-Host "==================================================================" -ForegroundColor Cyan
Write-Host ""

$iterations = 10

# ============ PHP BENCHMARK ============
Write-Host "------------------------------------------------------------------" -ForegroundColor Yellow
Write-Host " PHP Laravel (Port 8000)" -ForegroundColor Yellow
Write-Host "------------------------------------------------------------------" -ForegroundColor Yellow

# Warm up
Invoke-RestMethod -Uri "http://localhost:8000/api/health" | Out-Null

# Health Check
$phpHealth = Measure-Command { 
    for ($i = 0; $i -lt $iterations; $i++) { 
        Invoke-RestMethod -Uri "http://localhost:8000/api/health" | Out-Null 
    } 
}
$phpHealthAvg = [math]::Round($phpHealth.TotalMilliseconds / $iterations, 2)
Write-Host "  Health Check:    $phpHealthAvg ms/req" -ForegroundColor White

# Users (paginated)
$phpUsers = Measure-Command { 
    for ($i = 0; $i -lt $iterations; $i++) { 
        Invoke-RestMethod -Uri "http://localhost:8000/api/users" | Out-Null 
    } 
}
$phpUsersAvg = [math]::Round($phpUsers.TotalMilliseconds / $iterations, 2)
Write-Host "  Users paginated: $phpUsersAvg ms/req  [2 queries]" -ForegroundColor White

# Products
$phpProducts = Measure-Command { 
    for ($i = 0; $i -lt $iterations; $i++) { 
        Invoke-RestMethod -Uri "http://localhost:8000/api/products" | Out-Null 
    } 
}
$phpProductsAvg = [math]::Round($phpProducts.TotalMilliseconds / $iterations, 2)
Write-Host "  Products:        $phpProductsAvg ms/req  [3 queries eager load]" -ForegroundColor White

# Stats (HEAVY)
$phpStats = Measure-Command { 
    for ($i = 0; $i -lt $iterations; $i++) { 
        Invoke-RestMethod -Uri "http://localhost:8000/api/stats" | Out-Null 
    } 
}
$phpStatsAvg = [math]::Round($phpStats.TotalMilliseconds / $iterations, 2)
Write-Host "  Stats HEAVY:     $phpStatsAvg ms/req  [12+ queries aggregations]" -ForegroundColor Red

Write-Host ""

# ============ GO BENCHMARK ============
Write-Host "------------------------------------------------------------------" -ForegroundColor Green
Write-Host " Go Fiber (Port 8001)" -ForegroundColor Green
Write-Host "------------------------------------------------------------------" -ForegroundColor Green

# Warm up
Invoke-RestMethod -Uri "http://localhost:8001/api/health" | Out-Null

# Health Check
$goHealth = Measure-Command { 
    for ($i = 0; $i -lt $iterations; $i++) { 
        Invoke-RestMethod -Uri "http://localhost:8001/api/health" | Out-Null 
    } 
}
$goHealthAvg = [math]::Round($goHealth.TotalMilliseconds / $iterations, 2)
Write-Host "  Health Check:    $goHealthAvg ms/req" -ForegroundColor White

# Users
$goUsers = Measure-Command { 
    for ($i = 0; $i -lt $iterations; $i++) { 
        Invoke-RestMethod -Uri "http://localhost:8001/api/users" | Out-Null 
    } 
}
$goUsersAvg = [math]::Round($goUsers.TotalMilliseconds / $iterations, 2)
Write-Host "  Users paginated: $goUsersAvg ms/req  [2 queries]" -ForegroundColor White

# Products
$goProducts = Measure-Command { 
    for ($i = 0; $i -lt $iterations; $i++) { 
        Invoke-RestMethod -Uri "http://localhost:8001/api/products" | Out-Null 
    } 
}
$goProductsAvg = [math]::Round($goProducts.TotalMilliseconds / $iterations, 2)
Write-Host "  Products:        $goProductsAvg ms/req  [3 queries preload]" -ForegroundColor White

# Stats (HEAVY)
$goStats = Measure-Command { 
    for ($i = 0; $i -lt $iterations; $i++) { 
        Invoke-RestMethod -Uri "http://localhost:8001/api/stats" | Out-Null 
    } 
}
$goStatsAvg = [math]::Round($goStats.TotalMilliseconds / $iterations, 2)
Write-Host "  Stats HEAVY:     $goStatsAvg ms/req  [12+ queries aggregations]" -ForegroundColor Red

Write-Host ""

# ============ COMPARISON ============
Write-Host "==================================================================" -ForegroundColor Magenta
Write-Host "                        COMPARISON                               " -ForegroundColor Magenta
Write-Host "==================================================================" -ForegroundColor Magenta

$healthSpeedup = [math]::Round($phpHealthAvg / $goHealthAvg, 1)
$usersSpeedup = [math]::Round($phpUsersAvg / $goUsersAvg, 1)
$productsSpeedup = [math]::Round($phpProductsAvg / $goProductsAvg, 1)
$statsSpeedup = [math]::Round($phpStatsAvg / $goStatsAvg, 1)

Write-Host ""
Write-Host "  Endpoint         | PHP ms   | Go ms    | Go faster by" -ForegroundColor White
Write-Host "  -----------------+----------+----------+--------------" -ForegroundColor White
Write-Host "  Health Check     | $phpHealthAvg     | $goHealthAvg     | ${healthSpeedup}x" -ForegroundColor White
Write-Host "  Users paginated  | $phpUsersAvg     | $goUsersAvg     | ${usersSpeedup}x" -ForegroundColor White
Write-Host "  Products         | $phpProductsAvg     | $goProductsAvg     | ${productsSpeedup}x" -ForegroundColor White
Write-Host "  Stats HEAVY      | $phpStatsAvg   | $goStatsAvg    | ${statsSpeedup}x" -ForegroundColor Cyan
Write-Host ""
Write-Host "==================================================================" -ForegroundColor Magenta

Write-Host ""
Write-Host "Database: MySQL 8.0 with 500K+ records" -ForegroundColor DarkGray
Write-Host "  - 10,000 users" -ForegroundColor DarkGray
Write-Host "  - 50,000 products" -ForegroundColor DarkGray  
Write-Host "  - 100,000 orders" -ForegroundColor DarkGray
Write-Host "  - 300,000 order items" -ForegroundColor DarkGray
Write-Host ""
Write-Host "Stats endpoint runs 12+ queries:" -ForegroundColor DarkGray
Write-Host "  COUNT, SUM, AVG, GROUP BY, JOINs across all tables" -ForegroundColor DarkGray
Write-Host ""
Write-Host "Each result averaged over $iterations requests" -ForegroundColor DarkGray
Write-Host ""
