@echo off
setlocal
cd /d "%~dp0"

echo ========================================================
echo   Kompilacja Photopea Launcher (.NET 10 + WebView2)
echo ========================================================
echo.

dotnet publish "src\PhotopeaLauncher.csproj" -c Release -r win-x64 -p:PublishSingleFile=true --self-contained false -o "src\bin\dist"
if %ERRORLEVEL% neq 0 (
    echo.
    echo [BLAD] Kompilacja nie powiodla sie!
    pause
    exit /b %ERRORLEVEL%
)

echo.
echo Kopiowanie skompilowanego pliku Photopea.exe do folderu app...
copy /y "src\bin\dist\Photopea.exe" "app\Photopea.exe" >nul
copy /y "src\bin\dist\WebView2Loader.dll" "app\WebView2Loader.dll" >nul

echo.
echo ========================================================
echo   [SUKCES] Gotowe! Plik app\Photopea.exe zostal zaktualizowany.
echo ========================================================
echo.
pause
