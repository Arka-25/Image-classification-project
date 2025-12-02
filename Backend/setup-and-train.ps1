<#
PowerShell helper: setup-and-train.ps1

What it does:
- Verifies `py -3.11` is available (recommended Python version for TensorFlow)
- Creates a `.venv` using Python 3.11
- Installs packages from `requirements.txt` into the venv
- Runs `train.py` using the venv's python

Usage (from repository root):
  cd Backend
  .\setup-and-train.ps1

If Python 3.11 is not installed, the script will print instructions and exit.
#>

Set-StrictMode -Version Latest

function Abort([string]$msg) {
    Write-Host "ERROR: $msg" -ForegroundColor Red
    exit 1
}

Write-Host "Starting setup-and-train helper..."

# Check for Python 3.11 via the py launcher
try {
    $py311 = & py -3.11 --version 2>&1
} catch {
    $py311 = $null
}

if (-not $py311) {
    Write-Host "Python 3.11 was not found via the py launcher." -ForegroundColor Yellow
    Write-Host "Please install Python 3.11 from https://www.python.org/downloads/windows/ and enable 'Add Python to PATH' in the installer." -ForegroundColor Yellow
    Write-Host "Alternatively install via your preferred package manager or use conda with python=3.11." -ForegroundColor Yellow
    Abort "Missing Python 3.11"
}

Write-Host "Using: $py311"

# Ensure we're running from the Backend folder
# Resolve script directory and switch to it (safe even if user runs from elsewhere)
$scriptDir = Split-Path -Parent $MyInvocation.MyCommand.Definition
if ($scriptDir) { Set-Location $scriptDir }

if (-not (Test-Path "requirements.txt")) {
    Write-Host "requirements.txt not found in Backend. Creating default requirements.txt" -ForegroundColor Yellow
    # leave file as-is if missing; the repo already includes a baseline requirements.txt
}

if (-not (Test-Path ".venv")) {
    Write-Host "Creating virtual environment (.venv) using Python 3.11..."
    & py -3.11 -m venv .venv
    if ($LASTEXITCODE -ne 0) { Abort "Failed to create venv with Python 3.11" }
}
if (Test-Path ".venv") {
    Write-Host ".venv ready (created or already existed) — using it"
} else {
    Abort ".venv was not found after creation attempt"
}

$venvPython = Join-Path $scriptDir ".venv\Scripts\python.exe"
if (-not (Test-Path $venvPython)) {
    Abort "Virtualenv python not found at $venvPython"
}

Write-Host "Upgrading pip in venv..."
& $venvPython -m pip install --upgrade pip
if ($LASTEXITCODE -ne 0) { Abort "Failed to upgrade pip" }

Write-Host "Installing dependencies from requirements.txt..."
& $venvPython -m pip install -r requirements.txt
if ($LASTEXITCODE -ne 0) { Abort "Dependency installation failed. If you see errors about 'tensorflow', ensure your Python is 3.11 and your platform is supported." }

Write-Host "Running training script (this may take a while)..."
& $venvPython train.py
if ($LASTEXITCODE -ne 0) { Abort "Training failed" }

Write-Host 'Training finished. Model artifacts should be in the Backend\model folder.' -ForegroundColor Green
