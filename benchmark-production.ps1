# PHP vs Go PRODUCTION Benchmark
# ================================
# PHP: opcache + JIT enabled
# Go: compiled binary with -ldflags="-s -w"

Write-Host ""
Write-Host "==================================================================" -ForegroundColor Cyan
Write-Host "   PRODUCTION BENCHMARK: PHP vs Go" -ForegroundColor Cyan
Write-Host "==================================================================" -ForegroundColor Cyan
Write-Host ""
Write-Host "System Specs:" -ForegroundColor Gray
Write-Host "  OS: Windows 11 Pro (Build 26100)" -ForegroundColor Gray
Write-Host "  RAM: 16 GB" -ForegroundColor Gray
Write-Host "  PHP: 8.2.12 + OPcache + JIT" -ForegroundColor Gray
Write-Host "  Go: 1.25.5 (compiled binary)" -ForegroundColor Gray
Write-Host "  MySQL: 8.0 (XAMPP)" -ForegroundColor Gray
Write-Host "  Database: 500K+ records" -ForegroundColor Gray
Write-Host ""

$iterations = 10

# ============ PHP BENCHMARK ============
Write-Host "------------------------------------------------------------------" -ForegroundColor Yellow
Write-Host " PHP 8.2 + OPcache + JIT (Port 8000)" -ForegroundColor Yellow
Write-Host "------------------------------------------------------------------" -ForegroundColor Yellow

# Warm up
1..3 | ForEach-Object { Invoke-RestMethod -Uri "http://localhost:8000/api/health" | Out-Null }

# Health Check
$phpHealth = Measure-Command { 
    for ($i = 0; $i -lt $iterations; $i++) { 
        Invoke-RestMethod -Uri "http://localhost:8000/api/health" | Out-Null 
    } 
}
$phpHealthAvg = [math]::Round($phpHealth.TotalMilliseconds / $iterations, 2)
Write-Host "  Health Check:    $phpHealthAvg ms" -ForegroundColor White

# Users
$phpUsers = Measure-Command { 
    for ($i = 0; $i -lt $iterations; $i++) { 
        Invoke-RestMethod -Uri "http://localhost:8000/api/users" | Out-Null 
    } 
}
$phpUsersAvg = [math]::Round($phpUsers.TotalMilliseconds / $iterations, 2)
Write-Host "  Users paginated: $phpUsersAvg ms" -ForegroundColor White

# Products
$phpProducts = Measure-Command { 
    for ($i = 0; $i -lt $iterations; $i++) { 
        Invoke-RestMethod -Uri "http://localhost:8000/api/products" | Out-Null 
    } 
}
$phpProductsAvg = [math]::Round($phpProducts.TotalMilliseconds / $iterations, 2)
Write-Host "  Products:        $phpProductsAvg ms" -ForegroundColor White

# Stats (HEAVY)
$phpStats = Measure-Command { 
    for ($i = 0; $i -lt $iterations; $i++) { 
        Invoke-RestMethod -Uri "http://localhost:8000/api/stats" | Out-Null 
    } 
}
$phpStatsAvg = [math]::Round($phpStats.TotalMilliseconds / $iterations, 2)
Write-Host "  Stats HEAVY:     $phpStatsAvg ms" -ForegroundColor Red

Write-Host ""

# ============ GO BENCHMARK ============
Write-Host "------------------------------------------------------------------" -ForegroundColor Green
Write-Host " Go 1.25 Compiled Binary (Port 8002)" -ForegroundColor Green
Write-Host "------------------------------------------------------------------" -ForegroundColor Green

# Warm up
1..3 | ForEach-Object { Invoke-RestMethod -Uri "http://localhost:8002/api/health" | Out-Null }

# Health Check
$goHealth = Measure-Command { 
    for ($i = 0; $i -lt $iterations; $i++) { 
        Invoke-RestMethod -Uri "http://localhost:8002/api/health" | Out-Null 
    } 
}
$goHealthAvg = [math]::Round($goHealth.TotalMilliseconds / $iterations, 2)
Write-Host "  Health Check:    $goHealthAvg ms" -ForegroundColor White

# Users
$goUsers = Measure-Command { 
    for ($i = 0; $i -lt $iterations; $i++) { 
        Invoke-RestMethod -Uri "http://localhost:8002/api/users" | Out-Null 
    } 
}
$goUsersAvg = [math]::Round($goUsers.TotalMilliseconds / $iterations, 2)
Write-Host "  Users paginated: $goUsersAvg ms" -ForegroundColor White

# Products
$goProducts = Measure-Command { 
    for ($i = 0; $i -lt $iterations; $i++) { 
        Invoke-RestMethod -Uri "http://localhost:8002/api/products" | Out-Null 
    } 
}
$goProductsAvg = [math]::Round($goProducts.TotalMilliseconds / $iterations, 2)
Write-Host "  Products:        $goProductsAvg ms" -ForegroundColor White

# Stats (HEAVY)
$goStats = Measure-Command { 
    for ($i = 0; $i -lt $iterations; $i++) { 
        Invoke-RestMethod -Uri "http://localhost:8002/api/stats" | Out-Null 
    } 
}
$goStatsAvg = [math]::Round($goStats.TotalMilliseconds / $iterations, 2)
Write-Host "  Stats HEAVY:     $goStatsAvg ms" -ForegroundColor Red

Write-Host ""

# ============ COMPARISON ============
Write-Host "==================================================================" -ForegroundColor Magenta
Write-Host "                        RESULTS" -ForegroundColor Magenta
Write-Host "==================================================================" -ForegroundColor Magenta

$healthSpeedup = [math]::Round($phpHealthAvg / $goHealthAvg, 1)
$usersSpeedup = [math]::Round($phpUsersAvg / $goUsersAvg, 1)
$productsSpeedup = [math]::Round($phpProductsAvg / $goProductsAvg, 1)
$statsSpeedup = [math]::Round($phpStatsAvg / $goStatsAvg, 1)

Write-Host ""
Write-Host "  Endpoint         | PHP ms   | Go ms    | Difference" -ForegroundColor White
Write-Host "  -----------------+----------+----------+------------" -ForegroundColor White
Write-Host "  Health Check     | $phpHealthAvg     | $goHealthAvg     | Go ${healthSpeedup}x faster" -ForegroundColor White
Write-Host "  Users            | $phpUsersAvg     | $goUsersAvg     | Go ${usersSpeedup}x faster" -ForegroundColor White
Write-Host "  Products         | $phpProductsAvg     | $goProductsAvg     | Go ${productsSpeedup}x faster" -ForegroundColor White
Write-Host "  Stats HEAVY      | $phpStatsAvg   | $goStatsAvg    | Go ${statsSpeedup}x faster" -ForegroundColor Cyan
Write-Host ""
Write-Host "==================================================================" -ForegroundColor Magenta
Write-Host ""
Write-Host "PHP optimizations: OPcache enabled, JIT enabled" -ForegroundColor DarkGray
Write-Host "Go optimizations: Compiled binary with -ldflags='-s -w'" -ForegroundColor DarkGray
Write-Host "Both using same MySQL database with 500K+ records" -ForegroundColor DarkGray
Write-Host "Averaged over $iterations requests per endpoint" -ForegroundColor DarkGray
Write-Host ""
