@echo off
title Demise Launcher
color 0B
setlocal enabledelayedexpansion

set "REPO_BASE=https://raw.githubusercontent.com/PW170/demise-launcher/master"
set "LFS_URL=https://media.githubusercontent.com/media/PW170/demise-launcher/master/versions/demise/demise-windows.jar"
set "RELEASE_URL=https://github.com/PW170/demise-launcher/releases/latest/download/demise-windows.jar"

set "THIS_DIR=%~dp0"
set "THIS_DIR=!THIS_DIR:~0,-1!"
set "VER_DIR=!THIS_DIR!\versions\demise"
set "ASSETS_DIR=!THIS_DIR!\assets"
set "INDEXES_DIR=!ASSETS_DIR!\indexes"
set "OBJECTS_DIR=!ASSETS_DIR!\objects"
set "NATIVES_DIR=!VER_DIR!\natives-windows-x86_64"
set "TEMPFILE=%TEMP%\demise_javaver.txt"

echo ============================================
echo          Demise Minecraft Launcher
echo ============================================
echo.

:: Create required directories
if not exist "!VER_DIR!" mkdir "!VER_DIR!"
if not exist "!INDEXES_DIR!" mkdir "!INDEXES_DIR!"
if not exist "!NATIVES_DIR!" mkdir "!NATIVES_DIR!"

goto :main_start

:: ---------------------------------------------------------------
:: Download helper: uses certutil (built into Windows)
:: ---------------------------------------------------------------
:download
powershell -Command "& {param($u,$f) try{$w=New-Object Net.WebClient;$w.DownloadFile($u,$f);exit 0}catch{exit 1}}" -u "%~1" -f "%~2" >nul 2>&1
if errorlevel 1 (
    certutil -urlcache -split -f "%~1" "%~2" >nul 2>&1
)
exit /b

:main_start

:: ---------------------------------------------------------------
:: Step 1: Download demise.json if missing
:: ---------------------------------------------------------------
if not exist "!VER_DIR!\demise.json" (
    echo [DL] Downloading demise.json...
    call :download "!REPO_BASE!/versions/demise/demise.json" "!VER_DIR!\demise.json"
    if not exist "!VER_DIR!\demise.json" (
        echo [ERROR] Failed to download demise.json
        pause
        exit /b 1
    )
)

:: ---------------------------------------------------------------
:: Step 2: Download log4j2.xml if missing
:: ---------------------------------------------------------------
if not exist "!VER_DIR!\log4j2.xml" (
    echo [DL] Downloading log4j2.xml...
    call :download "!REPO_BASE!/versions/demise/log4j2.xml" "!VER_DIR!\log4j2.xml"
)

:: ---------------------------------------------------------------
:: Step 3: Validate and download demise-windows.jar
:: ---------------------------------------------------------------
if exist "!VER_DIR!\demise-windows.jar" (
    for %%f in ("!VER_DIR!\demise-windows.jar") do set "JAR_SIZE=%%~zf"
    :: LFS pointer files are tiny (~130 bytes), real jar is ~380 MB
    if !JAR_SIZE! LSS 1000000 (
        echo [WARN] demise-windows.jar is too small (!JAR_SIZE! bytes) - likely a Git LFS pointer
        del "!VER_DIR!\demise-windows.jar" 2>nul
    )
)

if not exist "!VER_DIR!\demise-windows.jar" (
    echo [DL] Downloading demise-windows.jar (363 MB)... This may take a while.
    call :download "!LFS_URL!" "!VER_DIR!\demise-windows.jar"
    if not exist "!VER_DIR!\demise-windows.jar" (
        echo [DL] Trying GitHub Release as fallback...
        call :download "!RELEASE_URL!" "!VER_DIR!\demise-windows.jar"
    )
    if not exist "!VER_DIR!\demise-windows.jar" (
        echo [ERROR] Failed to download demise-windows.jar.
        echo.
        echo The jar should be available at:
        echo   !LFS_URL!
        echo.
        echo Or manually place it in:
        echo   !VER_DIR!
        pause
        exit /b 1
    )
    echo [OK] demise-windows.jar downloaded.
)

:: ---------------------------------------------------------------
:: Step 4: Download asset index from Mojang if missing
:: ---------------------------------------------------------------
if not exist "!INDEXES_DIR!\1.8.json" (
    echo [DL] Downloading asset index from Mojang...
    set "ASSET_URL=https://launchermeta.mojang.com/v1/packages/f6ad102bcaa53b1a58358f16e376d548d44933ec/1.8.json"
    call :download "!ASSET_URL!" "!INDEXES_DIR!\1.8.json"
    if not exist "!INDEXES_DIR!\1.8.json" (
        echo [WARN] Could not download asset index. Game may have missing textures.
    )
)

:: ---------------------------------------------------------------
:: Step 5: Find JDK 17
:: ---------------------------------------------------------------
set "FOUND_JAVA="
echo [SCAN] Searching for JDK 17...

call :check_java "!VER_DIR!\runtime"
call :check_java "%ProgramFiles%\Eclipse Adoptium\jdk-17"
call :check_java "%ProgramFiles%\Java\jdk-17"
call :check_java "%ProgramFiles(x86)%\Eclipse Adoptium\jdk-17"
call :check_java "%ProgramFiles(x86)%\Java\jdk-17"
if defined FOUND_JAVA goto :found_java

if defined JAVA_HOME (
    set "JH=!JAVA_HOME!"
    if "!JH:~-1!"=="\" set "JH=!JH:~0,-1!"
    call :check_java "!JH!"
)
if defined FOUND_JAVA goto :found_java

for %%r in (
    "%ProgramFiles%\Eclipse Adoptium" "%ProgramFiles%\Java"
    "%ProgramFiles(x86)%\Eclipse Adoptium" "%ProgramFiles(x86)%\Java"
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

:: ---------------------------------------------------------------
:: Step 6: Prompt for username and launch
:: ---------------------------------------------------------------
set "USERNAME=Player"
set /p "USERNAME=Username (default: Player): "
if "!USERNAME!"=="" set "USERNAME=Player"

echo [LAUNCH] Starting Demise as: !USERNAME!
echo.

start "Demise" /D "!THIS_DIR!" "!JAVA_EXE!" ^
    -Xmx4G ^
    -XX:HeapDumpPath=MojangTricksIntelDriversForPerformance_javaw.exe_minecraft.exe.heapdump ^
    -Djava.library.path="!NATIVES_DIR!" ^
    -Dlog4j.configurationFile="!VER_DIR!\log4j2.xml" ^
    -cp "!VER_DIR!\demise-windows.jar" ^
    net.minecraft.client.main.Main ^
    --username "!USERNAME!" ^
    --version demise ^
    --gameDir "!THIS_DIR!" ^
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

:: ---------------------------------------------------------------
:: Helper: check if path has JDK 17
:: ---------------------------------------------------------------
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
