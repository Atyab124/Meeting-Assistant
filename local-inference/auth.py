"""
Authentication utilities for API key validation
"""

import os
from fastapi import HTTPException, Security, Depends
from fastapi.security import HTTPBearer, HTTPAuthorizationCredentials

# Security scheme for API key
security = HTTPBearer()

def get_api_key() -> str:
    """Get API key from environment variables"""
    api_key = os.getenv("API_KEY")
    if not api_key:
        raise ValueError("API_KEY environment variable not set")
    return api_key

def validate_api_key(credentials: HTTPAuthorizationCredentials = Security(security)) -> str:
    """Validate API key from request header"""
    api_key = get_api_key()
    
    if not credentials:
        raise HTTPException(
            status_code=401,
            detail="API key required",
            headers={"WWW-Authenticate": "Bearer"},
        )
    
    if credentials.credentials != api_key:
        raise HTTPException(
            status_code=401,
            detail="Invalid API key",
            headers={"WWW-Authenticate": "Bearer"},
        )
    
    return credentials.credentials

def validate_api_key_header(x_api_key: str = None) -> str:
    """Validate API key from X-API-KEY header (alternative method)"""
    api_key = get_api_key()
    
    if not x_api_key:
        raise HTTPException(
            status_code=401,
            detail="X-API-KEY header required"
        )
    
    if x_api_key != api_key:
        raise HTTPException(
            status_code=401,
            detail="Invalid API key"
        )
    
    return x_api_key 