from fastapi import FastAPI, UploadFile, File
from fastapi.middleware.cors import CORSMiddleware

import fitz

app = FastAPI()

# CORS
app.add_middleware(
    CORSMiddleware,
    allow_origins=["*"],
    allow_credentials=True,
    allow_methods=["*"],
    allow_headers=["*"],
)


@app.get("/")
def root():
    return {
        "message": "AI CV Analyzer API is running"
    }


@app.post("/analyze-cv")
async def analyze_cv(file: UploadFile = File(...)):
    content = await file.read()

    document = fitz.open(
        stream=content,
        filetype="pdf"
    )

    text = ""

    for page in document:
        text += page.get_text()

    return {
        "filename": file.filename,
        "text": text
    }