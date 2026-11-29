# VRAM of the first real video card, in MB, for start.bat.
#
# Win32_VideoController.AdapterRAM is a 32-bit field: it reads 4095 MB on a
# card with more than 4 GB. It is only a last resort here, and its cap is
# ignored. nvidia-smi is the driver's own answer; the registry keeps a
# 64-bit size per adapter. The largest sane answer wins.

$candidates = @()

# 1. nvidia-smi, wherever the driver put it.
$smi = Get-Command nvidia-smi -ErrorAction SilentlyContinue
if (-not $smi) {
    foreach ($p in @(
        "$env:ProgramFiles\NVIDIA Corporation\NVSMI\nvidia-smi.exe",
        "$env:SystemRoot\System32\nvidia-smi.exe"
    )) {
        if (Test-Path -LiteralPath $p) { $smi = Get-Item -LiteralPath $p; break }
    }
}
if ($smi) {
    $out = & $smi.Source --query-gpu=memory.total --format=csv,noheader,nounits 2>$null
    foreach ($line in $out) {
        $n = 0
        if ([int]::TryParse(($line -replace '[^0-9]', ''), [ref]$n) -and $n -gt 0) { $candidates += $n }
    }
}

# 2. The registry's 64-bit size per adapter.
foreach ($d in Get-ChildItem 'HKLM:\SYSTEM\CurrentControlSet\Control\Video' -ErrorAction SilentlyContinue) {
    $x = (Get-ItemProperty ($d.PSPath + '\0000') -Name HardwareInformation.qwMemorySize -ErrorAction SilentlyContinue).'HardwareInformation.qwMemorySize'
    if ($x -and $x -gt 0) { $candidates += [math]::Round($x / 1MB) }
}

# 3. AdapterRAM, ignoring the 32-bit cap and empty entries.
foreach ($g in Get-CimInstance Win32_VideoController -ErrorAction SilentlyContinue) {
    $b = [uint64]$g.AdapterRAM
    if ($b -gt 0) {
        $mb = [math]::Round($b / 1MB)
        if ($mb -ne 4095 -and $mb -ne 4096) { $candidates += $mb }
    }
}

if ($candidates.Count -gt 0) {
    ($candidates | Measure-Object -Maximum).Maximum
} else {
    0
}
