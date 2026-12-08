@echo off
title LoL Arena Tracker - Restore saved progress
color 0b
cd /d "%~dp0.."

echo ==============================================================
echo    Restore saved champion progress (saved_data\arena_tracker.db)
echo ==============================================================
echo.

if not exist "saved_data\arena_tracker.db" (
    echo [ERROR] saved_data\arena_tracker.db was not found.
    pause
    exit /b 1
)

where docker >nul 2>nul
if %errorlevel% neq 0 (
    echo [ERROR] Docker is not installed. Get Docker Desktop from:
    echo https://www.docker.com/products/docker-desktop/
    pause
    exit /b 1
)

docker info >nul 2>nul
if %errorlevel% neq 0 (
    echo [ERROR] Docker Desktop is not running. Start it and run this file again.
    pause
    exit /b 1
)

echo This will REPLACE the progress currently stored in the app
echo with the copy in saved_data\arena_tracker.db.
choice /c YN /m "Continue"
if errorlevel 2 exit /b 0

set COMPOSE=docker compose
docker compose version >nul 2>nul
if %errorlevel% neq 0 set COMPOSE=docker-compose

echo.
echo [1/4] Building and starting the app (first time can take a few minutes)...
%COMPOSE% up -d --build
if %errorlevel% neq 0 (
    echo [ERROR] Failed to start the app. Check the errors above.
    pause
    exit /b 1
)

echo Waiting for the app to finish its first start (downloads champion portraits)...
set /a TRIES=0
:waitready
curl -s -o nul http://localhost:3000/api/champions >nul 2>nul
if %errorlevel% equ 0 goto ready
set /a TRIES+=1
if %TRIES% geq 90 (
    echo [WARN] App did not answer after 3 minutes. Continuing anyway.
    goto ready
)
timeout /t 2 /nobreak >nul
goto waitready
:ready

echo [2/4] Stopping the tracker container...
docker stop lol-arena-tracker >nul
if %errorlevel% neq 0 (
    echo [ERROR] Could not stop lol-arena-tracker.
    pause
    exit /b 1
)

echo [3/4] Copying saved progress into the app...
docker cp "saved_data\arena_tracker.db" lol-arena-tracker:/app/data/arena_tracker.db
if %errorlevel% neq 0 (
    echo [ERROR] Copy failed. Starting the app again without changes.
    docker start lol-arena-tracker >nul
    pause
    exit /b 1
)

echo [4/4] Starting the tracker again...
docker start lol-arena-tracker >nul
timeout /t 5 /nobreak >nul

echo.
echo [OK] Progress restored. Opening http://localhost:3000
start http://localhost:3000
pause
