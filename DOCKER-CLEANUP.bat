@echo off
setlocal enabledelayedexpansion

REM ############################################################################
REM #                    DOCKER CLEANUP BY JUDE
REM #              Complete Docker System Cleanup Tool
REM #
REM #            Removes ALL Docker data to free up space
REM ############################################################################

title Docker Cleanup by Jude
color 0E

echo.
echo ================================================================================
echo                      DOCKER CLEANUP BY JUDE
echo ================================================================================
echo.
echo   WARNING: This will remove ALL Docker data from your system!
echo.
echo ================================================================================
echo.

REM Check Docker
docker --version >nul 2>&1
if %ERRORLEVEL% neq 0 (
    echo [ERROR] Docker is not installed or not running
    pause
    exit /b 1
)

REM Show current usage
echo Current Docker Disk Usage:
echo --------------------------------------------------------------------------------
docker system df
echo --------------------------------------------------------------------------------
echo.

:MENU
echo.
echo ================================================================================
echo                         CLEANUP OPTIONS
echo ================================================================================
echo.
echo   [1] Quick Clean      - Remove unused data (safe)
echo   [2] Deep Clean       - Remove ALL images, volumes, networks
echo   [3] Nuclear Option   - REMOVE EVERYTHING (reset Docker completely)
echo   [4] Custom Clean     - Choose what to remove
echo   [5] Show Usage       - Check current disk usage
echo   [6] Exit
echo.
echo ================================================================================
echo.
set /p choice="Select option [1-6]: "

if "%choice%"=="1" goto QUICK_CLEAN
if "%choice%"=="2" goto DEEP_CLEAN
if "%choice%"=="3" goto NUCLEAR
if "%choice%"=="4" goto CUSTOM
if "%choice%"=="5" goto SHOW_USAGE
if "%choice%"=="6" exit /b 0

goto MENU

REM ############################################################################
REM # Quick Clean
REM ############################################################################

:QUICK_CLEAN
echo.
echo Starting Quick Clean...
echo.

echo [1/4] Removing stopped containers...
docker container prune -f

echo.
echo [2/4] Removing unused images...
docker image prune -a -f

echo.
echo [3/4] Removing unused volumes...
docker volume prune -f

echo.
echo [4/4] Removing unused networks...
docker network prune -f

echo.
echo Quick clean complete!
echo.
echo New Docker Disk Usage:
docker system df
echo.
pause
goto MENU

REM ############################################################################
REM # Deep Clean
REM ############################################################################

:DEEP_CLEAN
echo.
echo ================================================================================
echo                         DEEP CLEAN WARNING
echo ================================================================================
echo.
echo This will remove:
echo   - ALL Docker images (including ones in use)
echo   - ALL Docker volumes (all data will be lost)
echo   - ALL Docker networks
echo   - ALL Build cache
echo.
echo Type 'CLEAN' to proceed: 
set /p confirm=""

if /i not "%confirm%"=="CLEAN" (
    echo Cancelled
    goto MENU
)

echo.
echo Starting Deep Clean...
echo.

echo [1/7] Stopping all containers...
for /f "tokens=1" %%i in ('docker ps -q') do (
    docker stop %%i 2>nul
)

echo [2/7] Removing all containers...
for /f "tokens=1" %%i in ('docker ps -a -q') do (
    docker rm -f %%i 2>nul
)

echo [3/7] Removing all images...
for /f "tokens=3" %%i in ('docker images -q') do (
    docker rmi -f %%i 2>nul
)

echo [4/7] Removing all volumes...
for /f "tokens=2" %%i in ('docker volume ls -q') do (
    docker volume rm -f %%i 2>nul
)

echo [5/7] Removing all custom networks...
for /f "tokens=2" %%i in ('docker network ls -q') do (
    set "net=%%i"
    docker network inspect !net! --format "{{.Name}}" 2>nul | findstr /v "bridge host none" >nul
    if !errorlevel!==0 (
        docker network rm !net! 2>nul
    )
)

echo [6/7] Cleaning build cache...
docker builder prune -a -f

echo [7/7] Running system prune...
docker system prune -a --volumes -f

echo.
echo Deep clean complete!
echo.
echo New Docker Disk Usage:
docker system df
echo.
pause
goto MENU

REM ############################################################################
REM # Nuclear Option
REM ############################################################################

:NUCLEAR
cls
echo.
echo ================================================================================
echo                    NUCLEAR OPTION - FINAL WARNING
echo ================================================================================
echo.
echo This will COMPLETELY RESET Docker by removing:
echo.
echo   - ALL containers (running and stopped)
echo   - ALL images (including base images)
echo   - ALL volumes (all data permanently lost)
echo   - ALL networks (except default)
echo   - ALL build cache
echo   - ALL BuildKit data
echo   - ALL dangling data
echo.
echo This is equivalent to a fresh Docker installation!
echo.
echo ================================================================================
echo.
echo Type 'NUCLEAR' to proceed: 
set /p confirm=""

if /i not "%confirm%"=="NUCLEAR" (
    echo Cancelled
    pause
    goto MENU
)

echo.
echo Initiating Nuclear Cleanup...
echo.

echo [1/10] Force stopping all containers...
docker ps -q | docker stop 2>nul
docker ps -a -q | docker rm -f 2>nul

echo [2/10] Removing all images forcefully...
docker images -a -q | docker rmi -f 2>nul

echo [3/10] Removing all volumes forcefully...
docker volume ls -q | docker volume rm -f 2>nul

echo [4/10] Removing all networks...
for /f "tokens=1" %%i in ('docker network ls -q') do (
    docker network rm %%i 2>nul
)

echo [5/10] Cleaning builder cache...
docker builder prune --all --force

echo [6/10] Cleaning BuildKit cache...
docker buildx prune -a -f 2>nul

echo [7/10] System prune with all flags...
docker system prune --all --force --volumes

echo [8/10] Removing any remaining data...
docker container prune -f
docker image prune -a -f
docker volume prune -f
docker network prune -f

echo [9/10] Final aggressive cleanup...
echo Y | docker system df
docker system prune -a --volumes -f

echo [10/10] Verifying cleanup...
echo.
echo Final Docker Disk Usage:
docker system df
echo.

echo ================================================================================
echo                      NUCLEAR CLEANUP COMPLETE
echo ================================================================================
echo.
echo Docker has been completely reset!
echo All containers, images, volumes, and cache have been removed.
echo.
pause
goto MENU

REM ############################################################################
REM # Custom Clean
REM ############################################################################

:CUSTOM
cls
echo.
echo ================================================================================
echo                        CUSTOM CLEANUP
echo ================================================================================
echo.
echo   [1] Remove all images
echo   [2] Remove all volumes  
echo   [3] Remove all stopped containers
echo   [4] Remove build cache
echo   [5] Remove specific image
echo   [6] Remove dangling images only
echo   [7] Back to main menu
echo.
set /p custom="Select option [1-7]: "

if "%custom%"=="1" (
    echo Removing all images...
    docker rmi $(docker images -a -q) -f 2>nul
    echo Done!
)
if "%custom%"=="2" (
    echo Removing all volumes...
    docker volume rm $(docker volume ls -q) -f 2>nul
    echo Done!
)
if "%custom%"=="3" (
    echo Removing stopped containers...
    docker container prune -f
    echo Done!
)
if "%custom%"=="4" (
    echo Removing build cache...
    docker builder prune -a -f
    echo Done!
)
if "%custom%"=="5" (
    echo.
    docker images
    echo.
    set /p imgname="Enter image name or ID to remove: "
    docker rmi -f !imgname!
    echo Done!
)
if "%custom%"=="6" (
    echo Removing dangling images...
    docker image prune -f
    echo Done!
)
if "%custom%"=="7" goto MENU

pause
goto CUSTOM

REM ############################################################################
REM # Show Usage
REM ############################################################################

:SHOW_USAGE
cls
echo.
echo ================================================================================
echo                     CURRENT DOCKER DISK USAGE
echo ================================================================================
echo.
docker system df
echo.
echo --------------------------------------------------------------------------------
echo.
echo Detailed Image List:
docker images
echo.
echo --------------------------------------------------------------------------------
echo.
echo Volume List:
docker volume ls
echo.
echo --------------------------------------------------------------------------------
echo.
echo Network List:
docker network ls
echo.
pause
goto MENU