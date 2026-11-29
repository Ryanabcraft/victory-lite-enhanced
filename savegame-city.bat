@echo off
setlocal EnableExtensions EnableDelayedExpansion
cd /d "%~dp0"

echo.
echo ==========================================================
echo   Instalar savegame - Cidade
echo ==========================================================
echo.

rem ---- 1. Acha o ZIP ---------------------------------------------------------
set "ZIP="
if exist "%~dp0savegame.zip" set "ZIP=%~dp0savegame.zip"
if not defined ZIP if exist "%USERPROFILE%\Downloads\savegame.zip" set "ZIP=%USERPROFILE%\Downloads\savegame.zip"
if not defined ZIP if exist "%~dp0save cidade.zip" set "ZIP=%~dp0save cidade.zip"
if not defined ZIP if exist "%USERPROFILE%\Downloads\save cidade.zip" set "ZIP=%USERPROFILE%\Downloads\save cidade.zip"
if not defined ZIP (
  echo [ERRO] Nao achei o ZIP do save da cidade.
  echo Coloque ele ao lado deste bat ou em Downloads.
  pause
  exit /b 2
)
echo ZIP :  %ZIP%

rem ---- 2. Acha a pasta de dados do jogo nesta maquina ------------------------
set "DATA="
if defined VICTORY_DATA_DIR if exist "%VICTORY_DATA_DIR%" set "DATA=%VICTORY_DATA_DIR%"
if not defined DATA if defined VICTORY_HOME if exist "%VICTORY_HOME%\data" set "DATA=%VICTORY_HOME%\data"
if not defined DATA if exist "%LOCALAPPDATA%\victory-lite\data" set "DATA=%LOCALAPPDATA%\victory-lite\data"
if not defined DATA if exist "%LOCALAPPDATA%\VIctory\luz\data" set "DATA=%LOCALAPPDATA%\VIctory\luz\data"
if not defined DATA if exist "%LOCALAPPDATA%\victory\data" set "DATA=%LOCALAPPDATA%\victory\data"
if not defined DATA (
  echo [ERRO] Nao achei a pasta de dados do jogo.
  echo Abra o jogo uma vez pelo start.bat e tente de novo.
  pause
  exit /b 2
)
echo Dados: %DATA%

rem ---- 3. Acha a pasta do titulo (ID do jogo) --------------------------------
set "TITLE="
for /d %%d in ("%DATA%\*") do (
  if exist "%%d\storage" set "TITLE=%%d"
)
if not defined TITLE (
  for /d %%d in ("%DATA%\*") do set "TITLE=%%d"
)
if not defined TITLE (
  echo [ERRO] Nao achei a pasta do titulo dentro de %DATA%
  pause
  exit /b 2
)
echo Titulo: %TITLE%

rem ---- 4. Descubre o formato do ZIP ------------------------------------------
tar -tf "%ZIP%" > "%TEMP%\victory-save-list.txt" 2>nul
if errorlevel 1 (
  echo [ERRO] Nao consegui ler o ZIP.
  pause
  exit /b 2
)
set "FIRST="
for /f "delims=" %%a in ('type "%TEMP%\victory-save-list.txt"') do if not defined FIRST set "FIRST=%%a"
if not defined FIRST (
  echo [ERRO] O ZIP esta vazio.
  pause
  exit /b 2
)
set "LAYOUT=desconhecido"
if /i "%FIRST:~0,6%"=="saves/" set "LAYOUT=pastas"
if /i "%FIRST:~0,8%"=="storage/" if "%LAYOUT%"=="desconhecido" set "LAYOUT=pastas"
if "%LAYOUT%"=="desconhecido" (
  set "HEAD=!FIRST:~0,4!"
  if /i "!HEAD!"=="SARC" set "LAYOUT=container"
)
echo Formato: %LAYOUT%
if "%LAYOUT%"=="desconhecido" (
  echo [ERRO] ZIP nao reconhecido: %FIRST%
  pause
  exit /b 2
)
if /i "%~1"=="-check" (
  echo.
  echo Verificacao OK. Nada foi alterado.
  exit /b 0
)

rem ---- 5. Faz backup do save atual -------------------------------------------
set "STAMP=%DATE:~-4%%DATE:~3,2%%DATE:~0,2%-%TIME:~0,2%%TIME:~3,2%%TIME:~6,2%"
set "STAMP=!STAMP: =0!"
set "BACKUP=%USERPROFILE%\Desktop\save-backup-!STAMP!"
mkdir "%BACKUP%" >nul 2>&1
if errorlevel 1 (
  echo [ERRO] Nao consegui criar a pasta de backup.
  pause
  exit /b 2
)
if exist "%TITLE%\storage" xcopy "%TITLE%\storage\*" "%BACKUP%\storage\" /E /I /Y /Q >nul 2>&1
if exist "%TITLE%\saves" xcopy "%TITLE%\saves\*" "%BACKUP%\saves\" /E /I /Y /Q >nul 2>&1
echo Backup: %BACKUP%

rem ---- 6. Instala -------------------------------------------------------------
if "%LAYOUT%"=="pastas" (
  tar -xf "%ZIP%" -C "%TITLE%"
) else (
  set "DEST=%TITLE%\saves\0009000000000001\00000000-0000-0000-0000-00007952987a"
  mkdir "%DEST%" >nul 2>&1
  tar -xf "%ZIP%" -C "!DEST!"
)
if errorlevel 1 (
  echo [ERRO] Falha ao extrair o ZIP.
  pause
  exit /b 2
)
del "%TEMP%\victory-save-list.txt" >nul 2>nul

rem Opcional: deixa o ZIP na pasta Saves do jogo, para reimportar pelo F1 depois.
if defined VICTORY_GAME_DIR (
  if exist "%VICTORY_GAME_DIR%" (
    mkdir "%VICTORY_GAME_DIR%\Saves" >nul 2>&1
    copy /Y "%ZIP%" "%VICTORY_GAME_DIR%\Saves\savegame.zip" >nul 2>&1
  )
) else (
  set "GAMEDIR=%~dp0..\GTA6.Xbox.v1.0.2.1-CYBERLEEK"
  if not exist "!GAMEDIR!\game_scarlett_master.exe" set "GAMEDIR="
  if not defined GAMEDIR if exist "%~dp0game-path.txt" (
    set "SAVED="
    set /p SAVED=<"%~dp0game-path.txt"
    set "SAVED=!SAVED:"=!"
    if exist "!SAVED!" for %%f in ("!SAVED!") do set "GAMEDIR=%%~dpf."
  )
  if defined GAMEDIR (
    mkdir "!GAMEDIR!\Saves" >nul 2>&1
    copy /Y "%ZIP%" "!GAMEDIR!\Saves\savegame.zip" >nul 2>&1
  )
)

echo.
echo Save instalado.
echo Abra o jogo e use Continuar / Load Game.
echo.
pause
