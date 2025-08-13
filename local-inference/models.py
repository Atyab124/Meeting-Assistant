"""
Model management for Whisper transcription and LLM summarization
"""

import os
import json
import logging
from typing import Optional, Dict, Any
import whisper
import requests
from llama_cpp import Llama

logger = logging.getLogger(__name__)

class WhisperModel:
    """Whisper model wrapper for audio transcription"""
    
    def __init__(self, model_name: str = "tiny"):
        self.model_name = model_name
        self.model = None
        self._load_model()
    
    def _load_model(self):
        """Load Whisper model"""
        try:
            logger.info(f"Loading Whisper model: {self.model_name}")
            self.model = whisper.load_model(self.model_name)
            logger.info(f"Whisper model {self.model_name} loaded successfully")
        except Exception as e:
            logger.error(f"Failed to load Whisper model: {e}")
            raise
    
    def transcribe(self, audio_path: str) -> str:
        """Transcribe audio file to text"""
        try:
            logger.info(f"Transcribing audio file: {audio_path}")
            result = self.model.transcribe(audio_path)
            transcript = result["text"].strip()
            logger.info(f"Transcription completed, length: {len(transcript)} characters")
            return transcript
        except Exception as e:
            logger.error(f"Transcription failed: {e}")
            raise

class LLMModel:
    """LLM wrapper for summarization and action extraction"""
    
    def __init__(self, model_path: Optional[str] = None, ollama_model: Optional[str] = None, 
                 ollama_url: str = "http://localhost:11434"):
        self.model_path = model_path
        self.ollama_model = ollama_model
        self.ollama_url = ollama_url
        self.model = None
        
        if model_path:
            self._load_llama_model()
        elif ollama_model:
            self._test_ollama_connection()
        else:
            raise ValueError("Either model_path or ollama_model must be provided")
    
    def _load_llama_model(self):
        """Load llama-cpp-python model"""
        try:
            logger.info(f"Loading LLM model from: {self.model_path}")
            self.model = Llama(
                model_path=self.model_path,
                n_ctx=2048,
                n_threads=os.cpu_count(),
                verbose=False
            )
            logger.info("LLM model loaded successfully")
        except Exception as e:
            logger.error(f"Failed to load LLM model: {e}")
            raise
    
    def _test_ollama_connection(self):
        """Test Ollama connection"""
        try:
            response = requests.get(f"{self.ollama_url}/api/tags")
            if response.status_code == 200:
                logger.info(f"Ollama connection successful, model: {self.ollama_model}")
            else:
                raise Exception(f"Ollama API returned status {response.status_code}")
        except Exception as e:
            logger.error(f"Failed to connect to Ollama: {e}")
            raise
    
    def _call_ollama(self, prompt: str) -> str:
        """Call Ollama API"""
        try:
            payload = {
                "model": self.ollama_model,
                "prompt": prompt,
                "stream": False,
                "options": {
                    "temperature": float(os.getenv("TEMPERATURE", 0.1)),
                    "top_p": float(os.getenv("TOP_P", 0.9)),
                    "num_predict": int(os.getenv("MAX_TOKENS", 2048))
                }
            }
            
            response = requests.post(f"{self.ollama_url}/api/generate", json=payload)
            if response.status_code == 200:
                return response.json()["response"]
            else:
                raise Exception(f"Ollama API error: {response.status_code}")
        except Exception as e:
            logger.error(f"Ollama API call failed: {e}")
            raise
    
    def _call_llama(self, prompt: str) -> str:
        """Call local llama-cpp-python model"""
        try:
            response = self.model(
                prompt,
                max_tokens=int(os.getenv("MAX_TOKENS", 2048)),
                temperature=float(os.getenv("TEMPERATURE", 0.1)),
                top_p=float(os.getenv("TOP_P", 0.9)),
                stop=["```", "Human:", "Assistant:"]
            )
            return response["choices"][0]["text"].strip()
        except Exception as e:
            logger.error(f"LLM inference failed: {e}")
            raise
    
    def summarize(self, transcript: str) -> Dict[str, Any]:
        """Summarize transcript and extract action items"""
        try:
            from prompts import SUMMARIZE_PROMPT
            
            prompt = SUMMARIZE_PROMPT.format(transcript=transcript)
            
            if self.model_path:
                response = self._call_llama(prompt)
            else:
                response = self._call_ollama(prompt)
            
            # Clean response and parse JSON
            response = response.strip()
            if response.startswith("```json"):
                response = response[7:]
            if response.endswith("```"):
                response = response[:-3]
            
            response = response.strip()
            
            try:
                result = json.loads(response)
                logger.info("Successfully parsed LLM response")
                return result
            except json.JSONDecodeError as e:
                logger.error(f"Failed to parse JSON response: {e}")
                logger.error(f"Raw response: {response}")
                # Return fallback response
                return {
                    "summary": "Failed to parse LLM response",
                    "actions": []
                }
                
        except Exception as e:
            logger.error(f"Summarization failed: {e}")
            raise

# Global model instances
whisper_model = None
llm_model = None

def initialize_models():
    """Initialize global model instances"""
    global whisper_model, llm_model
    
    # Initialize Whisper
    whisper_model_name = os.getenv("WHISPER_MODEL", "tiny")
    whisper_model = WhisperModel(whisper_model_name)
    
    # Initialize LLM
    model_path = os.getenv("LLM_MODEL_PATH")
    ollama_model = os.getenv("OLLAMA_MODEL_NAME")
    ollama_url = os.getenv("OLLAMA_BASE_URL", "http://localhost:11434")
    
    llm_model = LLMModel(
        model_path=model_path,
        ollama_model=ollama_model,
        ollama_url=ollama_url
    )
    
    logger.info("All models initialized successfully") 