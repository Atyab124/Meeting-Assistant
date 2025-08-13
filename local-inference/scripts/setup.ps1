# Meeting Assistant Local Inference Setup Script for Windows (PowerShell)
# This script sets up the local inference service on Windows

param(
    [switch]$SkipService,
    [switch]$Force
)

# Set error action preference
$ErrorActionPreference = "Stop"

Write-Host "🚀 Setting up Meeting Assistant Local Inference Service..." -ForegroundColor Green

# Function to check if command exists
function Test-Command($cmdname) {
    return [bool](Get-Command -Name $cmdname -ErrorAction SilentlyContinue)
}

# Check Python version
if (-not (Test-Command "python")) {
    Write-Host "❌ Python not found. Please install Python 3.8+ from https://python.org" -ForegroundColor Red
    Read-Host "Press Enter to exit"
    exit 1
}

try {
    $pythonVersion = python --version 2>&1
    $versionMatch = $pythonVersion -match "Python (\d+\.\d+)"
    if ($versionMatch) {
        $version = $matches[1]
        Write-Host "✅ Python version: $version" -ForegroundColor Green
        
        # Check if version is 3.8 or higher
        $major, $minor = $version.Split('.')
        if ([int]$major -lt 3 -or ([int]$major -eq 3 -and [int]$minor -lt 8)) {
            Write-Host "❌ Python 3.8+ required, found $version" -ForegroundColor Red
            Read-Host "Press Enter to exit"
            exit 1
        }
    } else {
        Write-Host "❌ Could not determine Python version" -ForegroundColor Red
        exit 1
    }
} catch {
    Write-Host "❌ Error checking Python version: $_" -ForegroundColor Red
    exit 1
}

# Create virtual environment
Write-Host "🐍 Creating virtual environment..." -ForegroundColor Yellow
if (-not (Test-Path "venv")) {
    python -m venv venv
    Write-Host "Virtual environment created" -ForegroundColor Green
} else {
    Write-Host "Virtual environment already exists" -ForegroundColor Yellow
}

# Activate virtual environment
Write-Host "🔧 Activating virtual environment..." -ForegroundColor Yellow
$activateScript = "venv\Scripts\Activate.ps1"
if (Test-Path $activateScript) {
    & $activateScript
} else {
    Write-Host "❌ Could not find virtual environment activation script" -ForegroundColor Red
    exit 1
}

# Upgrade pip
Write-Host "📦 Upgrading pip..." -ForegroundColor Yellow
python -m pip install --upgrade pip

# Install requirements
Write-Host "📋 Installing requirements..." -ForegroundColor Yellow
if (Test-Path "requirements.txt") {
    pip install -r requirements.txt
} else {
    Write-Host "❌ requirements.txt not found" -ForegroundColor Red
    exit 1
}

# Set up environment file
Write-Host "⚙️ Setting up environment configuration..." -ForegroundColor Yellow
if (-not (Test-Path ".env")) {
    if (Test-Path "env.example") {
        Copy-Item "env.example" ".env"
        Write-Host "Please edit .env file with your configuration" -ForegroundColor Yellow
    } else {
        Write-Host "⚠️ env.example not found, creating empty .env file" -ForegroundColor Yellow
        New-Item -ItemType File -Name ".env" | Out-Null
    }
} else {
    Write-Host ".env file already exists" -ForegroundColor Yellow
}

# Create models directory
Write-Host "📁 Creating models directory..." -ForegroundColor Yellow
if (-not (Test-Path "models")) {
    New-Item -ItemType Directory -Name "models" | Out-Null
}

# Create models README
Write-Host "🤖 Setting up models..." -ForegroundColor Yellow
if (-not (Test-Path "models\README.md")) {
    $readmeContent = @"
# Models Directory

Place your LLM models here:

## Option 1: GGUF Models (Recommended)
Download a GGUF model from Hugging Face:
- llama-2-7b-chat.Q4_K_M.gguf
- mistral-7b-instruct-v0.2.Q4_K_M.gguf
- codellama-7b-instruct.Q4_K_M.gguf

## Option 2: Ollama Models
If using Ollama, models will be downloaded automatically:
- ollama pull llama2
- ollama pull mistral
- ollama pull codellama

## Configuration
Update your .env file with the model path or Ollama model name.
"@
    $readmeContent | Out-File -FilePath "models\README.md" -Encoding UTF8
}

# Set file permissions (Windows equivalent)
Write-Host "🔒 Setting file permissions..." -ForegroundColor Yellow
if (Test-Path ".env") {
    $acl = Get-Acl ".env"
    $acl.SetAccessRuleProtection($true, $false)
    Set-Acl ".env" $acl
}

# Create startup script
Write-Host "📝 Creating startup script..." -ForegroundColor Yellow
$startScriptContent = @"
@echo off
cd /d "%~dp0"
call venv\Scripts\activate.bat
uvicorn main:app --host 0.0.0.0 --port 8000
pause
"@
$startScriptContent | Out-File -FilePath "start_service.bat" -Encoding ASCII

# Create PowerShell startup script
$psStartScriptContent = @"
# Meeting Assistant Local Inference Service Starter
Write-Host "Starting Meeting Assistant Local Inference Service..." -ForegroundColor Green
Set-Location $PSScriptRoot
& ".\venv\Scripts\Activate.ps1"
uvicorn main:app --host 0.0.0.0 --port 8000
"@
$psStartScriptContent | Out-File -FilePath "start_service.ps1" -Encoding UTF8

# Create Windows Service configuration (optional)
if (-not $SkipService) {
    Write-Host "🔄 Creating Windows Service configuration..." -ForegroundColor Yellow
    Write-Host "Note: To create a Windows service, you can use NSSM or Task Scheduler" -ForegroundColor Cyan
    Write-Host ""
    Write-Host "For NSSM installation:" -ForegroundColor Cyan
    Write-Host "1. Download NSSM from https://nssm.cc/" -ForegroundColor White
    Write-Host "2. Run as Administrator: nssm install MeetingAssistantLocal" -ForegroundColor White
    Write-Host "3. Set Application: $PWD\venv\Scripts\python.exe" -ForegroundColor White
    Write-Host "4. Set App Parameters: -m uvicorn main:app --host 0.0.0.0 --port 8000" -ForegroundColor White
    Write-Host "5. Set App Directory: $PWD" -ForegroundColor White
    Write-Host ""
}

Write-Host "✅ Setup completed!" -ForegroundColor Green
Write-Host ""
Write-Host "Next steps:" -ForegroundColor Cyan
Write-Host "1. Edit .env file with your configuration" -ForegroundColor White
Write-Host "2. Download or configure your LLM model" -ForegroundColor White
Write-Host "3. Run: .\start_service.bat" -ForegroundColor White
Write-Host "4. Or PowerShell: .\start_service.ps1" -ForegroundColor White
Write-Host "5. Or manually: .\venv\Scripts\Activate.ps1; uvicorn main:app --host 0.0.0.0 --port 8000" -ForegroundColor White
Write-Host "6. Test with: Invoke-WebRequest http://localhost:8000/health" -ForegroundColor White
Write-Host ""
Write-Host "To start the service: double-click start_service.bat or run start_service.ps1" -ForegroundColor Cyan
Write-Host ""
Write-Host "For ngrok tunnel: ngrok http 8000" -ForegroundColor White
Write-Host "For Cloudflare tunnel: cloudflared tunnel --url http://localhost:8000" -ForegroundColor White
Write-Host ""
Write-Host "Note: For production deployment, consider using:" -ForegroundColor Cyan
Write-Host "- Windows Task Scheduler" -ForegroundColor White
Write-Host "- NSSM for Windows Services" -ForegroundColor White
Write-Host "- Docker Desktop for Windows" -ForegroundColor White
Write-Host ""

if (-not $Force) {
    Read-Host "Press Enter to exit"
}
