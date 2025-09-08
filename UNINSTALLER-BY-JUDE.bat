@echo off
setlocal enabledelayedexpansion

REM ############################################################################
REM #                      UNINSTALLER BY JUDE
REM #                  AI LaunchKit Removal Tool
REM #
REM #              Safely removes services and cleans up
REM #              GitHub: https://github.com/judetelan/ai-launchkit
REM ############################################################################

title Uninstaller by Jude - AI LaunchKit
color 0C

echo.
echo ================================================================================
echo                         UNINSTALLER BY JUDE
echo ================================================================================
echo.
echo   WARNING: This tool will remove AI LaunchKit services and data
echo.
echo ================================================================================
echo.

REM Check Docker
docker --version >nul 2>&1
if %ERRORLEVEL% neq 0 (
    echo [ERROR] Docker is not installed or not running
    echo.
    echo Manual cleanup required:
    echo - Delete the ai-launchkit-local folder
    echo - Remove any created volumes/networks manually
    pause
    exit /b 1
)

:MAIN_MENU
cls
echo.
echo ================================================================================
echo                    AI LAUNCHKIT UNINSTALLER BY JUDE
echo ================================================================================
echo.
echo   [1] Stop All Services        - Stop running containers
echo   [2] Remove Specific Service  - Remove one service
echo   [3] Remove All Services      - Remove all containers
echo   [4] Clean Docker Volumes     - Delete data volumes
echo   [5] Full Uninstall          - Complete removal
echo   [6] Emergency Cleanup       - Force remove everything
echo   [7] Create Backup           - Backup before removal
echo   [8] Exit
echo.
echo ================================================================================
echo.
set /p choice="Select option [1-8]: "

if "%choice%"=="1" goto STOP_ALL
if "%choice%"=="2" goto REMOVE_SPECIFIC
if "%choice%"=="3" goto REMOVE_ALL
if "%choice%"=="4" goto CLEAN_VOLUMES
if "%choice%"=="5" goto FULL_UNINSTALL
if "%choice%"=="6" goto EMERGENCY_CLEANUP
if "%choice%"=="7" goto CREATE_BACKUP
if "%choice%"=="8" exit /b 0

goto MAIN_MENU

REM ############################################################################
REM # Stop All Services
REM ############################################################################

:STOP_ALL
echo.
echo Stopping all AI LaunchKit services...
echo.

docker compose down 2>nul
if %ERRORLEVEL%==0 (
    echo [OK] All services stopped
) else (
    echo No docker-compose.yml found, checking for running containers...
    echo.
    
    REM List all potential containers
    echo Checking for containers...
    docker ps -a --format "table {{.Names}}\t{{.Status}}"
    
    echo.
    REM Stop containers with various prefixes
    for %%p in (ultimate-ai local-ai ai-launchkit archon) do (
        for /f "tokens=1" %%i in ('docker ps -a --filter "name=%%p" --format "{{.Names}}"') do (
            echo Stopping %%i...
            docker stop %%i >nul 2>&1
        )
    )
    echo [OK] Containers stopped
)

pause
goto MAIN_MENU

REM ############################################################################
REM # Remove Specific Service
REM ############################################################################

:REMOVE_SPECIFIC
echo.
echo Current services:
echo.
docker ps -a --format "table {{.Names}}\t{{.Status}}\t{{.Image}}"
echo.
echo Enter service name to remove (e.g., ultimate-ai-n8n): 
set /p service_name=""

echo.
echo Removing %service_name%...

REM Stop and remove container
docker stop %service_name% >nul 2>&1
docker rm %service_name% >nul 2>&1

if %ERRORLEVEL%==0 (
    echo [OK] %service_name% removed
    
    echo.
    choice /c YN /n /m "Remove associated volume? [Y/N]: "
    if !errorlevel!==1 (
        docker volume rm %service_name%_data >nul 2>&1
        echo [OK] Volume removed
    )
) else (
    echo [ERROR] Failed to remove %service_name%
)

pause
goto MAIN_MENU

REM ############################################################################
REM # Remove All Services
REM ############################################################################

:REMOVE_ALL
echo.
echo ================================================================================
echo                         REMOVE ALL SERVICES
echo ================================================================================
echo.
echo This will remove all AI LaunchKit containers (data volumes will be kept)
echo.
choice /c YN /n /m "Continue? [Y/N]: "
if %errorlevel%==2 goto MAIN_MENU

echo.
echo Removing all services...

REM Use docker-compose if available
if exist docker-compose.yml (
    docker compose down --remove-orphans
) 

REM Remove containers with all possible prefixes
echo Removing containers...
for %%p in (ultimate-ai local-ai ai-launchkit archon) do (
    echo Checking for %%p containers...
    for /f "tokens=1" %%i in ('docker ps -a --filter "name=%%p" --format "{{.Names}}"') do (
        echo Removing %%i...
        docker stop %%i >nul 2>&1
        docker rm %%i >nul 2>&1
    )
)

REM Remove Archon containers if directory exists
if exist archon (
    echo Removing Archon containers...
    cd archon
    docker compose down 2>nul
    cd ..
)

echo [OK] All services removed
pause
goto MAIN_MENU

REM ############################################################################
REM # Clean Volumes
REM ############################################################################

:CLEAN_VOLUMES
echo.
echo ================================================================================
echo                         CLEAN DOCKER VOLUMES
echo ================================================================================
echo.
echo WARNING: This will DELETE ALL DATA stored in Docker volumes!
echo.
echo Current volumes:
docker volume ls
echo.
echo Type 'DELETE' to confirm: 
set /p confirm=""

if /i "%confirm%"=="DELETE" (
    echo.
    echo Removing volumes...
    
    REM Remove volumes with various prefixes
    for %%p in (ultimate-ai local-ai ai-launchkit archon) do (
        echo Removing %%p volumes...
        for /f "tokens=2" %%i in ('docker volume ls --filter "name=%%p" --format "{{.Name}}"') do (
            echo Removing volume %%i...
            docker volume rm %%i >nul 2>&1
        )
    )
    
    REM Also remove volumes with underscore pattern
    for /f "tokens=2" %%i in ('docker volume ls --format "{{.Name}}" ^| findstr /i "launchkit"') do (
        echo Removing volume %%i...
        docker volume rm %%i >nul 2>&1
    )
    
    echo [OK] Volumes removed
) else (
    echo Cancelled
)

pause
goto MAIN_MENU

REM ############################################################################
REM # Full Uninstall
REM ############################################################################

:FULL_UNINSTALL
cls
echo.
echo ================================================================================
echo                      FULL UNINSTALL - FINAL WARNING
echo ================================================================================
echo.
echo This will:
echo   - Stop and remove ALL containers
echo   - Delete ALL data volumes
echo   - Remove ALL configuration files
echo   - Clean up Docker networks
echo   - Delete local directories
echo.
echo THIS ACTION CANNOT BE UNDONE!
echo.
echo ================================================================================
echo.
echo Type 'UNINSTALL' to proceed: 
set /p confirm=""

if /i not "%confirm%"=="UNINSTALL" (
    echo Uninstall cancelled
    pause
    goto MAIN_MENU
)

echo.
echo Starting full uninstall...
echo.

REM 1. Stop everything
echo [1/6] Stopping services...
docker compose down -v --remove-orphans 2>nul

REM Stop all containers with various prefixes
for %%p in (ultimate-ai local-ai ai-launchkit archon) do (
    for /f "tokens=1" %%i in ('docker ps -a --filter "name=%%p" --format "{{.Names}}"') do (
        docker stop %%i >nul 2>&1
        docker rm %%i >nul 2>&1
    )
)

REM 2. Remove Archon
echo [2/6] Removing Archon...
if exist archon (
    cd archon
    docker compose down -v 2>nul
    cd ..
    rmdir /s /q archon 2>nul
)

REM 3. Remove ALL volumes
echo [3/6] Removing volumes...

REM Get all volumes and remove them
for /f "tokens=2" %%i in ('docker volume ls --format "{{.Name}}"') do (
    echo Removing volume %%i...
    docker volume rm %%i >nul 2>&1
)

REM 4. Remove networks
echo [4/6] Removing networks...
docker network rm ultimate-ai-network 2>nul
docker network rm local-ai-network 2>nul
docker network rm archon-network 2>nul
docker network rm ai-launchkit-network 2>nul

REM 5. Remove configuration files
echo [5/6] Removing configuration files...
if exist docker-compose.yml del /f docker-compose.yml
if exist docker-compose.backup.yml del /f docker-compose.backup.yml
if exist .env del /f .env
if exist .env.backup del /f .env.backup
if exist services.json del /f services.json
if exist CREDENTIALS.txt del /f CREDENTIALS.txt

REM 6. Remove directories
echo [6/6] Removing directories...
if exist data rmdir /s /q data
if exist logs rmdir /s /q logs
if exist backups rmdir /s /q backups
if exist .git rmdir /s /q .git

echo.
echo ================================================================================
echo                        UNINSTALL COMPLETE
echo ================================================================================
echo.
echo AI LaunchKit has been completely removed from your system.
echo.
echo You can reinstall anytime by running: ULTIMATE-INSTALLER-BY-JUDE.bat
echo.
pause
exit /b 0

REM ############################################################################
REM # Emergency Cleanup
REM ############################################################################

:EMERGENCY_CLEANUP
echo.
echo ================================================================================
echo                        EMERGENCY CLEANUP
echo ================================================================================
echo.
echo This will forcefully remove everything related to AI LaunchKit
echo.
choice /c YN /n /m "Continue? [Y/N]: "
if %errorlevel%==2 goto MAIN_MENU

echo.
echo Force removing all containers...

REM Force remove all containers
for /f "tokens=1" %%i in ('docker ps -a -q') do (
    docker rm -f %%i 2>nul
)

echo Force removing all volumes...

REM Force remove all volumes
for /f "tokens=2" %%i in ('docker volume ls --format "{{.Name}}"') do (
    docker volume rm -f %%i 2>nul
)

echo Force removing networks...
docker network rm -f ultimate-ai-network 2>nul
docker network rm -f local-ai-network 2>nul
docker network rm -f archon-network 2>nul
docker network rm -f ai-launchkit-network 2>nul

echo Cleaning up files...
del /f /q *.yml 2>nul
del /f /q .env* 2>nul
del /f /q CREDENTIALS.txt 2>nul
rmdir /s /q archon 2>nul
rmdir /s /q data 2>nul
rmdir /s /q logs 2>nul

echo.
echo [OK] Emergency cleanup complete
pause
goto MAIN_MENU

REM ############################################################################
REM # Create Backup
REM ############################################################################

:CREATE_BACKUP
echo.
echo Creating backup before uninstall...
echo.

set "backup_dir=backup_%date:~-4%%date:~4,2%%date:~7,2%_%time:~0,2%%time:~3,2%"
set "backup_dir=!backup_dir: =0!"
mkdir "!backup_dir!" 2>nul

echo Backing up configuration files...
if exist docker-compose.yml copy docker-compose.yml "!backup_dir!\" >nul
if exist .env copy .env "!backup_dir!\" >nul
if exist services.json copy services.json "!backup_dir!\" >nul
if exist CREDENTIALS.txt copy CREDENTIALS.txt "!backup_dir!\" >nul

echo Exporting container list...
docker ps -a --format "{{.Names}},{{.Image}},{{.Status}}" > "!backup_dir!\containers.csv"

echo Listing volumes...
docker volume ls --format "{{.Name}}" > "!backup_dir!\volumes.txt"

echo Listing networks...
docker network ls --format "{{.Name}}" > "!backup_dir!\networks.txt"

echo.
echo [OK] Backup created in: !backup_dir!
echo.
echo You can restore from this backup later if needed.
pause
goto MAIN_MENU