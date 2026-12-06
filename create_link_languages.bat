@echo off
cd /d "%~dp0"

set "TARGET=%~dp0languages"
set "LINK=%~dp0..\anime_reworked_languages"

if not exist "%TARGET%" (
    echo [ERRORE] La cartella "languages" non e' stata trovata accanto a questo script.
    pause
    exit /b 1
)

if exist "%LINK%" (
    echo Rimuovo la cartella o il collegamento esistente "%LINK%"...
    fsutil reparsepoint query "%LINK%" >nul 2>&1
    if %errorlevel% equ 0 (
        rmdir "%LINK%"
    ) else (
        rmdir /s /q "%LINK%"
    )
)

if exist "%LINK%" (
    echo [ERRORE] Impossibile rimuovere "%LINK%". Chiudi EDOPro se e' aperto e riprova.
    pause
    exit /b 1
)

mklink /J "%LINK%" "%TARGET%"
if %errorlevel% equ 0 (
    echo [OK] Collegamento creato in repositories\anime_reworked_languages!
) else (
    echo [ERRORE] Impossibile creare il collegamento.
)
pause