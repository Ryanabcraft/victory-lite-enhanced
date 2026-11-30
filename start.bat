@echo off
setlocal EnableExtensions EnableDelayedExpansion
cd /d "%~dp0"

set "REPO=%~dp0"
set "RUNNER=%REPO%target\release\victory.exe"

echo.
echo ==========================================================
echo   victory-lite-enhanced  -  deteccao automatica
echo ==========================================================
echo.

if not exist "%RUNNER%" (
  echo [ERRO] victory.exe nao compilado. Rode:
  echo   cargo build --release --locked -p victory
  pause
  exit /b 2
)

rem ---- 1. Acha o jogo --------------------------------------------------------
set "GAME="
if defined VICTORY_GAME_DIR if exist "%VICTORY_GAME_DIR%\game_scarlett_master.exe" set "GAME=%VICTORY_GAME_DIR%\game_scarlett_master.exe"
if not defined GAME if exist "%REPO%..\GTA6.Xbox.v1.0.2.1-CYBERLEEK\game_scarlett_master.exe" set "GAME=%REPO%..\GTA6.Xbox.v1.0.2.1-CYBERLEEK\game_scarlett_master.exe"
if not defined GAME if exist "%REPO%game_scarlett_master.exe" set "GAME=%REPO%game_scarlett_master.exe"
if not defined GAME if exist "%USERPROFILE%\Downloads\GTA6\game_scarlett_master.exe" set "GAME=%USERPROFILE%\Downloads\GTA6\game_scarlett_master.exe"
if not defined GAME if exist "%REPO%game-path.txt" (
  set "SAVED="
  set /p SAVED=<"%REPO%game-path.txt"
  set "SAVED=!SAVED:"=!"
  if exist "!SAVED!" set "GAME=!SAVED!"
)
if not defined GAME (
  echo Nao achei o jogo. Abrindo a janela do Windows ...
  powershell -NoProfile -STA -Command "Add-Type -AssemblyName System.Windows.Forms; $d = New-Object System.Windows.Forms.OpenFileDialog; $d.Title = 'Selecione game_scarlett_master.exe'; $d.Filter = 'game_scarlett_master.exe|game_scarlett_master.exe|Todos os arquivos|*.*'; if ($d.ShowDialog() -eq [System.Windows.Forms.DialogResult]::OK) { $d.FileName }" > "%TEMP%\victory-game-path.txt" 2>nul
  if exist "%TEMP%\victory-game-path.txt" (
    set /p GAME=<"%TEMP%\victory-game-path.txt"
    del "%TEMP%\victory-game-path.txt" >nul 2>nul
    set "GAME=!GAME:"=!"
  )
)
if not defined GAME (
  echo [ERRO] Nenhum jogo selecionado.
  pause
  exit /b 2
)
if not exist "%GAME%" (
  echo [ERRO] Arquivo nao existe: %GAME%
  pause
  exit /b 2
)
> "%REPO%game-path.txt" echo %GAME%

rem ---- 2. Detecta a placa de video -------------------------------------------
set "GPU=desconhecida"
powershell -NoProfile -Command "(Get-CimInstance Win32_VideoController | Where-Object { $_.Name -notmatch 'Microsoft|Basic|RDP|Remote' } | Select-Object -First 1).Name" > "%TEMP%\victory-gpu.txt" 2>nul
if exist "%TEMP%\victory-gpu.txt" (
  set /p GPU=<"%TEMP%\victory-gpu.txt"
  del "%TEMP%\victory-gpu.txt" >nul 2>nul
)
echo Placa :  !GPU!

set "FAMILY=outra"
if not "!GPU:NVIDIA=!"=="!GPU!" (
  if not "!GPU:RTX=!"=="!GPU!" set "FAMILY=rtx"
  if not "!GPU:GTX=!"=="!GPU!" set "FAMILY=gtx"
)
if not "!GPU:Radeon=!"=="!GPU!" set "FAMILY=amd"
if not "!GPU:Arc=!"=="!GPU!" set "FAMILY=intel"

rem ---- 2b. Detecta a VRAM (MB) e escolhe o DLSS --------------------------------
rem O AdapterRAM do Windows trava em 4095 MB acima de 4 GB; o script pega a
rem maior resposta entre nvidia-smi, registro (64-bit) e AdapterRAM sem o cap.
set "VRAMMB=0"
if exist "%REPO%scripts\detect-vram.ps1" (
  for /f %%v in ('powershell -NoProfile -ExecutionPolicy Bypass -File "%REPO%scripts\detect-vram.ps1" 2^>nul') do set "VRAMMB=%%v"
)
if "!VRAMMB!"=="0" for /f %%v in ('powershell -NoProfile -Command "$v=0; foreach($d in Get-ChildItem 'HKLM:\SYSTEM\CurrentControlSet\Control\Video' -ErrorAction SilentlyContinue){ $x=(Get-ItemProperty ($d.PSPath + '\0000') -Name HardwareInformation.qwMemorySize -ErrorAction SilentlyContinue).'HardwareInformation.qwMemorySize'; if($x -gt $v){$v=$x} }; if($v -gt 0){[math]::Round($v/1MB)}else{0}" 2^>nul') do set "VRAMMB=%%v"
if "!VRAMMB!"=="0" echo VRAM  :  desconhecida
if not "!VRAMMB!"=="0" echo VRAM  :  !VRAMMB! MB
set "DLSSMODE=quality"
if !VRAMMB! GTR 0 if !VRAMMB! LEQ 4096 set "DLSSMODE=performance"
if !VRAMMB! GTR 4096 if !VRAMMB! LEQ 12288 set "DLSSMODE=balanced"

set "RAMGB=0"
for /f %%r in ('powershell -NoProfile -Command "[math]::Round((Get-CimInstance Win32_ComputerSystem).TotalPhysicalMemory/1GB)" 2^>nul') do set "RAMGB=%%r"
echo Memoria: !RAMGB! GB
if !RAMGB! GTR 0 if !RAMGB! LSS 30 echo [AVISO] Abaixo de 32 GB de RAM.

set "SL=%LOCALAPPDATA%\victory\nvidia-sdk\Streamline\bin\x64"
set "FX=%LOCALAPPDATA%\victory\amd-fidelityfx"

rem ---- 3. Configuracao por familia -------------------------------------------
if "!FAMILY!"=="rtx" (
  echo Perfil: RTX - DLSS !DLSSMODE! + FSR 3 2x + 30 FPS
  if not exist "%SL%\sl.interposer.dll" (
    echo Baixando arquivos da NVIDIA ...
    call "%REPO%Get-NVIDIA-DLSS.cmd"
  )
  if not exist "%FX%\amd_fidelityfx_loader_dx12.dll" (
    echo Baixando arquivos da AMD ...
    powershell -NoProfile -ExecutionPolicy Bypass -File "%REPO%scripts\get-amd-fsr.ps1"
  )
  if exist "%SL%\sl.interposer.dll" set "VICTORY_STREAMLINE_DIR=%SL%"
  if exist "%FX%\amd_fidelityfx_loader_dx12.dll" (
    set "VICTORY_FIDELITYFX_DIR=%FX%"
  ) else (
    echo [AVISO] Sem DLLs da AMD, FSR 3 fica desligado.
  )
  set "VICTORY_DLSS=1"
  set "VICTORY_DLSS_MODE=!DLSSMODE!"
  set "VICTORY_FSR_FRAMEGEN=1"
  set "VICTORY_TEXTURE_ROOM_PERCENT=80"
  set "VICTORY_MENU_DLSS=!DLSSMODE!"
  set "VICTORY_MENU_FRAMEGEN=2"
  set "VICTORY_MENU_FG_TYPE=fsr"
) else (
  echo Perfil: !FAMILY! - sem DLSS, sem frame gen, modo Series S
  echo [AVISO] Este fork so faz frame generation em placa com DLSS.
  set "VICTORY_DLSS=0"
  set "VICTORY_FSR_FRAMEGEN=0"
  set "VICTORY_TEXTURE_ROOM_PERCENT=90"
  set "VICTORY_MENU_DLSS=off"
  set "VICTORY_MENU_FRAMEGEN=0"
  set "VICTORY_MENU_FG_TYPE=auto"
)
set "VICTORY_FRAMEGEN=0"
set "VICTORY_FRAME_INTERVAL_US=33333"
set "VICTORY_MENU_CONSOLE=series-s"
set "VICTORY_MENU_RES=1440"
set "VICTORY_MENU_FPS=30"
set "VICTORY_MENU_FILE=%LOCALAPPDATA%\victory-lite\victory-settings.txt"
set "VICTORY_MENU_PLAY=%REPO%start.bat"
set "VICTORY_MENU_ARGS="

rem ---- 4. Ajustes comuns ------------------------------------------------------
set "VICTORY_CACHE_DIR=%LOCALAPPDATA%\victory-lite\cache"
set "VICTORY_DATA_DIR=%LOCALAPPDATA%\victory-lite\data"
set "VICTORY_MNK=1"
set "VICTORY_MNK_BINDINGS=%REPO%bindings.ini"
set "VICTORY_THIN=1"
set "VICTORY_JOIN_PARTS=8"
rem Evita reescritas de titulo ja presentes na imagem carregada.
set "VICTORY_WRITE_SITES=%REPO%scripts\victory-write-sites.txt"
set "VICTORY_RELAY=2"
set "VICTORY_RELAY_COPY=1"
set "VICTORY_WIDE_BACK=1"
set "VICTORY_CARD_REHASH_RUNS=1"
set "VICTORY_JOIN_COPIES=1"
set "VICTORY_CARD_STEPS=2"
rem Not VICTORY_CARD_AWAKE (a compute job between submissions): slower in the game (#771). Set VICTORY_CARD_AWAKE=1 to turn it on.
set "VICTORY_CARD_BUFFERS_MIN_KB=64"
set "VICTORY_INDIRECT_WINDOW=1"
set "VICTORY_INDIRECT_BATCH=2"
set "VICTORY_UPLOAD_AHEAD=1"
set "VICTORY_SHOW_AFTER=1"
set "VICTORY_MAP_THREADS=1"
set "VICTORY_WIDE_THREADS=4"
set "VICTORY_SECTION_MB=2"
set "VICTORY_WC_NO_BACK=1"
set "VICTORY_WC_NO_BACK_MIN_KB=1024"
set "VICTORY_SOFT_VIEWS=copies"
set "VICTORY_TEXTURE_POOL=1"
set "VICTORY_RIPE_BLOCKS=0"
set "VICTORY_TEXTURE_NO_WAIT=1"
set "VICTORY_TEXTURE_CATCHUP=0"
set "VICTORY_TEXTURE_STAGE_MS=16"
set "VICTORY_LEVELS_ON_DEMAND=0"
set "VICTORY_PRELUDE_UPLOADS=1"
set "VICTORY_SHOW_NEW_LATER=1"
set "VICTORY_POOL_SMALL=0"
set "VICTORY_TABLED_REREAD=1"
set "VICTORY_QUEUE_HOST_TEXTURES=0"
set "VICTORY_HEAP_SYNC_FIRST=1"
set "VICTORY_SYNC_IN_PLACE=1"
set "VICTORY_SPANS_QUICK=1"
set "VICTORY_SYNC_FINE=1"
set "VICTORY_HEAP_SYNC_AT_SUBMIT=1"
set "VICTORY_AMBIENT=0.8"
set "VICTORY_AMBIENT_AIR=1.5"
rem VICTORY_AMBIENT_SPECULAR off: its stand-in reflections took garbage colours (2026-11-28); F1 turns it on.
set "VICTORY_EARLY_DEPTH=1"
set "VICTORY_LEAVE_OUT=02384a60fda6f2d0,731a39171b568298"
set "VICTORY_PIPELINE_BOOK=1"
rem 12 makers at normal priority, no slow limit: finish the cold library before the world.
set "VICTORY_PIPELINE_WORKERS=12"
set "VICTORY_PIPELINE_LOWEST=0"
set "VICTORY_PIPELINE_SLOW=0"
rem Buffers of 64 KiB made ahead: 512 (not the upstream 4096) on 8 GB of VRAM.
set "VICTORY_BUFFERS_AHEAD=512"
set "VICTORY_TEXSPK_PASS_MS=8"
set "VICTORY_PASSES_HOT=1"
set "VICTORY_SLOT_EVICT=1"
set "VICTORY_ALLOCATOR_TRIM=1"
set "VICTORY_BUDGET_PACK=1"

if /i "%~1"=="-check" (
  echo.
  echo Verificacao OK. Jogo nao foi aberto.
  exit /b 0
)
echo.
echo Aquecendo pipelines usados ...
"%RUNNER%" warm --used
echo.
echo Abrindo o jogo ...
echo.
"%RUNNER%" run "%GAME%" --console series-s --execute
set "rc=%errorlevel%"
if not "%rc%"=="0" (
  echo.
  echo [ERRO] O jogo fechou com o codigo %rc%
  echo Logs: %LOCALAPPDATA%\victory\logs
  pause
)
exit /b %rc%
