@echo off
setlocal EnableExtensions EnableDelayedExpansion
cd /d "%~dp0"

set "REPO=%~dp0"
set "RUNNER=%REPO%target\release\victory.exe"

rem Configuracoes salvas pelo menu F1 (se existirem, ganham dos padroes).
set "SETFILE=%LOCALAPPDATA%\victory-lite\victory-settings.txt"
if exist "%SETFILE%" (
  for /f "usebackq eol=# tokens=1,* delims==" %%a in ("%SETFILE%") do (
    set "k=%%a"
    if "!k:~0,8!"=="VICTORY_" set "!k!=%%b"
  )
)

echo.
echo ==========================================================
echo   victory-lite-enhanced
echo ==========================================================
echo.

rem ---- 1. O programa compilado ---------------------------------------------
if not exist "%RUNNER%" (
  echo [ERRO] O victory.exe ainda nao foi compilado.
  echo.
  echo Abra o PowerShell nesta pasta e rode:
  echo   cargo build --release --locked -p victory
  echo.
  pause
  exit /b 2
)

rem ---- 2. Acha o jogo automaticamente ---------------------------------------
set "GAME="
if defined VICTORY_GAME_DIR (
  if exist "%VICTORY_GAME_DIR%\game_scarlett_master.exe" set "GAME=%VICTORY_GAME_DIR%\game_scarlett_master.exe"
)
if not defined GAME if exist "%REPO%..\GTA6.Xbox.v1.0.2.1-CYBERLEEK\game_scarlett_master.exe" set "GAME=%REPO%..\GTA6.Xbox.v1.0.2.1-CYBERLEEK\game_scarlett_master.exe"
if not defined GAME if exist "%REPO%game_scarlett_master.exe" set "GAME=%REPO%game_scarlett_master.exe"
if not defined GAME if exist "D:\Jogos\GTAVI\GTA6.Xbox.v1.0.2.1-CYBERLEEK\game_scarlett_master.exe" set "GAME=D:\Jogos\GTAVI\GTA6.Xbox.v1.0.2.1-CYBERLEEK\game_scarlett_master.exe"
if not defined GAME if exist "C:\GTA6\game_scarlett_master.exe" set "GAME=C:\GTA6\game_scarlett_master.exe"
if not defined GAME if exist "%USERPROFILE%\Downloads\GTA6\game_scarlett_master.exe" set "GAME=%USERPROFILE%\Downloads\GTA6\game_scarlett_master.exe"

rem Segundo: um arquivo game-path.txt salvo na ultima vez (so se o arquivo existir).
if not defined GAME if exist "%REPO%game-path.txt" (
  set "SAVED="
  set /p SAVED=<"%REPO%game-path.txt"
  set "SAVED=!SAVED:"=!"
  if exist "!SAVED!" set "GAME=!SAVED!"
)
rem Terceiro: se ainda nao achou, abre a janela do Windows pra escolher.
if not defined GAME (
  echo Nao achei o jogo. Abrindo a janela de selecao ...
  echo Selecione o arquivo game_scarlett_master.exe
  echo.
  powershell -NoProfile -STA -Command "Add-Type -AssemblyName System.Windows.Forms; $d = New-Object System.Windows.Forms.OpenFileDialog; $d.Title = 'Selecione game_scarlett_master.exe'; $d.Filter = 'game_scarlett_master.exe|game_scarlett_master.exe|Todos os arquivos|*.*'; if ($d.ShowDialog() -eq [System.Windows.Forms.DialogResult]::OK) { $d.FileName }" > "%TEMP%\victory-game-path.txt" 2>nul
  if exist "%TEMP%\victory-game-path.txt" (
    set /p GAME=<"%TEMP%\victory-game-path.txt"
    del "%TEMP%\victory-game-path.txt" >nul 2>nul
    set "GAME=!GAME:"=!"
  )
)
rem Salva o caminho escolhido pra nao precisar perguntar de novo.
if defined GAME if exist "%GAME%" (
  > "%REPO%game-path.txt" echo %GAME%
)
if not defined GAME (
  echo [ERRO] Nao achei o jogo e nada foi selecionado.
  echo.
  pause
  exit /b 2
)
if not exist "%GAME%" (
  echo [ERRO] O arquivo selecionado nao existe:
  echo   %GAME%
  echo.
  pause
  exit /b 2
)
echo Jogo:  %GAME%

rem ---- 3. Quanta memoria tem ------------------------------------------------
set "RAMGB=0"
for /f %%r in ('powershell -NoProfile -Command "[math]::Round((Get-CimInstance Win32_ComputerSystem).TotalPhysicalMemory/1GB)" 2^>nul') do set "RAMGB=%%r"
echo Memoria: !RAMGB! GB
if !RAMGB! GTR 0 if !RAMGB! LSS 30 (
  echo.
  echo [AVISO] Este programa precisa de 32 GB de memoria.
  echo Com !RAMGB! GB ele vai travar. Vai usar as configuracoes mais leves.
  echo.
)

rem ---- 4. Qual placa de video ------------------------------------------------
set "GPU=desconhecida"
powershell -NoProfile -Command "(Get-CimInstance Win32_VideoController | Select-Object -First 1).Name" > "%TEMP%\victory-gpu.txt" 2>nul
if exist "%TEMP%\victory-gpu.txt" set /p GPU=<"%TEMP%\victory-gpu.txt"
del "%TEMP%\victory-gpu.txt" >nul 2>nul
echo Placa:  !GPU!

set "TEM_RTX=0"
if not "!GPU:RTX=!"=="!GPU!" set "TEM_RTX=1"

rem ---- 5. Arquivos da NVIDIA e da AMD (baixa se faltarem) -------------------
set "SL=%LOCALAPPDATA%\victory\nvidia-sdk\Streamline\bin\x64"
set "FX=%LOCALAPPDATA%\victory\amd-fidelityfx"

if "!TEM_RTX!"=="1" (
  if not exist "%SL%\sl.interposer.dll" (
    echo Baixando os arquivos da NVIDIA ...
    call "%REPO%Get-NVIDIA-DLSS.cmd"
  )
  if not exist "%FX%\amd_fidelityfx_loader_dx12.dll" (
    echo Baixando os arquivos da AMD ...
    powershell -NoProfile -ExecutionPolicy Bypass -File "%REPO%scripts\get-amd-fsr.ps1"
  )
)

rem ---- 6. Configuracao automatica -------------------------------------------
if "!TEM_RTX!"=="1" (
  echo Modo:   RTX - DLSS Quality + FSR 3 2x + 30 FPS
  if not defined VICTORY_DLSS set "VICTORY_DLSS=1"
  if not defined VICTORY_DLSS_MODE set "VICTORY_DLSS_MODE=quality"
  if not defined VICTORY_FSR_FRAMEGEN set "VICTORY_FSR_FRAMEGEN=1"
  if not defined VICTORY_TEXTURE_ROOM_PERCENT set "VICTORY_TEXTURE_ROOM_PERCENT=80"
  if not defined VICTORY_FRAMEGEN set "VICTORY_FRAMEGEN=0"
) else (
  echo Modo:   Sem RTX - sem DLSS e sem geracao de frames
  if not defined VICTORY_DLSS set "VICTORY_DLSS=0"
  if not defined VICTORY_FSR_FRAMEGEN set "VICTORY_FSR_FRAMEGEN=0"
  if not defined VICTORY_FRAMEGEN set "VICTORY_FRAMEGEN=0"
)
if not defined VICTORY_FRAME_INTERVAL_US set "VICTORY_FRAME_INTERVAL_US=33333"

rem O que o menu F1 mostra. Se o menu salvou, o valor salvo vence.
if not defined VICTORY_MENU_CONSOLE set "VICTORY_MENU_CONSOLE=series-s"
if not defined VICTORY_MENU_RES set "VICTORY_MENU_RES=1440"
if not defined VICTORY_MENU_DLSS set "VICTORY_MENU_DLSS=quality"
if not defined VICTORY_MENU_FRAMEGEN set "VICTORY_MENU_FRAMEGEN=2"
if not defined VICTORY_MENU_FG_TYPE set "VICTORY_MENU_FG_TYPE=fsr"
if not defined VICTORY_MENU_FPS set "VICTORY_MENU_FPS=30"
if not defined VICTORY_MENU_FILE set "VICTORY_MENU_FILE=%SETFILE%"
if not defined VICTORY_MENU_PLAY set "VICTORY_MENU_PLAY=%REPO%start-lite.bat"
if not defined VICTORY_MENU_ARGS set "VICTORY_MENU_ARGS="

if exist "%SL%\sl.interposer.dll" set "VICTORY_STREAMLINE_DIR=%SL%"
rem O FSR 3 so liga se este caminho existir e os DLLs estiverem la.
if exist "%FX%\amd_fidelityfx_loader_dx12.dll" (
  set "VICTORY_FIDELITYFX_DIR=%FX%"
) else (
  echo [AVISO] DLLs da AMD ausentes - FSR 3 vai ficar desligado.
)

rem Cache e saves separados de outros builds
set "VICTORY_CACHE_DIR=%LOCALAPPDATA%\victory-lite\cache"
set "VICTORY_DATA_DIR=%LOCALAPPDATA%\victory-lite\data"

rem ---- 7. Ajustes de velocidade (utem em todos os PCs) ----------------------
if not defined VICTORY_THIN set "VICTORY_THIN=1"
if not defined VICTORY_JOIN_PARTS set "VICTORY_JOIN_PARTS=8"
if not defined VICTORY_RELAY set "VICTORY_RELAY=2"
if not defined VICTORY_RELAY_COPY set "VICTORY_RELAY_COPY=1"
if not defined VICTORY_WIDE_BACK set "VICTORY_WIDE_BACK=1"
if not defined VICTORY_CARD_REHASH_RUNS set "VICTORY_CARD_REHASH_RUNS=1"
if not defined VICTORY_JOIN_COPIES set "VICTORY_JOIN_COPIES=1"
if not defined VICTORY_CARD_STEPS set "VICTORY_CARD_STEPS=2"
if not defined VICTORY_CARD_AWAKE set "VICTORY_CARD_AWAKE=1"
if not defined VICTORY_CARD_BUFFERS_MIN_KB set "VICTORY_CARD_BUFFERS_MIN_KB=64"
if not defined VICTORY_INDIRECT_WINDOW set "VICTORY_INDIRECT_WINDOW=1"
if not defined VICTORY_INDIRECT_BATCH set "VICTORY_INDIRECT_BATCH=2"
if not defined VICTORY_UPLOAD_AHEAD set "VICTORY_UPLOAD_AHEAD=1"
if not defined VICTORY_SHOW_AFTER set "VICTORY_SHOW_AFTER=1"
if not defined VICTORY_MAP_THREADS set "VICTORY_MAP_THREADS=1"
if not defined VICTORY_WC_NO_BACK set "VICTORY_WC_NO_BACK=1"
if not defined VICTORY_WC_NO_BACK_MIN_KB set "VICTORY_WC_NO_BACK_MIN_KB=1024"
if not defined VICTORY_SOFT_VIEWS set "VICTORY_SOFT_VIEWS=copies"
if not defined VICTORY_TEXTURE_POOL set "VICTORY_TEXTURE_POOL=1"
if not defined VICTORY_RIPE_BLOCKS set "VICTORY_RIPE_BLOCKS=0"
if not defined VICTORY_TEXTURE_NO_WAIT set "VICTORY_TEXTURE_NO_WAIT=1"
if not defined VICTORY_TEXTURE_CATCHUP set "VICTORY_TEXTURE_CATCHUP=0"
if not defined VICTORY_TEXTURE_STAGE_MS set "VICTORY_TEXTURE_STAGE_MS=16"
if not defined VICTORY_LEVELS_ON_DEMAND set "VICTORY_LEVELS_ON_DEMAND=0"
if not defined VICTORY_PRELUDE_UPLOADS set "VICTORY_PRELUDE_UPLOADS=1"
if not defined VICTORY_SHOW_NEW_LATER set "VICTORY_SHOW_NEW_LATER=1"
if not defined VICTORY_POOL_SMALL set "VICTORY_POOL_SMALL=0"
if not defined VICTORY_TABLED_REREAD set "VICTORY_TABLED_REREAD=1"
if not defined VICTORY_QUEUE_HOST_TEXTURES set "VICTORY_QUEUE_HOST_TEXTURES=0"
if not defined VICTORY_HEAP_SYNC_FIRST set "VICTORY_HEAP_SYNC_FIRST=1"
if not defined VICTORY_SYNC_IN_PLACE set "VICTORY_SYNC_IN_PLACE=1"
if not defined VICTORY_SPANS_QUICK set "VICTORY_SPANS_QUICK=1"
if not defined VICTORY_SYNC_FINE set "VICTORY_SYNC_FINE=1"
if not defined VICTORY_HEAP_SYNC_AT_SUBMIT set "VICTORY_HEAP_SYNC_AT_SUBMIT=1"
if not defined VICTORY_AMBIENT set "VICTORY_AMBIENT=0.8"
if not defined VICTORY_AMBIENT_AIR set "VICTORY_AMBIENT_AIR=1.5"
if not defined VICTORY_AMBIENT_SPECULAR set "VICTORY_AMBIENT_SPECULAR=1"
if not defined VICTORY_EARLY_DEPTH set "VICTORY_EARLY_DEPTH=1"
if not defined VICTORY_LEAVE_OUT set "VICTORY_LEAVE_OUT=02384a60fda6f2d0,731a39171b568298"
if not defined VICTORY_PIPELINE_BOOK set "VICTORY_PIPELINE_BOOK=1"
if not defined VICTORY_TEXSPK_PASS_MS set "VICTORY_TEXSPK_PASS_MS=8"
if not defined VICTORY_PASSES_HOT set "VICTORY_PASSES_HOT=1"
if not defined VICTORY_SLOT_EVICT set "VICTORY_SLOT_EVICT=1"
if not defined VICTORY_ALLOCATOR_TRIM set "VICTORY_ALLOCATOR_TRIM=1"
if not defined VICTORY_BUDGET_PACK set "VICTORY_BUDGET_PACK=1"

rem Mouse e teclado
if not defined VICTORY_MNK set "VICTORY_MNK=1"
set "VICTORY_MNK_BINDINGS=%REPO%bindings.ini"

rem ---- 8. Abrir -------------------------------------------------------------
if /i "%~1"=="-check" (
  echo.
  echo Modo verificacao: configuracao OK, jogo nao foi aberto.
  exit /b 0
)
echo.
echo Abrindo o jogo ...
echo.
"%RUNNER%" run "%GAME%" --console series-s --execute
set "rc=%errorlevel%"
if not "%rc%"=="0" (
  echo.
  echo [ERRO] O jogo fechou com o codigo %rc%
  echo Olhe os logs em: %LOCALAPPDATA%\victory\logs
  pause
)
exit /b %rc%
