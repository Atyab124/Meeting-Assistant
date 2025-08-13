#!/bin/bash

# Meeting Assistant Local Inference Setup Script
# This script sets up the local inference service

set -e

echo "🚀 Setting up Meeting Assistant Local Inference Service..."

# Check Python version
python_version=$(python3 --version 2>&1 | grep -oP '\d+\.\d+')
required_version="3.8"

if [ "$(printf '%s\n' "$required_version" "$python_version" | sort -V | head -n1)" != "$required_version" ]; then
    echo "❌ Python 3.8+ required, found $python_version"
    exit 1
fi

echo "✅ Python version: $python_version"

# Create virtual environment
echo "🐍 Creating virtual environment..."
if [ ! -d "venv" ]; then
    python3 -m venv venv
    echo "Virtual environment created"
else
    echo "Virtual environment already exists"
fi

# Activate virtual environment
echo "🔧 Activating virtual environment..."
source venv/bin/activate

# Upgrade pip
echo "📦 Upgrading pip..."
pip install --upgrade pip

# Install requirements
echo "📋 Installing requirements..."
pip install -r requirements.txt

# Set up environment file
echo "⚙️ Setting up environment configuration..."
if [ ! -f .env ]; then
    cp env.example .env
    echo "Please edit .env file with your configuration"
else
    echo ".env file already exists"
fi

# Create models directory
echo "📁 Creating models directory..."
mkdir -p models

# Download sample model (optional)
echo "🤖 Setting up models..."
if [ ! -f "models/README.md" ]; then
    cat > models/README.md <<EOF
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
EOF
fi

# Set permissions
echo "🔒 Setting permissions..."
chmod 600 .env

# Create systemd service (optional)
echo "🔄 Creating systemd service..."
sudo tee /etc/systemd/system/meeting-assistant-local.service > /dev/null <<EOF
[Unit]
Description=Meeting Assistant Local Inference
After=network.target

[Service]
Type=simple
User=$USER
WorkingDirectory=$(pwd)
Environment=PATH=$(pwd)/venv/bin
ExecStart=$(pwd)/venv/bin/uvicorn main:app --host 0.0.0.0 --port 8000
Restart=always
RestartSec=10

[Install]
WantedBy=multi-user.target
EOF

# Enable service
sudo systemctl enable meeting-assistant-local.service

echo "✅ Setup completed!"
echo ""
echo "Next steps:"
echo "1. Edit .env file with your configuration"
echo "2. Download or configure your LLM model"
echo "3. Run: source venv/bin/activate && uvicorn main:app --host 0.0.0.0 --port 8000"
echo "4. Test with: curl http://localhost:8000/health"
echo ""
echo "To start the service: sudo systemctl start meeting-assistant-local"
echo "To stop the service: sudo systemctl stop meeting-assistant-local"
echo "To view logs: sudo journalctl -u meeting-assistant-local -f"
echo ""
echo "For ngrok tunnel: ngrok http 8000"
echo "For Cloudflare tunnel: cloudflared tunnel --url http://localhost:8000" 