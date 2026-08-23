import ollama
import json


def analyze_cv(cv_text: str):

    prompt = f"""
You are a professional CV analyzer.

Analyze the CV below and return ONLY valid JSON.

Required format:

{{
    "overall_score": 0,
    "summary": "",
    "skills": [],
    "strengths": [],
    "weaknesses": [],
    "recommendations": [],
    "suitable_roles": [
        {{
            "role": "",
            "match": 0
        }}
    ]
}}

Rules:

- overall_score must be between 0 and 100.
- match must be between 0 and 100.
- Identify technical and professional skills.
- Give realistic strengths and weaknesses.
- Give actionable recommendations.
- Suggest suitable job roles based only on the CV.
- Do not invent experience.

CV:

{cv_text}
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

    content = response["message"]["content"]

    return json.loads(content)


