@echo off
setlocal EnableExtensions EnableDelayedExpansion
cd /d "%~dp0"

echo.
echo ==========================================================
echo   Exportar save atual ->> savegame.zip
echo ==========================================================
echo.

rem ---- Acha a pasta de dados nesta maquina -------------------------------
set "DATA="
if defined VICTORY_DATA_DIR if exist "%VICTORY_DATA_DIR%" set "DATA=%VICTORY_DATA_DIR%"
if not defined DATA if defined VICTORY_HOME if exist "%VICTORY_HOME%\data" set "DATA=%VICTORY_HOME%\data"
if not defined DATA if exist "%LOCALAPPDATA%\victory-lite\data" set "DATA=%LOCALAPPDATA%\victory-lite\data"
if not defined DATA if exist "%LOCALAPPDATA%\victory\data" set "DATA=%LOCALAPPDATA%\victory\data"
if not defined DATA (
  echo [ERRO] Nao achei a pasta de dados.
  pause
  exit /b 2
)

set "TITLE="
for /d %%d in ("%DATA%\*") do if exist "%%d\saves" set "TITLE=%%d"
if not defined TITLE (
  echo [ERRO] Nao achei o titulo com pasta saves.
  pause
  exit /b 2
)
echo Titulo: %TITLE%
if not exist "%TITLE%\storage" (
  echo [ERRO] Falta a pasta storage.
  pause
  exit /b 2
)

if /i "%~1"=="-check" (
  echo Verificacao OK. Nada foi alterado.
  exit /b 0
)

rem ---- Copia o estado atual pra raiz do repo ------------------------------
set "STAGE=%TEMP%\victory-save-export"
if exist "%STAGE%" rmdir /s /q "%STAGE%"
mkdir "%STAGE%\saves" "%STAGE%\storage" >nul 2>&1
xcopy "%TITLE%\saves\*" "%STAGE%\saves\" /E /I /Y /Q >nul 2>&1
xcopy "%TITLE%\storage\*" "%STAGE%\storage\" /E /I /Y /Q >nul 2>&1

pushd "%STAGE%"
tar -a -cf "%~dp0savegame.zip" saves storage
popd
rmdir /s /q "%STAGE%" >nul 2>&1

if not exist "%~dp0savegame.zip" (
  echo [ERRO] Falha ao criar o ZIP.
  pause
  exit /b 2
)

echo.
echo Save exportado: %~dp0savegame.zip
echo.
echo Agora eh so falar pra eu commitar e subir.
echo.
pause
