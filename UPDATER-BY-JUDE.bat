@echo off
setlocal enabledelayedexpansion

REM ############################################################################
REM #                      UPDATER BY JUDE
REM #                  AI LaunchKit Update Manager
REM #
REM #              Updates installer and services from GitHub
REM #              GitHub: https://github.com/judetelan/ai-launchkit
REM ############################################################################

title Updater by Jude - AI LaunchKit
color 0E

echo.
echo ================================================================================
echo                           UPDATER BY JUDE
echo ================================================================================
echo.

REM Check Git
where git >nul 2>nul
if %ERRORLEVEL% neq 0 (
    echo [ERROR] Git is not installed
    echo Please install Git from https://git-scm.com/
    pause
    exit /b 1
)

:MAIN_MENU
cls
echo.
echo ================================================================================
echo                      AI LAUNCHKIT UPDATER BY JUDE
echo ================================================================================
echo.
echo   [1] Check for Updates
echo   [2] Update Installer Only
echo   [3] Update Services Only
echo   [4] Full Update (Installer + Services)
echo   [5] Update Specific Service
echo   [6] Rollback to Previous Version
echo   [7] View Update History
echo   [8] Exit
echo.
echo ================================================================================
echo.
set /p choice="Select option [1-8]: "

if "%choice%"=="1" goto CHECK_UPDATES
if "%choice%"=="2" goto UPDATE_INSTALLER
if "%choice%"=="3" goto UPDATE_SERVICES
if "%choice%"=="4" goto FULL_UPDATE
if "%choice%"=="5" goto UPDATE_SPECIFIC
if "%choice%"=="6" goto ROLLBACK
if "%choice%"=="7" goto VIEW_HISTORY
if "%choice%"=="8" exit /b 0

goto MAIN_MENU

REM ############################################################################
REM # Check for Updates
REM ############################################################################

:CHECK_UPDATES
echo.
echo Checking for updates from GitHub...
echo.

REM Initialize repo if needed
if not exist .git (
    echo Initializing repository...
    git init
    git remote add origin https://github.com/judetelan/ai-launchkit.git
)

REM Fetch latest
git fetch origin main >nul 2>&1

REM Compare versions
for /f %%i in ('git rev-parse HEAD 2^>nul') do set LOCAL_VERSION=%%i
for /f %%i in ('git rev-parse origin/main 2^>nul') do set REMOTE_VERSION=%%i

echo Current Version: %LOCAL_VERSION:~0,10%
echo Latest Version:  %REMOTE_VERSION:~0,10%
echo.

if "%LOCAL_VERSION%"=="%REMOTE_VERSION%" (
    echo [OK] You have the latest version!
) else (
    echo [!] Updates available!
    echo.
    echo Changes:
    git log HEAD..origin/main --oneline
)

echo.
pause
goto MAIN_MENU

REM ############################################################################
REM # Update Installer
REM ############################################################################

:UPDATE_INSTALLER
echo.
echo Updating installer files...
echo.

REM Backup current installer
if exist ULTIMATE-INSTALLER-BY-JUDE.bat (
    echo Backing up current installer...
    copy ULTIMATE-INSTALLER-BY-JUDE.bat ULTIMATE-INSTALLER-BY-JUDE.backup.bat >nul
)

REM Pull latest installer
git fetch origin main >nul 2>&1
git checkout origin/main -- ULTIMATE-INSTALLER-BY-JUDE.bat 2>nul
git checkout origin/main -- UPDATER-BY-JUDE.bat 2>nul
git checkout origin/main -- UNINSTALLER-BY-JUDE.bat 2>nul

if %ERRORLEVEL%==0 (
    echo [OK] Installer updated successfully!
) else (
    echo Downloading installer from GitHub...
    powershell -Command "Invoke-WebRequest -Uri 'https://raw.githubusercontent.com/judetelan/ai-launchkit/main/ULTIMATE-INSTALLER-BY-JUDE.bat' -OutFile 'ULTIMATE-INSTALLER-BY-JUDE.bat'"
)

echo.
pause
goto MAIN_MENU

REM ############################################################################
REM # Update Services
REM ############################################################################

:UPDATE_SERVICES
echo.
echo Updating service configurations...
echo.

REM Check running services
echo Checking running services...
docker ps --format "table {{.Names}}" > running_services.tmp

echo.
echo The following services are currently running:
type running_services.tmp
del running_services.tmp

echo.
choice /c YN /n /m "Stop services for update? [Y/N]: "
if %errorlevel%==1 (
    echo Stopping services...
    docker compose down
    
    REM Stop Archon if running
    if exist archon (
        cd archon
        docker compose down
        cd ..
    )
)

REM Update Archon from GitHub
if exist archon (
    echo.
    echo Updating Archon from GitHub...
    cd archon
    
    REM Pull latest Archon server code
    git pull origin main
    
    REM Update Archon UI
    if exist archon-ui-main (
        cd archon-ui-main
        git pull origin main
        cd ..
    ) else (
        git clone https://github.com/coleam00/archon-ui.git archon-ui-main
    )
    
    REM Rebuild Archon images with latest code
    echo Rebuilding Archon with latest code...
    docker compose build --no-cache
    
    cd ..
    echo [OK] Archon updated to latest version!
)

REM Update docker images for other services
echo.
echo Updating Docker images...
docker compose pull

REM Update configurations
if exist docker-compose.yml (
    echo Backing up docker-compose.yml...
    copy docker-compose.yml docker-compose.backup.yml >nul
)

REM Pull latest compose files
git fetch origin main >nul 2>&1
git checkout origin/main -- docker-compose.yml 2>nul
git checkout origin/main -- .env.example 2>nul

echo.
choice /c YN /n /m "Restart services? [Y/N]: "
if %errorlevel%==1 (
    echo Starting services...
    docker compose up -d
    
    REM Restart Archon with new build
    if exist archon (
        cd archon
        docker compose up -d
        cd ..
    )
)

echo [OK] All services updated!
pause
goto MAIN_MENU

REM ############################################################################
REM # Full Update
REM ############################################################################

:FULL_UPDATE
echo.
echo Performing full update...
echo.

REM Backup everything
echo Creating backup...
if not exist backups mkdir backups
xcopy /E /I /Y *.bat backups\ >nul 2>&1
xcopy /E /I /Y *.yml backups\ >nul 2>&1
xcopy /E /I /Y .env backups\ >nul 2>&1

REM Pull everything
echo Updating from GitHub...
git pull origin main

if %ERRORLEVEL%==0 (
    echo [OK] Full update completed!
    
    REM Update Docker images
    echo.
    echo Updating Docker images...
    docker compose pull
    
    echo.
    echo ================================================================================
    echo                         UPDATE COMPLETE!
    echo ================================================================================
    echo.
    echo Please restart the installer to use the latest version.
) else (
    echo [ERROR] Update failed. Check your internet connection.
)

pause
goto MAIN_MENU

REM ############################################################################
REM # Update Specific Service
REM ############################################################################

:UPDATE_SPECIFIC
echo.
echo Enter service name to update (e.g., n8n, ollama, flowise, archon): 
set /p service_name=""

echo.
echo Updating %service_name%...

REM Special handling for Archon
if /i "%service_name%"=="archon" (
    if exist archon (
        echo Updating Archon from GitHub repositories...
        cd archon
        
        REM Stop Archon
        docker compose down
        
        REM Update server code
        echo Pulling latest Archon server...
        git pull origin main
        
        REM Update UI code
        if exist archon-ui-main (
            echo Pulling latest Archon UI...
            cd archon-ui-main
            git pull origin main
            cd ..
        )
        
        REM Rebuild with latest code
        echo Rebuilding Archon containers...
        docker compose build --no-cache
        
        REM Start updated Archon
        docker compose up -d
        
        cd ..
        echo [OK] Archon updated and restarted!
    ) else (
        echo [ERROR] Archon not installed. Run installer first.
    )
) else (
    REM Regular service update
    docker pull $(docker compose config | grep -A 5 "%service_name%:" | grep "image:" | cut -d: -f2-) 2>nul
    
    if !ERRORLEVEL!==0 (
        echo [OK] %service_name% updated!
        
        echo.
        choice /c YN /n /m "Restart %service_name%? [Y/N]: "
        if !errorlevel!==1 (
            docker compose restart %service_name%
        )
    ) else (
        echo [ERROR] Failed to update %service_name%
    )
)

pause
goto MAIN_MENU

REM ############################################################################
REM # Rollback
REM ############################################################################

:ROLLBACK
echo.
echo ================================================================================
echo                            ROLLBACK OPTIONS
echo ================================================================================
echo.

if exist backups (
    echo Available backups:
    dir /B backups\*.bat
    echo.
    
    choice /c YN /n /m "Restore from backup? [Y/N]: "
    if !errorlevel!==1 (
        echo Restoring from backup...
        xcopy /E /I /Y backups\*.bat . >nul 2>&1
        xcopy /E /I /Y backups\*.yml . >nul 2>&1
        echo [OK] Restored from backup!
    )
) else (
    echo No backups available.
    echo.
    echo You can manually rollback using Git:
    echo   git reset --hard HEAD~1
)

pause
goto MAIN_MENU

REM ############################################################################
REM # View History
REM ############################################################################

:VIEW_HISTORY
echo.
echo ================================================================================
echo                          UPDATE HISTORY
echo ================================================================================
echo.

if exist .git (
    git log --oneline -10
) else (
    echo No update history available.
)

echo.
pause
goto MAIN_MENU