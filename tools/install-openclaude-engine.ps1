param(
    [Parameter(Mandatory = $true)][string]$EngineDir,
    [Parameter(Mandatory = $true)][string]$NpmCmd,
    [Parameter(Mandatory = $true)][string]$CacheDir,
    [Parameter(Mandatory = $true)][string]$LogFile
)

$ErrorActionPreference = 'Stop'

# The OpenClaude npm package was renamed from @gitlawb/openclaude to
# @twigpine/openclaude. Existing portable installs must be migrated instead of
# just installing the new package next to the old one.
$PackageName = '@twigpine/openclaude'
$LegacyPackageName = '@gitlawb/openclaude'
$NodeModulesDir = Join-Path $EngineDir 'node_modules'
$LegacyScopeDir = Join-Path $NodeModulesDir '@gitlawb'
$PackageJson = Join-Path $EngineDir 'package.json'
$LockFile = Join-Path $EngineDir 'package-lock.json'

New-Item -ItemType Directory -Force -Path $EngineDir | Out-Null
New-Item -ItemType Directory -Force -Path $CacheDir | Out-Null
$logParent = Split-Path -Parent $LogFile
if ($logParent) {
    New-Item -ItemType Directory -Force -Path $logParent | Out-Null
}

function Write-EngineLog([string]$Message) {
    "[$(Get-Date -Format s)] $Message" | Add-Content -Path $LogFile -Encoding UTF8
}

Set-Content -Path $LogFile -Value "[$(Get-Date -Format s)] Starting npm install $PackageName@latest" -Encoding UTF8
Write-EngineLog "EngineDir=$EngineDir"
Write-EngineLog "CacheDir=$CacheDir"
Write-EngineLog "NpmCmd=$NpmCmd"

function Test-LegacyEngine {
    if (Test-Path $LegacyScopeDir) { return $true }
    if ((Test-Path $PackageJson) -and (Select-String -Path $PackageJson -Pattern $LegacyPackageName -SimpleMatch -Quiet)) {
        return $true
    }
    if ((Test-Path $LockFile) -and (Select-String -Path $LockFile -Pattern $LegacyPackageName -SimpleMatch -Quiet)) {
        return $true
    }
    return $false
}

function Write-PortablePackageJson {
    # The engine folder is launcher-managed. A minimal private package.json
    # stops npm from resolving a stale legacy dependency graph.
    # NOTE: written without a BOM - npm expects plain UTF-8 JSON.
    $json = @"
{
  "name": "openclaude-portable",
  "version": "1.0.0",
  "private": true
}
"@
    [System.IO.File]::WriteAllText($PackageJson, $json, (New-Object System.Text.UTF8Encoding($false)))
}

if (Test-LegacyEngine) {
    Write-Host "    Legacy $LegacyPackageName install detected - migrating to $PackageName..."
    Write-EngineLog "Legacy $LegacyPackageName install detected - migrating to $PackageName"
    if (Test-Path $LegacyScopeDir) {
        Write-Host "    Removing old @gitlawb/openclaude engine files (can take a moment on USB)..."
        Remove-Item -Path $LegacyScopeDir -Recurse -Force -ErrorAction SilentlyContinue
        if (Test-Path $LegacyScopeDir) {
            Write-Host "    Warning: old @gitlawb/openclaude folder is locked and could not be removed completely."
            Write-EngineLog "Warning: could not remove $LegacyScopeDir completely"
        }
    }
    if (Test-Path $LockFile) {
        Remove-Item -Path $LockFile -Force -ErrorAction SilentlyContinue
        Write-EngineLog "Removed stale package-lock.json"
    }
    Write-PortablePackageJson
} else {
    $packageJsonOk = $false
    if (Test-Path $PackageJson) {
        try {
            $null = Get-Content -Path $PackageJson -Raw | ConvertFrom-Json
            $packageJsonOk = $true
        } catch {
            Write-EngineLog "package.json is not valid JSON - rewriting it"
        }
    }
    if (-not $packageJsonOk) {
        Write-PortablePackageJson
    }
}

$psi = [System.Diagnostics.ProcessStartInfo]::new()
$psi.FileName = "$env:ComSpec"
$psi.WorkingDirectory = $EngineDir
$npmArgs = "install $PackageName@latest --no-audit --no-fund --loglevel=warn --no-bin-links --cache `"$CacheDir`""
$cmdLine = '""' + $NpmCmd + '" ' + $npmArgs + ' >> "' + $LogFile + '" 2>&1"'
$psi.Arguments = '/d /s /c ' + $cmdLine
$psi.UseShellExecute = $false
$psi.RedirectStandardOutput = $false
$psi.RedirectStandardError = $false
$psi.CreateNoWindow = $true
$process = [System.Diagnostics.Process]::new()
$process.StartInfo = $psi

[void]$process.Start()

$started = Get-Date
$lastSize = 0
while (-not $process.HasExited) {
    Start-Sleep -Seconds 10
    $elapsed = [int]((Get-Date) - $started).TotalSeconds
    $size = 0
    if (Test-Path $LogFile) {
        $size = (Get-Item $LogFile).Length
    }
    $activity = if ($size -gt $lastSize) { 'log updated' } else { 'waiting for npm output' }
    $lastSize = $size
    Write-Host ("    Still installing OpenClaude Engine... {0}s elapsed ({1}). Log: {2}" -f $elapsed, $activity, $LogFile)
}

$process.WaitForExit()
Write-EngineLog "npm exited with code $($process.ExitCode)"

# Report leftovers instead of failing: the engine still works with them present.
if (Test-LegacyEngine) {
    Write-Host "    Warning: legacy @gitlawb/openclaude files are still present and will be retried on the next start."
    Write-EngineLog "Warning: legacy @gitlawb/openclaude files are still present after install"
}

exit $process.ExitCode
