@echo off
REM PHP Octane/Laravel vs Go Benchmark Script for Windows
REM Requires: curl (built into Windows 10+)

setlocal enabledelayedexpansion

SET PHP_PORT=8000
SET GO_PORT=8001
SET ITERATIONS=100

echo ===============================================
echo PHP Octane vs Go Benchmark
echo ===============================================
echo.

echo Testing PHP (Port %PHP_PORT%)...
echo -----------------------------------------

REM Health endpoint
echo [PHP] Health Check:
powershell -Command "Measure-Command { for($i=1; $i -le %ITERATIONS%; $i++) { curl -s http://localhost:%PHP_PORT%/api/health | Out-Null } } | Select-Object -ExpandProperty TotalMilliseconds"

REM Users endpoint
echo [PHP] Users List (paginated):
powershell -Command "Measure-Command { for($i=1; $i -le %ITERATIONS%; $i++) { curl -s http://localhost:%PHP_PORT%/api/users | Out-Null } } | Select-Object -ExpandProperty TotalMilliseconds"

REM Products endpoint
echo [PHP] Products List:
powershell -Command "Measure-Command { for($i=1; $i -le %ITERATIONS%; $i++) { curl -s http://localhost:%PHP_PORT%/api/products | Out-Null } } | Select-Object -ExpandProperty TotalMilliseconds"

REM Stats endpoint (heavy)
echo [PHP] Stats (Heavy Aggregations):
powershell -Command "Measure-Command { for($i=1; $i -le %ITERATIONS%; $i++) { curl -s http://localhost:%PHP_PORT%/api/stats | Out-Null } } | Select-Object -ExpandProperty TotalMilliseconds"

echo.
echo Testing Go (Port %GO_PORT%)...
echo -----------------------------------------

REM Health endpoint
echo [GO] Health Check:
powershell -Command "Measure-Command { for($i=1; $i -le %ITERATIONS%; $i++) { curl -s http://localhost:%GO_PORT%/api/health | Out-Null } } | Select-Object -ExpandProperty TotalMilliseconds"

REM Users endpoint
echo [GO] Users List (paginated):
powershell -Command "Measure-Command { for($i=1; $i -le %ITERATIONS%; $i++) { curl -s http://localhost:%GO_PORT%/api/users | Out-Null } } | Select-Object -ExpandProperty TotalMilliseconds"

REM Products endpoint
echo [GO] Products List:
powershell -Command "Measure-Command { for($i=1; $i -le %ITERATIONS%; $i++) { curl -s http://localhost:%GO_PORT%/api/products | Out-Null } } | Select-Object -ExpandProperty TotalMilliseconds"

REM Stats endpoint (heavy)
echo [GO] Stats (Heavy Aggregations):
powershell -Command "Measure-Command { for($i=1; $i -le %ITERATIONS%; $i++) { curl -s http://localhost:%GO_PORT%/api/stats | Out-Null } } | Select-Object -ExpandProperty TotalMilliseconds"

echo.
echo ===============================================
echo Benchmark Complete!
echo Times shown are total milliseconds for %ITERATIONS% requests
echo Divide by %ITERATIONS% for average per-request time
echo ===============================================
