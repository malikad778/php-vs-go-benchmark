# PHP Laravel vs Slim vs Go Benchmark
# ===================================

Write-Host ""
Write-Host "==================================================================" -ForegroundColor Cyan
Write-Host "    Laravel vs Slim vs Go - 3-Way Performance Comparison" -ForegroundColor Cyan
Write-Host "==================================================================" -ForegroundColor Cyan
Write-Host ""

$iterations = 5

# ============ LARAVEL ============
Write-Host "Laravel (Port 8000)" -ForegroundColor Yellow
Write-Host "------------------------------------------------------------------" -ForegroundColor Yellow

# Warm up
Invoke-RestMethod -Uri "http://localhost:8000/api/health" | Out-Null

$laravelHealth = Measure-Command { 
    for ($i = 0; $i -lt $iterations; $i++) { 
        Invoke-RestMethod -Uri "http://localhost:8000/api/health" | Out-Null 
    } 
}
$laravelHealthAvg = [math]::Round($laravelHealth.TotalMilliseconds / $iterations, 2)
Write-Host "  Health:  $laravelHealthAvg ms" -ForegroundColor White

$laravelStats = Measure-Command { 
    for ($i = 0; $i -lt $iterations; $i++) { 
        Invoke-RestMethod -Uri "http://localhost:8000/api/stats" | Out-Null 
    } 
}
$laravelStatsAvg = [math]::Round($laravelStats.TotalMilliseconds / $iterations, 2)
Write-Host "  Stats:   $laravelStatsAvg ms" -ForegroundColor Red
Write-Host ""

# ============ SLIM ============
Write-Host "Slim 4 (Port 8003)" -ForegroundColor Magenta
Write-Host "------------------------------------------------------------------" -ForegroundColor Magenta

# Warm up
Invoke-RestMethod -Uri "http://localhost:8003/api/health" | Out-Null

$slimHealth = Measure-Command { 
    for ($i = 0; $i -lt $iterations; $i++) { 
        Invoke-RestMethod -Uri "http://localhost:8003/api/health" | Out-Null 
    } 
}
$slimHealthAvg = [math]::Round($slimHealth.TotalMilliseconds / $iterations, 2)
Write-Host "  Health:  $slimHealthAvg ms" -ForegroundColor White

$slimStats = Measure-Command { 
    for ($i = 0; $i -lt $iterations; $i++) { 
        Invoke-RestMethod -Uri "http://localhost:8003/api/stats" | Out-Null 
    } 
}
$slimStatsAvg = [math]::Round($slimStats.TotalMilliseconds / $iterations, 2)
Write-Host "  Stats:   $slimStatsAvg ms" -ForegroundColor Red
Write-Host ""

# ============ GO ============
Write-Host "Go Fiber (Port 8002)" -ForegroundColor Green
Write-Host "------------------------------------------------------------------" -ForegroundColor Green

# Warm up
Invoke-RestMethod -Uri "http://localhost:8002/api/health" | Out-Null

$goHealth = Measure-Command { 
    for ($i = 0; $i -lt $iterations; $i++) { 
        Invoke-RestMethod -Uri "http://localhost:8002/api/health" | Out-Null 
    } 
}
$goHealthAvg = [math]::Round($goHealth.TotalMilliseconds / $iterations, 2)
Write-Host "  Health:  $goHealthAvg ms" -ForegroundColor White

$goStats = Measure-Command { 
    for ($i = 0; $i -lt $iterations; $i++) { 
        Invoke-RestMethod -Uri "http://localhost:8002/api/stats" | Out-Null 
    } 
}
$goStatsAvg = [math]::Round($goStats.TotalMilliseconds / $iterations, 2)
Write-Host "  Stats:   $goStatsAvg ms" -ForegroundColor Red
Write-Host ""

# ============ COMPARISON ============
Write-Host "==================================================================" -ForegroundColor Cyan
Write-Host "                        RESULTS" -ForegroundColor Cyan
Write-Host "==================================================================" -ForegroundColor Cyan
Write-Host ""
Write-Host "  Endpoint  | Laravel    | Slim       | Go        " -ForegroundColor White
Write-Host "  ----------+------------+------------+-----------" -ForegroundColor White
Write-Host "  Health    | $laravelHealthAvg ms   | $slimHealthAvg ms   | $goHealthAvg ms" -ForegroundColor White
Write-Host "  Stats     | $laravelStatsAvg ms | $slimStatsAvg ms | $goStatsAvg ms" -ForegroundColor Yellow
Write-Host ""

$slimVsLaravel = [math]::Round($laravelStatsAvg / $slimStatsAvg, 1)
$goVsSlim = [math]::Round($slimStatsAvg / $goStatsAvg, 1)
$goVsLaravel = [math]::Round($laravelStatsAvg / $goStatsAvg, 1)

Write-Host "  Slim is ${slimVsLaravel}x faster than Laravel" -ForegroundColor Magenta
Write-Host "  Go is ${goVsSlim}x faster than Slim" -ForegroundColor Green
Write-Host "  Go is ${goVsLaravel}x faster than Laravel" -ForegroundColor Green
Write-Host ""
Write-Host "==================================================================" -ForegroundColor Cyan
