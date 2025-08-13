@echo off
setlocal enabledelayedexpansion

REM Meeting Assistant Local Inference Setup Script for Windows
REM This script sets up the local inference service on Windows

echo 🚀 Setting up Meeting Assistant Local Inference Service...

REM Check Python version
python --version >nul 2>&1
if errorlevel 1 (
    echo ❌ Python not found. Please install Python 3.8+ from https://python.org
    pause
    exit /b 1
)

for /f "tokens=2" %%i in ('python --version 2^>^&1') do set python_version=%%i
echo ✅ Python version: %python_version%

REM Check if Python version is 3.8 or higher
for /f "tokens=1,2 delims=." %%a in ("%python_version%") do (
    set major=%%a
    set minor=%%b
)

if %major% LSS 3 (
    echo ❌ Python 3.8+ required, found %python_version%
    pause
    exit /b 1
)

if %major% EQU 3 (
    if %minor% LSS 8 (
        echo ❌ Python 3.8+ required, found %python_version%
        pause
        exit /b 1
    )
)

REM Create virtual environment
echo 🐍 Creating virtual environment...
if not exist "venv" (
    python -m venv venv
    echo Virtual environment created
) else (
    echo Virtual environment already exists
)

REM Activate virtual environment
echo 🔧 Activating virtual environment...
call venv\Scripts\activate.bat

REM Upgrade pip
echo 📦 Upgrading pip...
python -m pip install --upgrade pip

REM Install requirements
echo 📋 Installing requirements...
pip install -r requirements.txt

REM Set up environment file
echo ⚙️ Setting up environment configuration...
if not exist ".env" (
    copy env.example .env
    echo Please edit .env file with your configuration
) else (
    echo .env file already exists
)

REM Create models directory
echo 📁 Creating models directory...
if not exist "models" mkdir models

REM Download sample model (optional)
echo 🤖 Setting up models...
if not exist "models\README.md" (
    (
        echo # Models Directory
        echo.
        echo Place your LLM models here:
        echo.
        echo ## Option 1: GGUF Models ^(Recommended^)
        echo Download a GGUF model from Hugging Face:
        echo - llama-2-7b-chat.Q4_K_M.gguf
        echo - mistral-7b-instruct-v0.2.Q4_K_M.gguf
        echo - codellama-7b-instruct.Q4_K_M.gguf
        echo.
        echo ## Option 2: Ollama Models
        echo If using Ollama, models will be downloaded automatically:
        echo - ollama pull llama2
        echo - ollama pull mistral
        echo - ollama pull codellama
        echo.
        echo ## Configuration
        echo Update your .env file with the model path or Ollama model name.
    ) > models\README.md
)

REM Set file permissions (Windows equivalent - make .env read-only for current user)
echo 🔒 Setting file permissions...
attrib +R .env

REM Create Windows Service (using NSSM - optional)
echo 🔄 Creating Windows Service configuration...
echo Note: To create a Windows service, you can use NSSM or Task Scheduler
echo.
echo For NSSM installation:
echo 1. Download NSSM from https://nssm.cc/
echo 2. Run as Administrator: nssm install MeetingAssistantLocal
echo 3. Set Application: %CD%\venv\Scripts\python.exe
echo 4. Set App Parameters: -m uvicorn main:app --host 0.0.0.0 --port 8000
echo 5. Set App Directory: %CD%
echo.

REM Create startup script
echo 📝 Creating startup script...
(
    echo @echo off
    echo cd /d "%~dp0"
    echo call venv\Scripts\activate.bat
    echo uvicorn main:app --host 0.0.0.0 --port 8000
    echo pause
) > start_service.bat

echo ✅ Setup completed!
echo.
echo Next steps:
echo 1. Edit .env file with your configuration
echo 2. Download or configure your LLM model
echo 3. Run: start_service.bat
echo 4. Or manually: venv\Scripts\activate.bat ^& uvicorn main:app --host 0.0.0.0 --port 8000
echo 5. Test with: curl http://localhost:8000/health
echo.
echo To start the service: double-click start_service.bat
echo.
echo For ngrok tunnel: ngrok http 8000
echo For Cloudflare tunnel: cloudflared tunnel --url http://localhost:8000
echo.
echo Note: For production deployment, consider using:
echo - Windows Task Scheduler
echo - NSSM for Windows Services
echo - Docker Desktop for Windows
echo.
pause
