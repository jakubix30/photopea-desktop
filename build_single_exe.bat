@echo off
setlocal
cd /d "%~dp0src-go"

echo ========================================================
echo   Budowanie Photopea Single Executable (Windows + Linux)
echo ========================================================
echo.

:: 1. Kompilacja dla Windows
echo [1/4] Kompilacja dla Windows (x64)...
set GOOS=windows
set GOARCH=amd64
go build -ldflags="-H=windowsgui -s -w" -o "..\Photopea_Windows.exe"
if %ERRORLEVEL% neq 0 (
    echo [BLAD] Kompilacja dla Windows nie powiodla sie!
    pause
    exit /b %ERRORLEVEL%
)

:: 2. Kompresja dla Windows
echo [2/4] Kompresja UPX dla Windows...
upx.exe --best --force-overwrite "..\Photopea_Windows.exe" -o "..\Photopea_Compressed.exe"

:: 3. Kompilacja dla Linux
echo [3/4] Kompilacja dla Linux (x64)...
set GOOS=linux
set GOARCH=amd64
go build -ldflags="-s -w" -o "..\Photopea_Linux"
if %ERRORLEVEL% neq 0 (
    echo [BLAD] Kompilacja dla Linux nie powiodla sie!
    pause
    exit /b %ERRORLEVEL%
)

:: 4. Kompresja dla Linux
echo [4/4] Kompresja UPX dla Linux...
upx.exe --best --force-overwrite "..\Photopea_Linux" -o "..\Photopea_Linux_Compressed"

:: Przywrocenie domyslnego GOOS
set GOOS=windows

echo.
echo ========================================================
echo   [SUKCES] Wygenerowano pliki dla Windows i Linux:
echo   - Windows: Photopea_Compressed.exe (~6 MB)
echo   - Linux:   Photopea_Linux_Compressed (~6 MB)
echo ========================================================
echo.
pause
