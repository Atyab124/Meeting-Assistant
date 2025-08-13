# Windows Setup Guide for Meeting Assistant Local Inference

This guide explains how to set up the Meeting Assistant Local Inference service on Windows machines.

## Prerequisites

1. **Python 3.8 or higher** - Download from [python.org](https://python.org)
2. **PowerShell 5.1 or higher** (included with Windows 10/11)
3. **Git** (optional, for cloning the repository)

## Setup Scripts

We provide two Windows-compatible setup scripts:

### 1. Batch File (setup.bat)
- **File**: `setup.bat`
- **Usage**: Double-click or run from Command Prompt
- **Best for**: Simple setup, basic Windows environments

### 2. PowerShell Script (setup.ps1) - **Recommended**
- **File**: `setup.ps1`
- **Usage**: Right-click → "Run with PowerShell" or run from PowerShell
- **Best for**: Modern Windows environments, better error handling

## Quick Start

### Option 1: PowerShell (Recommended)

1. Open PowerShell as Administrator
2. Navigate to the project directory:
   ```powershell
   cd "path\to\Meeting Assistant\local-inference"
   ```
3. Run the setup script:
   ```powershell
   .\scripts\setup.ps1
   ```

### Option 2: Batch File

1. Open Command Prompt as Administrator
2. Navigate to the project directory:
   ```cmd
   cd "path\to\Meeting Assistant\local-inference"
   ```
3. Run the setup script:
   ```cmd
   scripts\setup.bat
   ```

## What the Setup Scripts Do

Both scripts perform the same tasks:

1. ✅ **Check Python version** (requires 3.8+)
2. 🐍 **Create virtual environment** (`venv` directory)
3. 🔧 **Activate virtual environment**
4. 📦 **Upgrade pip** to latest version
5. 📋 **Install Python requirements** from `requirements.txt`
6. ⚙️ **Set up environment file** (copy `env.example` to `.env`)
7. 📁 **Create models directory** for LLM models
8. 🤖 **Create models README** with setup instructions
9. 🔒 **Set file permissions** for security
10. 📝 **Create startup scripts** (`start_service.bat` and `start_service.ps1`)

## After Setup

### 1. Configure Environment
Edit the `.env` file with your configuration:
```bash
# Example .env file
MODEL_TYPE=gguf  # or ollama
MODEL_PATH=models/llama-2-7b-chat.Q4_K_M.gguf
# Add other configuration as needed
```

### 2. Download Models
Choose one of these options:

#### Option A: GGUF Models (Recommended)
1. Download a GGUF model from Hugging Face:
   - [llama-2-7b-chat.Q4_K_M.gguf](https://huggingface.co/TheBloke/Llama-2-7B-Chat-GGUF)
   - [mistral-7b-instruct-v0.2.Q4_K_M.gguf](https://huggingface.co/TheBloke/Mistral-7B-Instruct-v0.2-GGUF)
   - [codellama-7b-instruct.Q4_K_M.gguf](https://huggingface.co/TheBloke/CodeLlama-7B-Instruct-GGUF)

2. Place the downloaded file in the `models/` directory

#### Option B: Ollama Models
1. Install [Ollama](https://ollama.ai/)
2. Download models:
   ```bash
   ollama pull llama2
   ollama pull mistral
   ollama pull codellama
   ```

### 3. Start the Service

#### Option A: Using Generated Scripts
- **Batch**: Double-click `start_service.bat`
- **PowerShell**: Right-click `start_service.ps1` → "Run with PowerShell"

#### Option B: Manual Start
```powershell
# PowerShell
.\venv\Scripts\Activate.ps1
uvicorn main:app --host 0.0.0.0 --port 8000
```

```cmd
# Command Prompt
venv\Scripts\activate.bat
uvicorn main:app --host 0.0.0.0 --port 8000
```

### 4. Test the Service
```powershell
# PowerShell
Invoke-WebRequest http://localhost:8000/health

# Command Prompt
curl http://localhost:8000/health
```

## Windows-Specific Features

### PowerShell Script Advantages
- **Better error handling** with try-catch blocks
- **Colored output** for better readability
- **Parameter support** (`-SkipService`, `-Force`)
- **Modern Windows scripting** practices

### Batch File Advantages
- **Compatibility** with older Windows versions
- **No execution policy** restrictions
- **Simple and straightforward**

## Troubleshooting

### Execution Policy Error (PowerShell)
If you get an execution policy error:
```powershell
Set-ExecutionPolicy -ExecutionPolicy RemoteSigned -Scope CurrentUser
```

### Python Not Found
1. Ensure Python is installed and added to PATH
2. Try using `python3` instead of `python`
3. Restart your terminal after Python installation

### Virtual Environment Issues
```powershell
# Remove and recreate virtual environment
Remove-Item -Recurse -Force venv
python -m venv venv
```

### Port Already in Use
If port 8000 is busy:
```powershell
# Find process using port 8000
netstat -ano | findstr :8000

# Kill the process (replace PID with actual process ID)
taskkill /PID <PID> /F
```

## Production Deployment

For production use on Windows, consider:

1. **Windows Task Scheduler** - Schedule the service to start on boot
2. **NSSM (Non-Sucking Service Manager)** - Create a Windows service
3. **Docker Desktop for Windows** - Containerized deployment

### NSSM Service Setup
```cmd
# Download NSSM from https://nssm.cc/
nssm install MeetingAssistantLocal
nssm set MeetingAssistantLocal Application "C:\path\to\venv\Scripts\python.exe"
nssm set MeetingAssistantLocal AppParameters "-m uvicorn main:app --host 0.0.0.0 --port 8000"
nssm set MeetingAssistantLocal AppDirectory "C:\path\to\local-inference"
nssm start MeetingAssistantLocal
```

## Differences from Linux Setup

| Feature | Linux (setup.sh) | Windows (setup.bat/ps1) |
|---------|------------------|-------------------------|
| Virtual Environment | `venv/bin/activate` | `venv\Scripts\activate.bat` |
| Service Management | systemd | NSSM/Task Scheduler |
| File Permissions | `chmod 600` | `attrib +R` / ACL |
| Path Separator | `/` | `\` |
| Startup Script | systemd service | batch/PowerShell script |

## Support

If you encounter issues:
1. Check the troubleshooting section above
2. Ensure all prerequisites are met
3. Try running the script as Administrator
4. Check Windows Event Viewer for system errors
