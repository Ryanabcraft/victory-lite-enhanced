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
if not defined ZIP if exist "%USERPROFILE%\Downloads\save cidade.zip" set "ZIP=%USERPROFILE%\Downloads\save cidade.zip"
if not defined ZIP if exist "%~dp0save cidade.zip" set "ZIP=%~dp0save cidade.zip"
if not defined ZIP if exist "%USERPROFILE%\Desktop\save cidade.zip" set "ZIP=%USERPROFILE%\Desktop\save cidade.zip"
if not defined ZIP if exist "%USERPROFILE%\Downloads\cidade.zip" set "ZIP=%USERPROFILE%\Downloads\cidade.zip"
if not defined ZIP if exist "%USERPROFILE%\Downloads\savegame-city.zip" set "ZIP=%USERPROFILE%\Downloads\savegame-city.zip"
if not defined ZIP if exist "%~dp0savegame-city.zip" set "ZIP=%~dp0savegame-city.zip"
if not defined ZIP (
  echo [ERRO] Nao achei o ZIP do save da cidade.
  echo Coloque ele em Downloads ou ao lado deste bat.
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

if /i "%~1"=="-check" (
  echo.
  echo Verificacao OK. Nada foi alterado.
  exit /b 0
)

rem ---- 4. Faz backup do que existe -------------------------------------------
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

rem ---- 5. Confere o ZIP antes de instalar ------------------------------------
tar -tf "%ZIP%" > "%TEMP%\victory-save-list.txt" 2>nul
findstr /i "saves/" "%TEMP%\victory-save-list.txt" >nul
if errorlevel 1 (
  echo [ERRO] O ZIP nao tem a pasta "saves".
  echo.
  echo So com "storage" o jogo nao reconhece o save.
  echo O ZIP tem que ter as duas pastas: saves\ e storage\
  echo.
  echo Peça pra quem mandou zipar as duas pastas juntas, de:
  echo   %%LOCALAPPDATA%%\victory-lite\data\7952987A
  echo.
  pause
  exit /b 2
)
findstr /i "storage/" "%TEMP%\victory-save-list.txt" >nul
if errorlevel 1 (
  echo [ERRO] O ZIP nao tem a pasta "storage".
  pause
  exit /b 2
)
del "%TEMP%\victory-save-list.txt" >nul 2>nul

rem ---- 6. Instala ------------------------------------------------------------
tar -xf "%ZIP%" -C "%TITLE%"
if errorlevel 1 (
  echo [ERRO] Falha ao extrair o ZIP.
  pause
  exit /b 2
)
if not exist "%TITLE%\saves" (
  echo [ERRO] A instalacao nao criou a pasta saves.
  pause
  exit /b 2
)
echo.
echo Save instalado em: %TITLE%
echo Abra o jogo e use Continuar / Load Game.
echo.
pause
