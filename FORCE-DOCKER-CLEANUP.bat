@echo off
setlocal enabledelayedexpansion

REM ############################################################################
REM #                 FORCE DOCKER CLEANUP BY JUDE
REM #           Aggressive Docker Cleanup for Windows/WSL2
REM #
REM #       Forces removal of all Docker data including WSL2 data
REM ############################################################################

title Force Docker Cleanup by Jude
color 0C

echo.
echo ================================================================================
echo                   FORCE DOCKER CLEANUP BY JUDE
echo ================================================================================
echo.
echo   CRITICAL WARNING: This will FORCE DELETE all Docker data!
echo   Including WSL2 virtual disk data if needed.
echo.
echo ================================================================================
echo.

REM Check if running as Administrator
net session >nul 2>&1
if %ERRORLEVEL% neq 0 (
    echo [WARNING] Not running as Administrator!
    echo Some operations may fail. Run as Administrator for best results.
    echo.
)

:MENU
echo.
echo What do you want to do?
echo.
echo   [1] Force Remove ALL Docker Data
echo   [2] Reset Docker Desktop Completely  
echo   [3] Shrink WSL2 Virtual Disk
echo   [4] Nuclear WSL2 Reset
echo   [5] Exit
echo.
set /p choice="Select [1-5]: "

if "%choice%"=="1" goto FORCE_REMOVE
if "%choice%"=="2" goto RESET_DOCKER
if "%choice%"=="3" goto SHRINK_WSL
if "%choice%"=="4" goto NUCLEAR_WSL
if "%choice%"=="5" exit /b 0
goto MENU

REM ############################################################################
REM # Force Remove All Docker Data
REM ############################################################################

:FORCE_REMOVE
echo.
echo ================================================================================
echo                    FORCING REMOVAL OF ALL DOCKER DATA
echo ================================================================================
echo.

echo Step 1: Stopping Docker Desktop...
taskkill /F /IM "Docker Desktop.exe" 2>nul
taskkill /F /IM com.docker.service 2>nul
taskkill /F /IM com.docker.backend.exe 2>nul
timeout /t 3 >nul

echo.
echo Step 2: Force removing all containers...
docker ps -aq 2>nul | docker rm -f 2>nul
for /f "tokens=1" %%i in ('docker ps -a -q 2^>nul') do (
    echo Forcing removal of container %%i
    docker rm -f %%i 2>nul
)

echo.
echo Step 3: Force removing ALL volumes with pattern matching...

REM Remove volumes with specific patterns
for %%p in (ai-launchkit ultimate-ai local-ai archon) do (
    echo Removing %%p volumes...
    for /f "tokens=1" %%v in ('docker volume ls -q 2^>nul ^| findstr "%%p"') do (
        echo   Removing volume: %%v
        docker volume rm -f %%v 2>nul
    )
)

REM Force remove ALL volumes one by one
echo.
echo Removing all remaining volumes individually...
for /f "tokens=1" %%v in ('docker volume ls -q 2^>nul') do (
    echo   Force removing: %%v
    docker volume rm -f %%v 2>nul
    
    REM If normal remove fails, try harder
    if !ERRORLEVEL! neq 0 (
        echo   Retrying with force...
        docker volume rm %%v --force 2>nul
    )
)

echo.
echo Step 4: Force removing all images...
docker images -q 2>nul | docker rmi -f 2>nul
for /f "tokens=3" %%i in ('docker images -a 2^>nul') do (
    if not "%%i"=="IMAGE" (
        echo   Removing image: %%i
        docker rmi -f %%i 2>nul
    )
)

echo.
echo Step 5: Removing all networks...
for /f "tokens=2" %%n in ('docker network ls --format "{{.Name}}" 2^>nul') do (
    if not "%%n"=="bridge" if not "%%n"=="host" if not "%%n"=="none" (
        echo   Removing network: %%n
        docker network rm %%n 2>nul
    )
)

echo.
echo Step 6: Pruning everything...
docker container prune -f 2>nul
docker image prune -a -f 2>nul
docker volume prune -f 2>nul
docker network prune -f 2>nul
docker builder prune -a -f 2>nul

echo.
echo Step 7: System-wide prune...
echo Y | docker system prune -a --volumes -f 2>nul

echo.
echo Step 8: Manual volume cleanup...
REM Try PowerShell command to remove volumes
powershell -Command "docker volume ls -q | ForEach-Object { docker volume rm -f $_ }" 2>nul

echo.
echo Checking remaining data...
docker system df
echo.

echo If volumes still exist, try Option 2 or 3.
pause
goto MENU

REM ############################################################################
REM # Reset Docker Desktop
REM ############################################################################

:RESET_DOCKER
echo.
echo ================================================================================
echo                     RESET DOCKER DESKTOP COMPLETELY
echo ================================================================================
echo.
echo This will reset Docker Desktop to factory defaults!
echo.
choice /c YN /n /m "Continue? [Y/N]: "
if %errorlevel%==2 goto MENU

echo.
echo Stopping Docker Desktop...
taskkill /F /IM "Docker Desktop.exe" 2>nul
net stop com.docker.service 2>nul
timeout /t 5 >nul

echo.
echo Cleaning Docker data directories...

REM Clean Windows Docker data
echo Cleaning Windows Docker directories...
rmdir /s /q "%LOCALAPPDATA%\Docker" 2>nul
rmdir /s /q "%APPDATA%\Docker" 2>nul
rmdir /s /q "%APPDATA%\Docker Desktop" 2>nul
rmdir /s /q "%PROGRAMDATA%\Docker" 2>nul
rmdir /s /q "%PROGRAMDATA%\DockerDesktop" 2>nul

echo.
echo Cleaning WSL2 Docker data...
wsl --terminate docker-desktop 2>nul
wsl --terminate docker-desktop-data 2>nul

echo.
echo You need to:
echo 1. Open Docker Desktop
echo 2. Go to Settings
echo 3. Click "Reset to factory defaults"
echo 4. Or uninstall and reinstall Docker Desktop
echo.
pause
goto MENU

REM ############################################################################
REM # Shrink WSL2 Disk
REM ############################################################################

:SHRINK_WSL
echo.
echo ================================================================================
echo                      SHRINK WSL2 VIRTUAL DISK
echo ================================================================================
echo.
echo This will compact the WSL2 virtual disk to reclaim space.
echo.

echo Step 1: Shutting down WSL2...
wsl --shutdown
timeout /t 5 >nul

echo.
echo Step 2: Locating Docker WSL2 disk...
set "WSL_DISK=%LOCALAPPDATA%\Docker\wsl\data\ext4.vhdx"
if exist "!WSL_DISK!" (
    echo Found Docker WSL disk at: !WSL_DISK!
    
    echo.
    echo Current size:
    for %%F in ("!WSL_DISK!") do echo   %%~zF bytes
    
    echo.
    echo Step 3: Optimizing virtual disk...
    echo This may take several minutes...
    
    REM Use diskpart to compact
    (
        echo select vdisk file="!WSL_DISK!"
        echo attach vdisk readonly
        echo compact vdisk
        echo detach vdisk
    ) > "%temp%\compact_vdisk.txt"
    
    diskpart /s "%temp%\compact_vdisk.txt" 2>nul
    del "%temp%\compact_vdisk.txt"
    
    echo.
    echo Optimization complete!
) else (
    echo Docker WSL disk not found at expected location.
    echo.
    echo Trying alternative location...
    set "ALT_DISK=%USERPROFILE%\AppData\Local\Docker\wsl\data\ext4.vhdx"
    if exist "!ALT_DISK!" (
        echo Found at: !ALT_DISK!
        
        (
            echo select vdisk file="!ALT_DISK!"
            echo attach vdisk readonly
            echo compact vdisk
            echo detach vdisk
        ) > "%temp%\compact_vdisk.txt"
        
        diskpart /s "%temp%\compact_vdisk.txt" 2>nul
        del "%temp%\compact_vdisk.txt"
    ) else (
        echo Could not find WSL2 disk file.
    )
)

echo.
echo Restarting Docker Desktop...
start "" "C:\Program Files\Docker\Docker\Docker Desktop.exe" 2>nul

pause
goto MENU

REM ############################################################################
REM # Nuclear WSL2 Reset
REM ############################################################################

:NUCLEAR_WSL
cls
echo.
echo ================================================================================
echo                    NUCLEAR WSL2 RESET - EXTREME WARNING
echo ================================================================================
echo.
echo This will COMPLETELY RESET WSL2 and Docker Desktop!
echo.
echo You will lose:
echo   - ALL Docker containers, images, volumes
echo   - ALL WSL2 distributions
echo   - ALL WSL2 data
echo.
echo Type 'DESTROY' to continue: 
set /p confirm=""

if /i not "%confirm%"=="DESTROY" (
    echo Cancelled
    pause
    goto MENU
)

echo.
echo Starting Nuclear WSL2 Reset...
echo.

echo Step 1: Stopping all services...
net stop com.docker.service 2>nul
taskkill /F /IM "Docker Desktop.exe" 2>nul
wsl --shutdown

echo.
echo Step 2: Unregistering Docker WSL distros...
wsl --unregister docker-desktop 2>nul
wsl --unregister docker-desktop-data 2>nul

echo.
echo Step 3: Removing all Docker data...
rmdir /s /q "%LOCALAPPDATA%\Docker" 2>nul
rmdir /s /q "%APPDATA%\Docker" 2>nul
rmdir /s /q "%APPDATA%\Docker Desktop" 2>nul
rmdir /s /q "%PROGRAMDATA%\Docker" 2>nul
rmdir /s /q "%PROGRAMDATA%\DockerDesktop" 2>nul

echo.
echo Step 4: Removing WSL data files...
del /f /q "%LOCALAPPDATA%\Docker\wsl\data\ext4.vhdx" 2>nul
del /f /q "%LOCALAPPDATA%\Docker\wsl\distro\ext4.vhdx" 2>nul

echo.
echo ================================================================================
echo                         NUCLEAR RESET COMPLETE
echo ================================================================================
echo.
echo Docker and WSL2 have been completely reset!
echo.
echo You need to:
echo 1. Restart your computer
echo 2. Open Docker Desktop (it will reinitialize)
echo 3. Docker will be completely clean
echo.
pause
exit /b 0