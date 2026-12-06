@echo off
cd /d "%~dp0"

set "TARGET=%~dp0languages"
set "LINK=%~dp0..\anime_reworked_languages"

if not exist "%TARGET%" (
    echo [ERRORE] Cartella languages non trovata.
    pause
    exit /b 1
)

if exist "%LINK%" (
    rmdir "%LINK%" 2>nul
)

if exist "%LINK%" (
    rmdir /s /q "%LINK%"
)

mklink /J "%LINK%" "%TARGET%"
pause