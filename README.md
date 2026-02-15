# 🩺 DiaBuddy Diary  
## AI-Powered Diabetes Management System with RAG-Based LLM

DiaBuddy Diary is a privacy-first, full-stack diabetes management platform that integrates a locally deployed Large Language Model with a Retrieval-Augmented Generation (RAG) pipeline to provide intelligent, contextual, and personalized health assistance.

The system combines structured health tracking with conversational AI to enable continuous diabetes monitoring and grounded medical guidance — without relying on external cloud-based LLM APIs.

---

# 🚀 System Overview

DiaBuddy is built around a modular AI architecture consisting of:

- Local LLM inference
- Semantic embedding-based retrieval
- Vector similarity search
- Secure RESTful backend services
- Cross-platform mobile frontend

The core intelligence layer uses a custom Retrieval-Augmented Generation (RAG) pipeline to improve factual grounding and reduce hallucinations in medical responses.

---

# 🧠 Core AI Stack

## Large Language Model
- Meta Llama 3.1 (8B parameters)
- Deployed locally using Ollama
- 100% offline inference for complete privacy

## Embeddings
- all-mpnet-base-v2 (Sentence Transformers)
- High-quality semantic similarity search
- Dense vector representations for retrieval

## Vector Database
- Qdrant (Dockerized)
- High-performance similarity search
- Persistent vector indexing

---

# 🔄 Retrieval-Augmented Generation (RAG) Pipeline

1. User submits query via mobile app  
2. Query converted into embedding vector  
3. Top-k relevant diabetes knowledge retrieved from vector database  
4. Retrieved context injected into structured prompt  
5. LLM generates grounded, contextual response  

### Design Goals
- Reduce hallucination
- Ensure domain-specific grounding
- Improve contextual personalization
- Maintain privacy through local inference

---

# 🏗 Backend Architecture

Built using Django REST Framework.

### Capabilities:
- RESTful API design
- JWT-based authentication
- Email OTP verification
- User profile & diary management
- Health metrics tracking (glucose, BP, diet, exercise)
- PostgreSQL relational database
- Secure file handling for profile images

The backend orchestrates structured health data with AI inference services.

---

# 📱 Frontend Architecture

Developed using Flutter.

### Features:
- Cross-platform mobile application
- Real-time health metric visualization
- Time-series tracking of medical data
- Structured diary entry system
- Integrated conversational AI interface

---

# 🐳 Infrastructure & Deployment

- Dockerized Qdrant vector database
- Local LLM deployment via Ollama
- PostgreSQL for secure persistent storage
- API testing using Postman

All LLM processing occurs locally to ensure user data sovereignty.

---

# 🔐 Security & Privacy

- No external AI API calls
- Fully local LLM inference
- JWT authentication
- Email OTP verification
- Secure backend data handling

Designed with healthcare data sensitivity in mind.

---

# ✅ Key Features

- 🤖 AI-powered diabetes conversational assistant  
- 📊 Time-series health metrics tracking  
- 📝 Structured diary with intelligent classification  
- 🔐 Secure authentication system  
- 🖼 Profile management with image upload  
- 🛡 Privacy-first AI architecture  

---

# 🛠 Installation Guide

## 1️⃣ Clone Repository

```bash
git clone https://github.com/your-username/diabuddy-diary.git
cd diabuddy-diary
```

## 2️⃣ Run Qdrant (Docker)

```bash
docker run -p 6333:6333 qdrant/qdrant
```

## 3️⃣ Start Ollama & Pull Llama 3.1

```bash
ollama pull llama3.1
ollama run llama3.1
```

## 4️⃣ Run Backend

```bash
cd backend
pip install -r requirements.txt
python manage.py runserver
```

## 5️⃣ Run Flutter App

```bash
cd frontend
flutter pub get
flutter run
```

---

# 📂 Project Structure

```
diabuddy-diary/
│
├── backend/              # Django REST API
├── frontend/             # Flutter mobile app
├── rag_pipeline/         # Custom RAG implementation
├── docker/               # Deployment configs
└── README.md
```

---

# 🎯 Technical Skills Demonstrated

- Retrieval-Augmented Generation (RAG)
- LLM deployment & orchestration
- Vector embeddings & semantic search
- Prompt engineering
- Secure REST API development
- Full-stack mobile integration
- Healthcare-focused AI system design

---

# 📈 Future Improvements

- Continuous glucose prediction model
- Doctor dashboard portal
- Cloud-based deployment option
- Fine-tuned medical LLM
- Automated anomaly detection

---

# 📌 Impact

DiaBuddy Diary demonstrates how open-weight LLMs can be deployed in privacy-sensitive healthcare applications to provide intelligent, grounded, and accessible medical assistance — fully offline.

---

## 👨‍💻 Author

Muhammad Muneeb Zahid  
AI/ML Engineer  
Lahore, Pakistan
