@echo off
rem ---------------------------------------------------------------------------
rem  VIctory-NVIDIA-Lite (Dipuuu111) - test launcher
rem  RTX 3050 8 GB / i3-10105 4C-8T / 32 GB / 1080p 75 Hz
rem
rem  Built from source with: cargo build --release --locked -p victory
rem  Console profile: series-s (native 1080p target, the fork's own default).
rem  Cache and saves are kept apart from the other VIctory build.
rem ---------------------------------------------------------------------------
setlocal EnableExtensions
cd /d "%~dp0"

set "REPO=%~dp0"
set "RUNNER=%REPO%target\release\victory.exe"
set "GAME=D:\Jogos\GTAVI\GTA6.Xbox.v1.0.2.1-CYBERLEEK\game_scarlett_master.exe"

if not exist "%RUNNER%" (
  echo victory.exe not built yet. Run: cargo build --release --locked -p victory 1>&2
  pause
  exit /b 2
)
if not exist "%GAME%" (
  echo game_scarlett_master.exe not found: %GAME% 1>&2
  pause
  exit /b 2
)

rem Keep this build's big files away from the other fork's cache and saves.
set "VICTORY_CACHE_DIR=%LOCALAPPDATA%\victory-lite\cache"
set "VICTORY_DATA_DIR=%LOCALAPPDATA%\victory-lite\data"

rem Files already downloaded by the other fork (NVIDIA DLSS / AMD FSR 3).
set "VICTORY_STREAMLINE_DIR=%LOCALAPPDATA%\victory\nvidia-sdk\Streamline\bin\x64"
rem The AMD DLLs are found automatically in %LOCALAPPDATA%\victory\amd-fidelityfx
rem (run scripts\get-amd-fsr.ps1 once). Do not hardcode a machine-specific path.

rem Submission and copy machinery (the tested upstream set).
set "VICTORY_THIN=1"
set "VICTORY_JOIN_PARTS=8"
set "VICTORY_RELAY=2"
set "VICTORY_RELAY_COPY=1"
set "VICTORY_WIDE_BACK=1"
set "VICTORY_CARD_REHASH_RUNS=1"
set "VICTORY_JOIN_COPIES=1"
set "VICTORY_CARD_STEPS=2"
set "VICTORY_CARD_AWAKE=1"
set "VICTORY_CARD_BUFFERS_MIN_KB=64"
set "VICTORY_INDIRECT_WINDOW=1"
set "VICTORY_INDIRECT_BATCH=2"
set "VICTORY_UPLOAD_AHEAD=1"
set "VICTORY_SHOW_AFTER=1"
set "VICTORY_MAP_THREADS=1"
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
set "VICTORY_AMBIENT_SPECULAR=1"
set "VICTORY_EARLY_DEPTH=1"
set "VICTORY_LEAVE_OUT=02384a60fda6f2d0,731a39171b568298"
set "VICTORY_PIPELINE_BOOK=1"

rem Performance switches ported from the updated upstream fork (all on there).
set "VICTORY_TEXSPK_PASS_MS=8"
set "VICTORY_PASSES_HOT=1"
set "VICTORY_SLOT_EVICT=1"
set "VICTORY_ALLOCATOR_TRIM=1"
set "VICTORY_BUDGET_PACK=1"

rem Native mouse + keyboard (mouse = camera, WASD = move). The bundle reads
rem bindings.ini once at startup; edit it and relaunch to change keys.
set "VICTORY_MNK=1"
set "VICTORY_MNK_BINDINGS=%REPO%bindings.ini"

rem DLSS Quality upscaling + AMD FSR 3 frame generation 2x (ported into this
rem fork). The 3050 cannot do DLSS FG, so VICTORY_FRAMEGEN stays off and the
rem FSR path is selected by VICTORY_FSR_FRAMEGEN instead. FSR needs DLSS on.
set "VICTORY_DLSS=1"
set "VICTORY_DLSS_MODE=quality"
set "VICTORY_FRAMEGEN=0"
set "VICTORY_FSR_FRAMEGEN=1"
set "VICTORY_TEXTURE_ROOM_PERCENT=80"
set "VICTORY_FRAME_INTERVAL_US=33333"

"%RUNNER%" run "%GAME%" --console series-s --execute
set "rc=%errorlevel%"
if not "%rc%"=="0" (
  echo.
  echo victory.exe exited with code %rc%
  pause
)
exit /b %rc%
