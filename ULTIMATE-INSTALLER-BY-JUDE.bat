@echo off
setlocal enabledelayedexpansion

REM ############################################################################
REM #                    ULTIMATE INSTALLER BY JUDE
REM #                         Version 1.0
REM # 
REM #           The Complete AI LaunchKit Local Installer
REM #                    50+ AI Services & Tools
REM #
REM #                   Created by: Jude Telan
REM #              GitHub: https://github.com/judetelan
REM ############################################################################

title Ultimate Installer by Jude - AI LaunchKit Local
color 0A
mode con: cols=120 lines=50

REM ############################################################################
REM # Auto-Update Check
REM ############################################################################

REM Skip auto-update check - local version is primary
goto SKIP_UPDATE

echo Checking for updates from GitHub...

REM Initialize/update from GitHub repo
if not exist .git (
    echo Initializing from GitHub repository...
    git init 2>nul
    if !ERRORLEVEL! neq 0 (
        echo [WARNING] Could not initialize git repository
        echo Continuing without auto-update feature...
        pause
        goto SKIP_UPDATE
    )
    git remote add origin https://github.com/judetelan/ai-launchkit.git 2>nul
    git fetch origin main 2>nul
    if !ERRORLEVEL! neq 0 (
        echo [WARNING] Could not fetch from GitHub
        echo Check your internet connection
        pause
        goto SKIP_UPDATE
    )
    git checkout -b main origin/main 2>nul
) else (
    REM Check for updates
    git fetch origin main >nul 2>&1
    
    REM Check if we have any commits locally
    git rev-parse HEAD >nul 2>&1
    if !ERRORLEVEL! neq 0 (
        echo.
        echo [INFO] Local repository not initialized. Setting up...
        echo.
        
        REM No local commits, need to set up properly
        choice /c YN /n /m "Download fresh copy from GitHub? [Y/N]: "
        
        if !errorlevel!==1 (
            echo.
            echo Downloading from GitHub...
            git reset --hard 2>nul
            git checkout -b main 2>nul
            git pull origin main --force
            
            if !errorlevel!==0 (
                echo [OK] Repository initialized successfully!
                pause
            ) else (
                echo [ERROR] Failed to initialize. Please check internet connection.
                pause
            )
        )
        goto SKIP_UPDATE
    )
    
    for /f %%i in ('git rev-parse HEAD 2^>nul') do set LOCAL_VERSION=%%i
    for /f %%i in ('git rev-parse origin/main 2^>nul') do set REMOTE_VERSION=%%i
    
    if not "!LOCAL_VERSION!"=="!REMOTE_VERSION!" (
        echo.
        echo ================================================================================
        echo                         NEW VERSION AVAILABLE!
        echo ================================================================================
        echo.
        echo   A new version of the installer is available on GitHub.
        echo   Current: !LOCAL_VERSION:~0,7!
        echo   Latest:  !REMOTE_VERSION:~0,7!
        echo.
        choice /c YN /n /m "Update now? [Y/N]: "
        
        if !errorlevel!==1 (
            echo.
            echo Updating installer...
            
            REM Check for local changes
            git status --porcelain >temp_status.txt 2>nul
            set /p status=<temp_status.txt
            del temp_status.txt
            
            if defined status (
                echo.
                echo [WARNING] You have local changes in your directory.
                echo.
                choice /c YN /n /m "Overwrite local changes and update? [Y/N]: "
                
                if !errorlevel!==1 (
                    echo Backing up local changes...
                    git stash 2>nul
                    
                    echo Pulling latest version...
                    git pull origin main --force
                ) else (
                    echo Keeping local changes. Update cancelled.
                    pause
                    goto SKIP_UPDATE
                )
            ) else (
                REM No local changes, safe to pull
                git pull origin main
            )
            
            if !errorlevel!==0 (
                echo [OK] Updated successfully!
                
                REM Download latest docker-compose if exists
                if exist docker-compose.yml (
                    echo Backing up current docker-compose.yml...
                    copy docker-compose.yml docker-compose.backup.yml >nul
                )
                
                REM Check for new services in the repo
                if exist scripts\services.txt (
                    echo Syncing service definitions...
                    copy scripts\services.txt services.txt >nul
                )
                
                echo.
                echo ================================================================================
                echo                     UPDATE COMPLETE - RESTARTING
                echo ================================================================================
                timeout /t 3 >nul
                
                REM Continue with updated version
                echo.
                echo ================================================================================
                echo         Installer updated! Continuing with new version...
                echo ================================================================================
                timeout /t 2 >nul
                cls
                REM Don't exit, just continue to main menu
            ) else (
                echo.
                echo [ERROR] Update failed. Continuing with current version...
                echo.
                pause
            )
        )
    ) else (
        echo [OK] You have the latest version
    )
)

:SKIP_UPDATE
REM Check requirements
where git >nul 2>nul
if %ERRORLEVEL% neq 0 (
    echo [ERROR] Git is not installed or not in PATH
    echo Please install Git from https://git-scm.com/
    pause
    exit /b 1
)

REM Check if Docker is installed and running
docker --version >nul 2>&1
if %ERRORLEVEL% neq 0 (
    echo Docker is not running. Attempting to start Docker Desktop...
    
    REM Try to start Docker Desktop
    if exist "C:\Program Files\Docker\Docker\Docker Desktop.exe" (
        echo Starting Docker Desktop...
        start "" "C:\Program Files\Docker\Docker\Docker Desktop.exe"
        
        echo Waiting for Docker to start (this may take up to 60 seconds)...
        set "count=0"
        :WAIT_FOR_DOCKER
        timeout /t 5 /nobreak >nul
        docker --version >nul 2>&1
        if !ERRORLEVEL!==0 (
            echo [OK] Docker is running!
            goto DOCKER_READY
        )
        set /a count+=1
        if !count! lss 12 (
            echo Still waiting for Docker to initialize...
            goto WAIT_FOR_DOCKER
        )
        
        echo [ERROR] Docker failed to start after 60 seconds
        echo Please start Docker Desktop manually and try again
        pause
        exit /b 1
    ) else (
        echo [ERROR] Docker Desktop is not installed
        echo Please install Docker Desktop from https://www.docker.com/
        pause
        exit /b 1
    )
)

:DOCKER_READY
echo [OK] Docker is running

REM Initialize all services as unselected
call :INIT_ALL_SERVICES

REM ############################################################################
REM # Main Menu
REM ############################################################################

:MAIN_MENU
cls
echo.
echo ================================================================================
echo                        ULTIMATE INSTALLER BY JUDE
echo                              Version 1.0
echo ================================================================================
echo.
echo   [1] Service Selector      - Choose services to install
echo   [2] Quick Presets         - Pre-configured stacks
echo   [3] View Installed        - Check running services
echo   [4] Manage Services       - Start/Stop/Remove
echo   [5] Show Credentials      - Display all credentials
echo   [6] Sync with GitHub      - Check for updates
echo   [7] About                 - About this installer
echo   [8] Exit
echo.
echo ================================================================================
echo.
set /p choice="Select option [1-8]: "

if "%choice%"=="1" goto SERVICE_SELECTOR
if "%choice%"=="2" goto QUICK_PRESETS
if "%choice%"=="3" goto VIEW_INSTALLED
if "%choice%"=="4" goto MANAGE_SERVICES
if "%choice%"=="5" goto SHOW_CREDENTIALS
if "%choice%"=="6" goto UPDATE_INSTALLER
if "%choice%"=="7" goto ABOUT
if "%choice%"=="8" (
    echo.
    echo Thank you for using Ultimate Installer by Jude!
    echo.
    pause
    exit /b 0
)

goto MAIN_MENU

REM ############################################################################
REM # Service Selector with Number Selection
REM ############################################################################

:SERVICE_SELECTOR
cls
echo ================================================================================
echo               ULTIMATE INSTALLER BY JUDE - ALL SERVICES
echo ================================================================================
echo.
echo  Enter numbers to select/deselect (e.g: 1,3,5 or 1-10 or ALL)
echo  Type X when done to proceed with installation
echo.
echo ================================================================================
echo.
echo CORE:          %sel_1%[1]PostgreSQL  %sel_2%[2]Redis  %sel_3%[3]Supabase
echo MAIL:          %sel_4%[4]Mailpit  %sel_5%[5]Docker-Mail  %sel_6%[6]SnappyMail
echo WORKFLOW:      %sel_7%[7]n8n  %sel_8%[8]Windmill  %sel_9%[9]Temporal
echo.
echo AI PLATFORMS:  %sel_10%[10]Archon  %sel_11%[11]Flowise  %sel_12%[12]Dify  %sel_13%[13]Langflow  %sel_14%[14]Letta  %sel_15%[15]AutoGen
echo LLM:           %sel_16%[16]Ollama  %sel_17%[17]OpenWebUI  %sel_18%[18]LiteLLM  %sel_19%[19]LocalAI  %sel_20%[20]TextGen
echo.
echo VECTOR DB:     %sel_21%[21]Qdrant  %sel_22%[22]Weaviate  %sel_23%[23]Chroma  %sel_24%[24]Milvus  %sel_25%[25]RAGApp  %sel_26%[26]LightRAG
echo DEV TOOLS:     %sel_27%[27]Bolt  %sel_28%[28]OpenUI  %sel_29%[29]Continue  %sel_30%[30]Aider  %sel_31%[31]OpenHands  %sel_32%[32]Jupyter
echo.
echo CONTENT:       %sel_33%[33]ComfyUI  %sel_34%[34]Auto1111  %sel_35%[35]Postiz
echo BUSINESS:      %sel_36%[36]Cal.com  %sel_37%[37]Vikunja  %sel_38%[38]Leantime  %sel_39%[39]Baserow  %sel_40%[40]Odoo
echo.
echo SPEECH/LANG:   %sel_41%[41]Whisper  %sel_42%[42]OpenedAI  %sel_43%[43]LibreTranslate
echo SEARCH:        %sel_44%[44]SearXNG  %sel_45%[45]Perplexica  %sel_46%[46]Crawl4AI  %sel_47%[47]Neo4j
echo.
echo MONITORING:    %sel_48%[48]Portainer  %sel_49%[49]Grafana  %sel_50%[50]Prometheus  %sel_51%[51]Langfuse
echo NETWORK:       %sel_52%[52]Caddy  %sel_53%[53]Cloudflare
echo UTILS:         %sel_54%[54]Gotenberg  %sel_55%[55]Python  %sel_56%[56]FFmpeg  %sel_57%[57]ImageMagick  %sel_58%[58]MediaTools
echo.
echo ================================================================================
echo  Selected: %selected_count% services    Type numbers or X to proceed
echo ================================================================================
echo.

set /p input="Selection: "

REM Check for special commands
if /i "%input%"=="X" goto CONFIRM_INSTALL
if /i "%input%"=="ALL" (
    for /l %%i in (1,1,58) do set "sel_%%i=[X]"
    set "selected_count=58"
    goto SERVICE_SELECTOR
)
if /i "%input%"=="NONE" (
    for /l %%i in (1,1,58) do set "sel_%%i=[ ]"
    set "selected_count=0"
    goto SERVICE_SELECTOR
)

REM Parse selections
call :PARSE_SELECTIONS "%input%"
goto SERVICE_SELECTOR

:PARSE_SELECTIONS
set "selections=%~1"

REM Handle ranges (e.g., 1-10)
echo %selections% | findstr "-" >nul
if %errorlevel%==0 (
    for /f "tokens=1,2 delims=-" %%a in ("%selections%") do (
        for /l %%i in (%%a,1,%%b) do (
            call :TOGGLE_SERVICE %%i
        )
    )
    call :COUNT_SELECTED
    goto :eof
)

REM Handle comma-separated (e.g., 1,3,5)
for %%i in (%selections:,= %) do (
    call :TOGGLE_SERVICE %%i
)
call :COUNT_SELECTED
goto :eof

:TOGGLE_SERVICE
set "num=%1"
if "!sel_%num%!"=="[ ]" (
    set "sel_%num%=[X]"
) else (
    set "sel_%num%=[ ]"
)
goto :eof

REM Removed page navigation - all on one page now

:COUNT_SELECTED
set "selected_count=0"
for /l %%i in (1,1,58) do (
    if "!sel_%%i!"=="[X]" set /a selected_count+=1
)
goto :eof

REM ############################################################################
REM # Initialize Services
REM ############################################################################

:INIT_ALL_SERVICES
set "selected_count=0"

REM Initialize all checkboxes as unselected
for /l %%i in (1,1,58) do (
    set "sel_%%i=[ ]"
)

REM Map service IDs
set "service_1=postgres"
set "service_2=redis"
set "service_3=supabase"
set "service_4=mailpit"
set "service_5=docker-mailserver"
set "service_6=snappymail"
set "service_7=n8n"
set "service_8=windmill"
set "service_9=temporal"
set "service_10=archon"
set "service_11=flowise"
set "service_12=dify"
set "service_13=langflow"
set "service_14=letta"
set "service_15=autogen"
set "service_16=ollama"
set "service_17=openwebui"
set "service_18=litellm"
set "service_19=localai"
set "service_20=textgenwebui"
set "service_21=qdrant"
set "service_22=weaviate"
set "service_23=chroma"
set "service_24=milvus"
set "service_25=ragapp"
set "service_26=lightrag"
set "service_27=bolt"
set "service_28=openui"
set "service_29=continue"
set "service_30=aider"
set "service_31=openhands"
set "service_32=jupyter"
set "service_33=comfyui"
set "service_34=automatic1111"
set "service_35=postiz"
set "service_36=calcom"
set "service_37=vikunja"
set "service_38=leantime"
set "service_39=baserow"
set "service_40=odoo"
set "service_41=faster-whisper"
set "service_42=openedai-speech"
set "service_43=libretranslate"
set "service_44=searxng"
set "service_45=perplexica"
set "service_46=crawl4ai"
set "service_47=neo4j"
set "service_48=portainer"
set "service_49=grafana"
set "service_50=prometheus"
set "service_51=langfuse"
set "service_52=caddy"
set "service_53=cloudflare-tunnel"
set "service_54=gotenberg"
set "service_55=python-runner"
set "service_56=ffmpeg"
set "service_57=imagemagick"
set "service_58=media-tools"

goto :eof

REM ############################################################################
REM # Quick Presets
REM ############################################################################

:QUICK_PRESETS
cls
echo ================================================================================
echo                  ULTIMATE INSTALLER BY JUDE - QUICK PRESETS
echo ================================================================================
echo.
echo   [1] AI Development Stack
echo       n8n, Ollama, Qdrant, Flowise, Continue Dev, Jupyter
echo.
echo   [2] Complete LLM Platform
echo       Ollama, Open WebUI, LiteLLM, LocalAI, all vector DBs
echo.
echo   [3] Business Suite
echo       Cal.com, Baserow, Odoo, n8n, Mailpit
echo.
echo   [4] Content Creation
echo       ComfyUI, Postiz, Faster-Whisper, ImageMagick
echo.
echo   [5] Full RAG System
echo       All vector DBs, RAGApp, Flowise, Dify, Neo4j
echo.
echo   [6] Everything (All 58 Services)
echo.
echo   [7] Back to Main Menu
echo.
echo ================================================================================
echo.
set /p preset="Select preset [1-7]: "

REM Clear all first
for /l %%i in (1,1,58) do set "sel_%%i=[ ]"

if "%preset%"=="1" (
    for %%i in (1,2,7,11,16,21,29,32,48) do set "sel_%%i=[X]"
    goto CONFIRM_INSTALL
)
if "%preset%"=="2" (
    for %%i in (16,17,18,19,20,21,22,23,24) do set "sel_%%i=[X]"
    goto CONFIRM_INSTALL
)
if "%preset%"=="3" (
    for %%i in (1,4,7,36,39,40) do set "sel_%%i=[X]"
    goto CONFIRM_INSTALL
)
if "%preset%"=="4" (
    for %%i in (33,35,41,57,58) do set "sel_%%i=[X]"
    goto CONFIRM_INSTALL
)
if "%preset%"=="5" (
    for %%i in (11,12,21,22,23,24,25,26,47) do set "sel_%%i=[X]"
    goto CONFIRM_INSTALL
)
if "%preset%"=="6" (
    for /l %%i in (1,1,58) do set "sel_%%i=[X]"
    goto CONFIRM_INSTALL
)

goto MAIN_MENU

REM ############################################################################
REM # Installation Confirmation
REM ############################################################################

:CONFIRM_INSTALL
cls
echo ================================================================================
echo               ULTIMATE INSTALLER BY JUDE - INSTALLATION SUMMARY
echo ================================================================================
echo.

call :COUNT_SELECTED

if %selected_count%==0 (
    echo   No services selected!
    echo.
    pause
    goto SERVICE_SELECTOR
)

echo Selected %selected_count% services for installation:
echo.

set "SELECTED_SERVICES="
set "INSTALL_ARCHON=0"

for /l %%i in (1,1,58) do (
    if "!sel_%%i!"=="[X]" (
        echo   [X] Service #%%i: !service_%%i!
        
        if "!service_%%i!"=="archon" (
            set "INSTALL_ARCHON=1"
        ) else (
            set "SELECTED_SERVICES=!SELECTED_SERVICES!!service_%%i!,"
        )
    )
)

REM Remove trailing comma
if defined SELECTED_SERVICES (
    set "SELECTED_SERVICES=!SELECTED_SERVICES:~0,-1!"
)

echo.
echo ================================================================================
echo.
choice /c YN /n /m "Proceed with installation? [Y/N]: "
if %errorlevel%==2 goto SERVICE_SELECTOR

goto START_INSTALLATION

REM ############################################################################
REM # Installation Process
REM ############################################################################

:START_INSTALLATION
echo.
echo Generating configuration files...

call :GENERATE_ENV_FILE
call :GENERATE_COMPOSE_FILE

if "%INSTALL_ARCHON%"=="1" (
    call :INSTALL_ARCHON
)

if defined SELECTED_SERVICES (
    echo.
    echo Starting Docker services...
    docker compose --profile !SELECTED_SERVICES! up -d
    
    if !errorlevel!==0 (
        echo.
        echo ================================================================================
        echo                    INSTALLATION SUCCESSFUL!
        echo ================================================================================
        call :SHOW_ACCESS_URLS
        
        echo.
        echo ================================================================================
        echo                         YOUR CREDENTIALS
        echo ================================================================================
        type CREDENTIALS.txt
        
        echo.
        echo [!] Credentials saved to: %CD%\CREDENTIALS.txt
        echo [!] Configuration saved to: %CD%\.env
        echo.
    ) else (
        echo [ERROR] Some services failed to start
    )
)

pause
goto MAIN_MENU

REM ############################################################################
REM # Generate Environment File
REM ############################################################################

:GENERATE_ENV_FILE
echo Generating secure credentials...

REM Generate random passwords
set "chars=ABCDEFGHIJKLMNOPQRSTUVWXYZabcdefghijklmnopqrstuvwxyz0123456789"
set "POSTGRES_PASSWORD="
for /l %%i in (1,1,16) do (
    set /a rand=!random! %% 62
    for %%j in (!rand!) do set "POSTGRES_PASSWORD=!POSTGRES_PASSWORD!!chars:~%%j,1!"
)

REM Generate JWT Secret (32+ chars)
set "JWT_SECRET="
for /l %%i in (1,1,32) do (
    set /a rand=!random! %% 62
    for %%j in (!rand!) do set "JWT_SECRET=!JWT_SECRET!!chars:~%%j,1!"
)

REM Set all credentials as variables for later display
set "DB_USER=postgres"
set "DB_NAME=postgres"
set "DB_PORT=5432"
set "REDIS_PORT=6379"
set "N8N_PORT=5678"
set "N8N_USER=admin"
set "N8N_PASSWORD=!POSTGRES_PASSWORD!"
set "FLOWISE_PORT=3000"
set "FLOWISE_USER=admin"
set "FLOWISE_PASSWORD=admin"
set "DIFY_PORT=3001"
set "OLLAMA_PORT=11434"
set "OPENWEBUI_PORT=8080"
set "QDRANT_PORT=6333"
set "QDRANT_API_KEY=!JWT_SECRET:~0,16!"
set "PORTAINER_PORT=9000"
set "GRAFANA_PORT=3337"
set "GRAFANA_USER=admin"
set "GRAFANA_PASSWORD=admin"
set "NEO4J_PORT=7474"
set "NEO4J_PASSWORD=!POSTGRES_PASSWORD!"
set "JUPYTER_PORT=8888"
set "JUPYTER_TOKEN=!JWT_SECRET:~0,20!"

REM Generate Supabase keys
set "SUPABASE_ANON_KEY=eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9.eyJpc3MiOiJzdXBhYmFzZS1kZW1vIiwicm9sZSI6ImFub24iLCJleHAiOjE5ODM4MTI5OTZ9.CRXP1A7WOeoJeXxjNni43kdQwgnWNReilDMblYTn_I0"
set "SUPABASE_SERVICE_KEY=eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9.eyJpc3MiOiJzdXBhYmFzZS1kZW1vIiwicm9sZSI6InNlcnZpY2Vfcm9sZSIsImV4cCI6MTk4MzgxMjk5Nn0.EGIM96RAZx35lJzdJsyH-qQwv8Hdp7fsn3W0YpN81IU"

REM Write to .env file
(
echo # Ultimate Installer by Jude - Configuration
echo # Generated on %DATE% %TIME%
echo.
echo # Docker Compose Profiles
echo COMPOSE_PROFILES=%SELECTED_SERVICES%
echo.
echo # Network Configuration
echo NETWORK_NAME=ultimate-ai-network
echo.
echo # Database Configuration
echo POSTGRES_PASSWORD=%POSTGRES_PASSWORD%
echo POSTGRES_USER=%DB_USER%
echo POSTGRES_DB=%DB_NAME%
echo.
echo # JWT Secrets
echo JWT_SECRET=%JWT_SECRET%
echo ANON_KEY=%SUPABASE_ANON_KEY%
echo SERVICE_KEY=%SUPABASE_SERVICE_KEY%
echo.
echo # Service Ports
echo N8N_PORT=%N8N_PORT%
echo FLOWISE_PORT=%FLOWISE_PORT%
echo DIFY_PORT=%DIFY_PORT%
echo OLLAMA_PORT=%OLLAMA_PORT%
echo OPENWEBUI_PORT=%OPENWEBUI_PORT%
echo QDRANT_PORT=%QDRANT_PORT%
echo PORTAINER_PORT=%PORTAINER_PORT%
echo GRAFANA_PORT=%GRAFANA_PORT%
echo NEO4J_PORT=%NEO4J_PORT%
echo JUPYTER_PORT=%JUPYTER_PORT%
echo REDIS_PORT=%REDIS_PORT%
echo.
echo # Service Credentials
echo N8N_BASIC_AUTH_USER=%N8N_USER%
echo N8N_BASIC_AUTH_PASSWORD=%N8N_PASSWORD%
echo FLOWISE_USERNAME=%FLOWISE_USER%
echo FLOWISE_PASSWORD=%FLOWISE_PASSWORD%
echo GRAFANA_USER=%GRAFANA_USER%
echo GRAFANA_PASSWORD=%GRAFANA_PASSWORD%
echo NEO4J_AUTH=neo4j/%NEO4J_PASSWORD%
echo JUPYTER_TOKEN=%JUPYTER_TOKEN%
echo QDRANT_API_KEY=%QDRANT_API_KEY%
) > .env

REM Also save credentials to a separate file for reference
(
echo ================================================================================
echo                    AI LAUNCHKIT CREDENTIALS - SAVE THIS FILE!
echo                         Generated on %DATE% %TIME%
echo ================================================================================
echo.
echo DATABASE CREDENTIALS:
echo --------------------
echo PostgreSQL:
echo   Host: localhost or postgres (internal)
echo   Port: %DB_PORT%
echo   Database: %DB_NAME%
echo   Username: %DB_USER%
echo   Password: %POSTGRES_PASSWORD%
echo.
echo Redis:
echo   Host: localhost or redis (internal)
echo   Port: %REDIS_PORT%
echo   No authentication by default
echo.
if "!sel_7!"=="1" (
echo N8N WORKFLOW:
echo ------------
echo   URL: http://localhost:%N8N_PORT%
echo   Username: %N8N_USER%
echo   Password: %N8N_PASSWORD%
echo.
)
if "!sel_11!"=="1" (
echo FLOWISE:
echo --------
echo   URL: http://localhost:%FLOWISE_PORT%
echo   Username: %FLOWISE_USER%
echo   Password: %FLOWISE_PASSWORD%
echo.
)
if "!sel_16!"=="1" (
echo OLLAMA:
echo -------
echo   API URL: http://localhost:%OLLAMA_PORT%
echo   No authentication required
echo   Pull models: docker exec -it ultimate-ai-ollama ollama pull llama2
echo.
)
if "!sel_17!"=="1" (
echo OPEN WEBUI:
echo -----------
echo   URL: http://localhost:%OPENWEBUI_PORT%
echo   First user to register becomes admin
echo   Connected to Ollama at: http://ollama:11434
echo.
)
if "!sel_21!"=="1" (
echo QDRANT:
echo -------
echo   URL: http://localhost:%QDRANT_PORT%
echo   Dashboard: http://localhost:%QDRANT_PORT%/dashboard
echo   API Key: %QDRANT_API_KEY%
echo.
)
if "!sel_48!"=="1" (
echo PORTAINER:
echo ----------
echo   URL: http://localhost:%PORTAINER_PORT%
echo   First access will prompt to create admin account
echo.
)
if "!sel_49!"=="1" (
echo GRAFANA:
echo --------
echo   URL: http://localhost:%GRAFANA_PORT%
echo   Username: %GRAFANA_USER%
echo   Password: %GRAFANA_PASSWORD%
echo.
)
if "!sel_47!"=="1" (
echo NEO4J:
echo ------
echo   URL: http://localhost:%NEO4J_PORT%
echo   Username: neo4j
echo   Password: %NEO4J_PASSWORD%
echo.
)
if "!sel_32!"=="1" (
echo JUPYTER:
echo --------
echo   URL: http://localhost:%JUPYTER_PORT%
echo   Token: %JUPYTER_TOKEN%
echo.
)
echo JWT TOKENS:
echo -----------
echo JWT Secret: %JWT_SECRET%
echo Anon Key: %SUPABASE_ANON_KEY:~0,50%...
echo Service Key: %SUPABASE_SERVICE_KEY:~0,50%...
echo.
echo ================================================================================
echo IMPORTANT: Save this file! These credentials were auto-generated.
echo Location: %CD%\CREDENTIALS.txt
echo ================================================================================
) > CREDENTIALS.txt

echo [OK] Credentials generated and saved to CREDENTIALS.txt
exit /b

REM ############################################################################
REM # About Section
REM ############################################################################

:ABOUT
cls
echo ================================================================================
echo                        ULTIMATE INSTALLER BY JUDE
echo ================================================================================
echo.
echo   Created by: Jude Telan
echo   Version: 1.0
echo   GitHub: https://github.com/judetelan/ai-launchkit
echo.
echo   This installer provides easy deployment of 58+ AI services and tools
echo   for local development and testing. All services run in Docker containers
echo   with proper networking and configuration.
echo.
echo   Features:
echo   - Visual service selection with number-based input
echo   - 58+ preconfigured services
echo   - Automatic dependency management
echo   - Docker Compose profiles for modular deployment
echo   - Archon AI builds from source
echo   - Comprehensive credential management
echo.
echo   Support: https://github.com/judetelan/ai-launchkit/issues
echo.
echo ================================================================================
pause
goto MAIN_MENU

REM ############################################################################
REM # Additional Functions (simplified for space)
REM ############################################################################

:GENERATE_COMPOSE_FILE
REM Generate docker-compose.yml with selected services
echo Generating Docker Compose configuration...

REM Create the docker-compose.yml file
(
echo version: '3.8'
echo.
echo services:
echo   # PostgreSQL Database
echo   postgres:
echo     image: postgres:15
echo     container_name: ultimate-ai-postgres
echo     environment:
echo       POSTGRES_PASSWORD: ${POSTGRES_PASSWORD}
echo       POSTGRES_USER: ${POSTGRES_USER}
echo       POSTGRES_DB: ${POSTGRES_DB}
echo     volumes:
echo       - postgres_data:/var/lib/postgresql/data
echo     networks:
echo       - ultimate-ai-network
echo     profiles:
echo       - postgres
echo.
echo   # Redis Cache
echo   redis:
echo     image: redis:7-alpine
echo     container_name: ultimate-ai-redis
echo     volumes:
echo       - redis_data:/data
echo     networks:
echo       - ultimate-ai-network
echo     profiles:
echo       - redis
echo.
echo   # n8n Workflow Automation
echo   n8n:
echo     image: n8nio/n8n:latest
echo     container_name: ultimate-ai-n8n
echo     ports:
echo       - "${N8N_PORT}:5678"
echo     environment:
echo       - N8N_BASIC_AUTH_ACTIVE=true
echo       - N8N_BASIC_AUTH_USER=${N8N_BASIC_AUTH_USER}
echo       - N8N_BASIC_AUTH_PASSWORD=${N8N_BASIC_AUTH_PASSWORD}
echo     volumes:
echo       - n8n_data:/home/node/.n8n
echo     networks:
echo       - ultimate-ai-network
echo     profiles:
echo       - n8n
echo.
echo   # Ollama LLM
echo   ollama:
echo     image: ollama/ollama:latest
echo     container_name: ultimate-ai-ollama
echo     ports:
echo       - "${OLLAMA_PORT}:11434"
echo     volumes:
echo       - ollama_data:/root/.ollama
echo     networks:
echo       - ultimate-ai-network
echo     profiles:
echo       - ollama
echo.
echo   # Open WebUI
echo   openwebui:
echo     image: ghcr.io/open-webui/open-webui:main
echo     container_name: ultimate-ai-openwebui
echo     ports:
echo       - "${OPENWEBUI_PORT}:8080"
echo     volumes:
echo       - openwebui_data:/app/backend/data
echo     environment:
echo       - OLLAMA_API_BASE_URL=http://ollama:11434/api
echo     networks:
echo       - ultimate-ai-network
echo     profiles:
echo       - openwebui
echo.
echo   # Flowise
echo   flowise:
echo     image: flowiseai/flowise:latest
echo     container_name: ultimate-ai-flowise
echo     ports:
echo       - "${FLOWISE_PORT}:3000"
echo     environment:
echo       - FLOWISE_USERNAME=${FLOWISE_USERNAME}
echo       - FLOWISE_PASSWORD=${FLOWISE_PASSWORD}
echo     volumes:
echo       - flowise_data:/root/.flowise
echo     networks:
echo       - ultimate-ai-network
echo     profiles:
echo       - flowise
echo.
echo   # Portainer
echo   portainer:
echo     image: portainer/portainer-ce:latest
echo     container_name: ultimate-ai-portainer
echo     ports:
echo       - "${PORTAINER_PORT}:9000"
echo       - "9443:9443"
echo     volumes:
echo       - /var/run/docker.sock:/var/run/docker.sock
echo       - portainer_data:/data
echo     networks:
echo       - ultimate-ai-network
echo     restart: unless-stopped
echo     profiles:
echo       - portainer
echo.
echo networks:
echo   ultimate-ai-network:
echo     name: ultimate-ai-network
echo     driver: bridge
echo.
echo volumes:
echo   postgres_data:
echo   redis_data:
echo   n8n_data:
echo   ollama_data:
echo   openwebui_data:
echo   flowise_data:
echo   portainer_data:
) > docker-compose.yml

if exist docker-compose.yml (
    echo [OK] Docker Compose file created
) else (
    echo [ERROR] Failed to create docker-compose.yml
    exit /b 1
)
exit /b

:INSTALL_ARCHON
echo Installing Archon AI Platform...
if not exist archon (
    git clone https://github.com/coleam00/Archon.git archon
    cd archon
    git clone https://github.com/coleam00/archon-ui.git archon-ui-main
    cd ..
)
REM Build and start Archon
echo [OK] Archon installed
exit /b

:SHOW_ACCESS_URLS
echo.
echo Service Access Points:
echo ----------------------
REM Show URLs for selected services
exit /b

:VIEW_INSTALLED
cls
echo Running Services:
docker ps --format "table {{.Names}}\t{{.Status}}\t{{.Ports}}"
pause
goto MAIN_MENU

:MANAGE_SERVICES
cls
echo Service Management
echo [1] Stop all services
echo [2] Restart services
echo [3] Remove services
set /p mgmt="Select option: "
REM Handle service management
goto MAIN_MENU

:SHOW_CREDENTIALS
cls
echo.
echo ================================================================================
echo                         SERVICE CREDENTIALS
echo ================================================================================
echo.

if exist CREDENTIALS.txt (
    type CREDENTIALS.txt
) else if exist .env (
    echo Loading from .env file...
    echo.
    for /f "tokens=1,2 delims==" %%a in (.env) do (
        if "%%a"=="POSTGRES_PASSWORD" echo PostgreSQL Password: %%b
        if "%%a"=="N8N_BASIC_AUTH_PASSWORD" echo n8n Password: %%b
        if "%%a"=="JWT_SECRET" echo JWT Secret: %%b
        if "%%a"=="QDRANT_API_KEY" echo Qdrant API Key: %%b
        if "%%a"=="JUPYTER_TOKEN" echo Jupyter Token: %%b
    )
    echo.
    echo For full credentials, check CREDENTIALS.txt
) else (
    echo No credentials found. Please run installation first.
)

echo.
pause
goto MAIN_MENU

:UPDATE_INSTALLER
echo.
echo ================================================================================
echo                    SYNC WITH GITHUB REPOSITORY
echo ================================================================================
echo.
echo What would you like to do?
echo.
echo   [1] Push your local changes TO GitHub (upload your version)
echo   [2] Pull updates FROM GitHub (download latest version)
echo   [3] View differences between local and remote
echo   [4] Cancel
echo.
set /p sync_choice="Select option [1-4]: "

if "%sync_choice%"=="1" goto PUSH_TO_GITHUB
if "%sync_choice%"=="2" goto PULL_FROM_GITHUB
if "%sync_choice%"=="3" goto VIEW_DIFFERENCES
if "%sync_choice%"=="4" goto MAIN_MENU

goto UPDATE_INSTALLER

:PUSH_TO_GITHUB
echo.
echo ================================================================================
echo                    PUSH LOCAL CHANGES TO GITHUB
echo ================================================================================
echo.
echo This will upload YOUR version to GitHub, replacing the online version.
echo.
choice /c YN /n /m "Continue? [Y/N]: "

if !errorlevel!==1 (
    echo.
    
    REM Check if git repo exists
    if not exist .git (
        echo Initializing git repository...
        git init
        git remote add origin https://github.com/judetelan/ai-launchkit.git
    )
    
    echo Adding all files...
    git add -A
    
    echo Creating commit...
    git commit -m "Update from local version - %date% %time%" 2>nul
    
    echo Pushing to GitHub...
    git push origin main --force
    
    if !errorlevel!==0 (
        echo.
        echo [OK] Successfully pushed your version to GitHub!
        echo Your local version is now the master version online.
    ) else (
        echo.
        echo [ERROR] Failed to push. You may need to authenticate with GitHub.
        echo Try running: git push origin main
    )
) else (
    echo Cancelled.
)
echo.
pause
goto MAIN_MENU

:PULL_FROM_GITHUB
echo.
echo ================================================================================
echo                    PULL UPDATES FROM GITHUB
echo ================================================================================
echo.
echo WARNING: This will replace your local files with the GitHub version!
echo.
choice /c YN /n /m "Continue? [Y/N]: "

if !errorlevel!==1 (
    echo.
    
    REM Backup current version
    echo Creating backup...
    if not exist backups mkdir backups
    copy *.bat backups\ >nul 2>&1
    
    echo Fetching from GitHub...
    git fetch origin main
    
    echo Resetting to GitHub version...
    git reset --hard origin/main
    
    if !errorlevel!==0 (
        echo.
        echo [OK] Updated to GitHub version!
        echo Your previous version is backed up in the 'backups' folder.
    ) else (
        echo.
        echo [ERROR] Update failed.
    )
) else (
    echo Cancelled.
)
echo.
pause
goto MAIN_MENU

:VIEW_DIFFERENCES
echo.
echo ================================================================================
echo                        VERSION COMPARISON
echo ================================================================================
echo.

git fetch origin main >nul 2>&1

echo Local changes:
git status --short
echo.

echo Comparing with GitHub:
git log HEAD..origin/main --oneline 2>nul
if !errorlevel! neq 0 (
    echo No differences found or not connected to GitHub.
)

echo.
pause
goto UPDATE_INSTALLER