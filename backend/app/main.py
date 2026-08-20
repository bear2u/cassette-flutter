from fastapi import FastAPI
from fastapi.middleware.cors import CORSMiddleware
from .config import settings
from .api import health, analyses

app = FastAPI(
    title=settings.app_name,
    version=settings.version,
    description="Local Speech-To-Text Word Alignment & Timestamp Backend for English Cassette App",
)

# Enable CORS for Flutter Mobile / Web / Local testing
app.add_middleware(
    CORSMiddleware,
    allow_origins=["*"],
    allow_credentials=True,
    allow_methods=["*"],
    allow_headers=["*"],
)

app.include_router(health.router)
app.include_router(analyses.router)

if __name__ == "__main__":
    import uvicorn
    uvicorn.run("backend.app.main:app", host="0.0.0.0", port=8000, reload=True)
