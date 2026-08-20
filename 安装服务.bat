@echo off
setlocal EnableExtensions
cd /d "%~dp0"

set "LOG=%~dp0install_log.txt"
echo [%date% %time%] === install begin === > "%LOG%"

call :log "Current Directory: %cd%"

:: Registering a Windows service requires administrator privileges.
:: Use fltmc (admin-only) instead of "net session" which can mis-report on client Windows.
fltmc >nul 2>&1
if %errorlevel% neq 0 (
    echo.
    echo [ERROR] This script must be run as Administrator.
    echo         Right-click this .bat and choose "Run as administrator".
    echo.
    pause
    exit /b 1
)
call :log "[OK] Administrator privileges confirmed."

:: Before installing, abort if the service already exists, so we never
:: silently overwrite / reinstall an already-installed instance.
call :log "Checking whether ASuperService service (SuperService) already exists..."
sc query "SuperService" >nul 2>&1
if %errorlevel% equ 0 (
    echo.
    echo [ABORT] ASuperService service is already installed.
    echo         Installation aborted to avoid overwriting the existing service.
    echo.
    echo         To reinstall, please uninstall first:
    echo           - run "Ð¶ÔØ·þÎñ.bat", or
    echo           - execute:  sc delete SuperService
    echo.
    call :log "[ABORT] Service SuperService already exists; installation terminated."
    pause
    exit /b 1
)
call :log "[OK] Service does not exist yet, proceeding with installation."

call :log "Cleaning previous instance (stop/delete service, kill leftover exe)..."
sc stop SuperService >nul 2>&1
sc delete SuperService >nul 2>&1
taskkill /f /im ASuperService.exe >nul 2>&1
call :log "Cleanup done (errors ignored)."

call :log "Running port check (ASuperService.exe /checkport)..."
start /wait "" "%~dp0ASuperService.exe" /checkport
set CHECK_RC=%errorlevel%
call :log "Port check exited with code: %CHECK_RC%"

set "OCC=0"
set "OLDP=0"
set "NEWP=0"
set "PROC="
set "PID=0"
set "WS_OCC=0"
set "WS_OLDP=0"
set "WS_NEWP=0"
set "WS_PROC="
set "WS_PID=0"
if exist "%~dp0checkport_result.txt" (
    for /f "usebackq tokens=1,* delims==" %%A in ("%~dp0checkport_result.txt") do (
        if "%%A"=="OCCUPIED" set "OCC=%%B"
        if "%%A"=="OLD_PORT" set "OLDP=%%B"
        if "%%A"=="NEW_PORT" set "NEWP=%%B"
        if "%%A"=="OCCUPY_PROC" set "PROC=%%B"
        if "%%A"=="OCCUPY_PID" set "PID=%%B"
        if "%%A"=="WS_OCCUPIED" set "WS_OCC=%%B"
        if "%%A"=="WS_OLD_PORT" set "WS_OLDP=%%B"
        if "%%A"=="WS_NEW_PORT" set "WS_NEWP=%%B"
        if "%%A"=="WS_PROC" set "WS_PROC=%%B"
        if "%%A"=="WS_PID" set "WS_PID=%%B"
    )
    del "%~dp0checkport_result.txt" >nul 2>&1
) else (
    call :log "[WARN] checkport_result.txt not found (program may have crashed or not written anything)."
)

if %CHECK_RC% equ 3 (
    call :log "[WARN] Port check returned code 3 (config unavailable or error). Installation continues with default port."
)

call :log "Installing service (ASuperService.exe /install /silent)..."
start /wait "" "%~dp0ASuperService.exe" /install /silent
set INSTALL_RC=%errorlevel%
call :log "Install exited with code: %INSTALL_RC%"
if %INSTALL_RC% neq 0 (
    echo.
    echo [ERROR] Install failed, error code: %INSTALL_RC%
    echo         See install_log.txt for details.
    echo.
    pause
    exit /b %INSTALL_RC%
)

call :log "Install success, configuring dependency (sc config depend= Spooler)..."
sc config "SuperService" depend= "Spooler" >> "%LOG%" 2>&1
call :log "sc config exited with code: %errorlevel%"
echo Service dependency configured (depends on Spooler).

call :log "Starting service (net start SuperService)..."
echo Starting service "SuperService"...
net start SuperService >> "%LOG%" 2>&1
set START_RC=%errorlevel%
call :log "net start exited with code: %START_RC%"
if %START_RC% neq 0 (
    echo.
    echo [ERROR] Start failed, error code: %START_RC%
    echo         See install_log.txt for details.
    echo.
    pause
    exit /b %START_RC%
)

call :log "Service started successfully."

echo.
echo ============================================================
if "%OCC%"=="1" call :showocc
if "%WS_OCC%"=="1" call :showwocc
echo  Service installed and started successfully.
echo ============================================================
::pause
goto :eof

:showocc
rem At top level (not inside a parenthesized block) the ')' in a process
rem path such as "C:\Program Files (x86)\app.exe" is a safe literal, so we
rem echo the occupancy detail here instead of inside the "if (...)" block above.
echo  Port %OLDP% was occupied by %PROC% (PID=%PID%).
if not "%NEWP%"=="%OLDP%" echo  New port: %NEWP%.
goto :eof

:showwocc
echo  WS port %WS_OLDP% was occupied by %WS_PROC% (PID=%WS_PID%).
if not "%WS_NEWP%"=="%WS_OLDP%" echo  WS new port: %WS_NEWP%.
goto :eof

:log
echo %* >> "%LOG%"
goto :eof
