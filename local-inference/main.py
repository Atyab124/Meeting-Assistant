"""
Local Inference Service - FastAPI application
"""

import os
import tempfile
import logging
from typing import Dict, Any
from fastapi import FastAPI, File, UploadFile, HTTPException, Header, Depends
from fastapi.responses import JSONResponse
from pydantic import BaseModel
import uvicorn

from models import initialize_models, whisper_model, llm_model
from auth import validate_api_key_header

# Configure logging
logging.basicConfig(level=logging.INFO)
logger = logging.getLogger(__name__)

# Initialize FastAPI app
app = FastAPI(
    title="Meeting Assistant - Local Inference Service",
    description="Local service for audio transcription and meeting summarization",
    version="1.0.0"
)

# Pydantic models
class SummarizeRequest(BaseModel):
    transcript: str

class SummarizeResponse(BaseModel):
    summary: str
    actions: list

# Initialize models on startup
@app.on_event("startup")
async def startup_event():
    """Initialize models when the application starts"""
    try:
        initialize_models()
        logger.info("Application started successfully")
    except Exception as e:
        logger.error(f"Failed to initialize application: {e}")
        raise

@app.get("/health")
async def health_check():
    """Health check endpoint"""
    return {"ok": True}

@app.post("/transcribe")
async def transcribe_audio(
    file: UploadFile = File(...),
    x_api_key: str = Header(None)
):
    """
    Transcribe audio/video file to text using Whisper
    """
    # Validate API key
    validate_api_key_header(x_api_key)
    
    # Validate file type
    allowed_extensions = {'.mp3', '.mp4', '.wav', '.m4a', '.avi', '.mov', '.wmv'}
    file_extension = os.path.splitext(file.filename)[1].lower()
    
    if file_extension not in allowed_extensions:
        raise HTTPException(
            status_code=400,
            detail=f"Unsupported file type. Allowed: {', '.join(allowed_extensions)}"
        )
    
    try:
        # Save uploaded file temporarily
        with tempfile.NamedTemporaryFile(delete=False, suffix=file_extension) as temp_file:
            content = await file.read()
            temp_file.write(content)
            temp_file_path = temp_file.name
        
        # Transcribe using Whisper
        transcript = whisper_model.transcribe(temp_file_path)
        
        # Clean up temporary file
        os.unlink(temp_file_path)
        
        return {
            "status": "success",
            "transcript": transcript,
            "filename": file.filename
        }
        
    except Exception as e:
        logger.error(f"Transcription failed: {e}")
        raise HTTPException(status_code=500, detail=f"Transcription failed: {str(e)}")

@app.post("/summarize", response_model=SummarizeResponse)
async def summarize_transcript(
    request: SummarizeRequest,
    x_api_key: str = Header(None)
):
    """
    Summarize transcript and extract action items using local LLM
    """
    # Validate API key
    validate_api_key_header(x_api_key)
    
    # Validate transcript
    if not request.transcript or not request.transcript.strip():
        raise HTTPException(status_code=400, detail="Transcript cannot be empty")
    
    try:
        # Summarize using LLM
        result = llm_model.summarize(request.transcript.strip())
        
        # Validate response format
        if not isinstance(result, dict) or "summary" not in result or "actions" not in result:
            raise HTTPException(status_code=500, detail="Invalid response format from LLM")
        
        return SummarizeResponse(
            summary=result["summary"],
            actions=result["actions"]
        )
        
    except Exception as e:
        logger.error(f"Summarization failed: {e}")
        raise HTTPException(status_code=500, detail=f"Summarization failed: {str(e)}")

@app.exception_handler(Exception)
async def global_exception_handler(request, exc):
    """Global exception handler"""
    logger.error(f"Unhandled exception: {exc}")
    return JSONResponse(
        status_code=500,
        content={"detail": "Internal server error"}
    )

if __name__ == "__main__":
    # Load environment variables
    from dotenv import load_dotenv
    load_dotenv()
    
    # Get configuration from environment
    host = os.getenv("HOST", "0.0.0.0")
    port = int(os.getenv("PORT", 8000))
    
    # Run the application
    uvicorn.run(
        "main:app",
        host=host,
        port=port,
        reload=False,
        log_level="info"
    ) 