# 🤖 AI CV Analyzer

AI-powered mobile application for analyzing CVs and providing personalized career recommendations.

## 📱 About the Project

AI CV Analyzer is a mobile application that helps users evaluate and improve their CVs using Artificial Intelligence.

The application allows users to upload a CV in PDF format, extract the text, analyze the content and receive recommendations for improving their resume.

## ✨ Features

- 📄 Upload CV in PDF format
- 🔍 Automatic CV text extraction
- 🤖 AI-powered CV analysis
- 📊 CV score and evaluation
- 🎯 ATS compatibility analysis
- 💡 Personalized recommendations
- 🧠 Skills gap analysis
- ✍️ AI-powered CV improvement
- 💼 Career recommendations

## 🛠️ Technologies

### Mobile
- Flutter
- Dart
- Dio
- REST API

### Backend
- Python
- FastAPI
- PyMuPDF

### AI & Machine Learning
- Large Language Models (LLM)
- NLP
- Prompt Engineering
- AI-powered text analysis

### Tools
- Git
- GitHub
- VS Code

## 🏗️ Architecture

```text
Flutter Mobile App
        ↓
      Dio
        ↓
     REST API
        ↓
     FastAPI
        ↓
   PDF Processing
        ↓
     CV Text
        ↓
    AI Analysis
        ↓
Recommendations & Score
🚀 Getting Started
Backend
cd backend


python -m venv venv


source venv/bin/activate


pip install -r requirements.txt


uvicorn main:app --reload

Backend will run on:

http://127.0.0.1:8000
Mobile
cd mobile


flutter pub get


flutter run -d chrome

