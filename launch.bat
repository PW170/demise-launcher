@echo off
title Demise Launcher
color 0B
setlocal enabledelayedexpansion

echo ============================================
echo          Demise Minecraft Launcher
echo ============================================
echo.

:: Detect launcher directory
set "THIS_DIR=%~dp0"
set "THIS_DIR=!THIS_DIR:~0,-1!"

:: Configuration file for saved paths
set "CFG_FILE=!THIS_DIR!\.launcher_config"

:: Load saved config
if exist "!CFG_FILE!" (
    for /f "tokens=1,* delims==" %%a in ('type "!CFG_FILE!"') do (
        if "%%a"=="GAME_DIR" set "GAME_DIR=%%b"
    )
)

:: If no saved path, try to detect or prompt
if not defined GAME_DIR (
    if exist "!THIS_DIR!\versions\demise\demise-windows.jar" (
        set "GAME_DIR=!THIS_DIR!"
    )
)

if not defined GAME_DIR (
    echo [INFO] Could not find Demise client automatically.
    echo.
    set /p "GAME_DIR=Enter your game directory path (where versions/demise/ is): "
    if "!GAME_DIR!"=="" (
        echo [ERROR] No path entered.
        pause
        exit /b 1
    )
)

:: Normalize path (remove trailing backslash)
if "!GAME_DIR:~-1!"=="\" set "GAME_DIR=!GAME_DIR:~0,-1!"

:: Save path
call :save_config "!CFG_FILE!" "!GAME_DIR!"

set "VER_DIR=!GAME_DIR!\versions\demise"
set "DEMISE_JAR=!VER_DIR!\demise-windows.jar"
set "NATIVES_DIR=!VER_DIR!\natives-windows-x86_64"
set "ASSETS_DIR=!GAME_DIR!\assets"
set "LOG4J=!VER_DIR!\log4j2.xml"
set "TEMPFILE=%TEMP%\demise_javaver.txt"

set "FOUND_JAVA="

echo [SCAN] Searching for JDK 17...

:: Check common locations
call :check_java "!GAME_DIR!\runtime\jre-legacy\windows-x64\jre-legacy"
call :check_java "%ProgramFiles%\Eclipse Adoptium\jdk-17"
call :check_java "%ProgramFiles%\Java\jdk-17"
call :check_java "%ProgramFiles(x86)%\Eclipse Adoptium\jdk-17"
call :check_java "%ProgramFiles(x86)%\Java\jdk-17"
if defined FOUND_JAVA goto :found_java

:: Check JAVA_HOME
if defined JAVA_HOME (
    set "JH=!JAVA_HOME!"
    if "!JH:~-1!"=="\" set "JH=!JH:~0,-1!"
    call :check_java "!JH!"
)
if defined FOUND_JAVA goto :found_java

:: Search Program Files for versioned folders
for %%r in (
    "%ProgramFiles%\Eclipse Adoptium"
    "%ProgramFiles%\Java"
    "%ProgramFiles(x86)%\Eclipse Adoptium"
    "%ProgramFiles(x86)%\Java"
) do (
    if exist "%%~r" (
        for /f "delims=" %%d in ('dir /b /ad "%%~r\jdk-17*" 2^>nul') do (
            call :check_java "%%~r\%%d"
        )
    )
)
if defined FOUND_JAVA goto :found_java

:prompt_java
echo [WARN] JDK 17 was not found automatically.
echo.
set /p "USER_PATH=Enter JDK 17 path (e.g. C:\Program Files\Java\jdk-17): "
if "!USER_PATH!"=="" (
    echo [ERROR] No path entered.
    pause
    exit /b 1
)
call :check_java "!USER_PATH!"
if not defined FOUND_JAVA (
    echo [ERROR] JDK 17 not found at that path.
    goto prompt_java
)

:found_java
del "%TEMPFILE%" 2>nul
set "JAVA_EXE=!FOUND_JAVA!\bin\javaw.exe"
echo [OK] Java: !FOUND_JAVA!
echo.

:: Verify Demise client exists
if not exist "!DEMISE_JAR!" (
    echo [ERROR] Demise client not found at !DEMISE_JAR!
    echo.
    echo Make sure the file exists in: !VER_DIR!
    echo Or delete the config file and re-run to set a different path.
    pause
    exit /b 1
)

:: Prompt for username
set "USERNAME=Player"
set /p "USERNAME=Username (default: Player): "
if "!USERNAME!"=="" set "USERNAME=Player"

:: Launch game
echo [LAUNCH] Starting Demise as: !USERNAME!
echo.

start "Demise" /D "!GAME_DIR!" "!JAVA_EXE!" ^
    -Xmx4G ^
    -XX:HeapDumpPath=MojangTricksIntelDriversForPerformance_javaw.exe_minecraft.exe.heapdump ^
    -Djava.library.path="!NATIVES_DIR!" ^
    -Dlog4j.configurationFile="!LOG4J!" ^
    -cp "!DEMISE_JAR!" ^
    net.minecraft.client.main.Main ^
    --username "!USERNAME!" ^
    --version demise ^
    --gameDir "!GAME_DIR!" ^
    --assetsDir "!ASSETS_DIR!" ^
    --assetIndex 1.8 ^
    --uuid "00000000-0000-0000-0000-000000000000" ^
    --accessToken 0 ^
    --userProperties "{}" ^
    --userType mojang

echo.
echo [DONE] Game launching. Press any key to exit.
pause >nul
exit /b 0

:save_config
set "CFG=%~1"
set "GD=%~2"
> "%CFG%" echo GAME_DIR=%GD%
exit /b

:check_java
set "DIR=%~1"
if not exist "!DIR!\bin\java.exe" exit /b

"!DIR!\bin\java.exe" -version >"%TEMPFILE%" 2>&1
for /f "tokens=3" %%v in ('findstr /i "version" "%TEMPFILE%"') do (
    set "VER=%%v"
    set "VER=!VER:"=!"
    if "!VER:~0,3!"=="17." set "FOUND_JAVA=!DIR!"
)
exit /b
