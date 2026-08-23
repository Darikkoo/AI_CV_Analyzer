from fastapi import FastAPI, UploadFile, File
from fastapi.middleware.cors import CORSMiddleware
import fitz
import ollama
import json

app = FastAPI()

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

    prompt = f"""
You are an AI CV Analyzer.

Analyze the following CV.

Return ONLY valid JSON.

The JSON must contain:

{{
    "overall_score": number from 0 to 100,
    "summary": "short summary",
    "strengths": ["strength 1", "strength 2"],
    "weaknesses": ["weakness 1", "weakness 2"],
    "skills": ["skill 1", "skill 2"],
    "recommendations": ["recommendation 1", "recommendation 2"],
    "suitable_roles": ["role 1", "role 2"]
}}

CV:

{text}
"""

    response = ollama.chat(
        model="qwen2.5:3b",
        messages=[
            {
                "role": "user",
                "content": prompt
            }
        ]
    )

    ai_text = response["message"]["content"]

    try:
        analysis = json.loads(ai_text)
    except json.JSONDecodeError:
        analysis = {
            "raw_analysis": ai_text
        }

    return {
        "filename": file.filename,
        "text": text,
        "analysis": analysis
    }