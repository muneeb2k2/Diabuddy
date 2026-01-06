"""
Backend integration examples for your RAG pipeline.
Includes:
  1) Django REST endpoint (views + urls) that returns chat responses
  2) FastAPI example (single-file) for quick deployments

Assumptions:
 - You already have the saved FAISS index folder `rag_faiss_index` created earlier.
 - You have a working embedding model (sentence-transformers/all-MiniLM-L6-v2).
 - You have a generator LLM available (either local via `transformers` or via HF Inference).

Install required packages (recommended):
    pip install django djangorestframework langchain langchain-community langchain-huggingface sentence-transformers faiss-cpu transformers torch

Adjust model names or tokens as needed.

"""


from typing import List
import os

# Put this file inside your Django app (e.g., "chatbot/rag_loader.py")

# Loading in module-level scope means it's loaded once when the server starts.
# Change the paths / model names to match your environment.

def load_retriever(faiss_dir: str = "rag_faiss_index"):
    """Load FAISS index and return a LangChain retriever."""
    # Lazy import to avoid slowing Django startup too much if not used immediately
    from langchain_huggingface import HuggingFaceEmbeddings
    from langchain_community.vectorstores import FAISS

    embedding_model = HuggingFaceEmbeddings(model_name="sentence-transformers/all-MiniLM-L6-v2")
    vectorstore = FAISS.load_local(faiss_dir, embedding_model, allow_dangerous_deserialization=True)
    retriever = vectorstore.as_retriever(search_kwargs={"k": 5})
    return retriever


# Example LLM wrapper using transformers pipeline and LangChain's HuggingFacePipeline
def load_llm_transformers(model_name: str = "meta-llama/Llama-2-7b-chat-hf", device: int = 0):
    """Create a HuggingFace text-generation pipeline and wrap it for LangChain.

    NOTE: replace `model_name` with a model you can run or an API-backed model.
    If you use an API (Hugging Face Inference API), adapt accordingly.
    """
    from transformers import AutoTokenizer, AutoModelForCausalLM, pipeline
    from langchain import HuggingFacePipeline

    # Load tokenizer + model (this will be large for LLaMA; use smaller model for testing)
    tokenizer = AutoTokenizer.from_pretrained(model_name, use_fast=True)
    model = AutoModelForCausalLM.from_pretrained(model_name, device_map="auto", torch_dtype="auto")

    gen_pipe = pipeline(
        "text-generation",
        model=model,
        tokenizer=tokenizer,
        max_length=512,
        do_sample=True,
        temperature=0.2,
        top_p=0.95,
        repetition_penalty=1.1,
    )

    llm = HuggingFacePipeline(pipeline=gen_pipe)
    return llm


# Convenience function: build a RetrievalQA chain
def build_qa_chain(retriever, llm):
    from langchain.chains import RetrievalQA

    qa = RetrievalQA.from_chain_type(
        llm=llm,
        chain_type="stuff",  # simple concatenate -> prompt -> llm
        retriever=retriever,
        return_source_documents=True,
    )
    return qa


# ---------------------------
# 2) Django integration
# ---------------------------
# Example: create a DRF APIView that answers chat messages using your RAG components.

# File: chatbot/views.py
from rest_framework.views import APIView
from rest_framework.response import Response
from rest_framework import status

# Keep singletons at module level so they load once with the process
try:
    RETRIEVER = load_retriever("rag_faiss_index")
except Exception as e:
    # if the index path isn't found at import time, set to None and lazy-load in the view
    RETRIEVER = None

LLM_CHAIN = None

class RagChatAPIView(APIView):
    """POST /api/chat/  {"message": "..."}

    Response: {"answer": "...", "sources": [ ... ]}
    """

    def post(self, request):
        global RETRIEVER, LLM_CHAIN
        user_message = request.data.get("message")
        if not user_message:
            return Response({"error": "message required"}, status=status.HTTP_400_BAD_REQUEST)

        # Lazy load if initial import failed or to defer heavy model init
        if RETRIEVER is None:
            try:
                RETRIEVER = load_retriever("rag_faiss_index")
            except Exception as e:
                return Response({"error": f"Failed to load retriever: {e}"}, status=500)

        if LLM_CHAIN is None:
            try:
                llm = load_llm_transformers(model_name=os.getenv("RAG_LLM_MODEL", "meta-llama/Llama-2-7b-chat-hf"))
                LLM_CHAIN = build_qa_chain(RETRIEVER, llm)
            except Exception as e:
                return Response({"error": f"Failed to load LLM: {e}"}, status=500)

        # Query the chain
        try:
            result = LLM_CHAIN.run(user_message)
            # If using RetrievalQA with return_source_documents=True, call directly
            # result = LLM_CHAIN({"query": user_message})
            # answer = result["result"]; sources = result["source_documents"]

            return Response({"answer": result})
        except Exception as e:
            return Response({"error": f"Generation error: {e}"}, status=500)

# File: chatbot/urls.py
# from django.urls import path
# from .views import RagChatAPIView
# urlpatterns = [path("api/chat/", RagChatAPIView.as_view(), name="rag-chat-api")]

# ---------------------------
# 3) FastAPI single-file example
# ---------------------------
# Save as rag_fastapi.py and run: uvicorn rag_fastapi:app --host 0.0.0.0 --port 8000

from fastapi import FastAPI, HTTPException
from pydantic import BaseModel

class ChatRequest(BaseModel):
    message: str

app = FastAPI()

# Module-level singletons (lazy initialized)
FASTAPI_RETRIEVER = None
FASTAPI_QA_CHAIN = None

@app.on_event("startup")
async def startup_event():
    # Optionally pre-load retriever here (skips slow first request)
    global FASTAPI_RETRIEVER
    try:
        FASTAPI_RETRIEVER = load_retriever("rag_faiss_index")
    except Exception:
        FASTAPI_RETRIEVER = None

@app.post("/chat")
async def chat(req: ChatRequest):
    global FASTAPI_RETRIEVER, FASTAPI_QA_CHAIN
    if FASTAPI_RETRIEVER is None:
        try:
            FASTAPI_RETRIEVER = load_retriever("rag_faiss_index")
        except Exception as e:
            raise HTTPException(status_code=500, detail=f"Failed to load retriever: {e}")

    if FASTAPI_QA_CHAIN is None:
        try:
            llm = load_llm_transformers(model_name=os.getenv("RAG_LLM_MODEL", "meta-llama/Llama-2-7b-chat-hf"))
            FASTAPI_QA_CHAIN = build_qa_chain(FASTAPI_RETRIEVER, llm)
        except Exception as e:
            raise HTTPException(status_code=500, detail=f"Failed to load LLM: {e}")

    try:
        # Use chain directly for richer outputs
        out = FASTAPI_QA_CHAIN({"query": req.message})
        # out: dict with keys: 'result' and 'source_documents' when using return_source_documents=True
        return {
            "answer": out.get("result") if isinstance(out, dict) else out,
            "sources": [doc.metadata for doc in out.get("source_documents", [])] if isinstance(out, dict) else [],
        }
    except Exception as e:
        raise HTTPException(status_code=500, detail=f"Generation failed: {e}")


# ---------------------------
# 4) Notes & tips
# ---------------------------
# - For production, run your Django app with Gunicorn + workers or use FastAPI with uvicorn/gunicorn. Keep in mind RAM and GPU requirements for big models.
# - If you cannot host a large LLM on your backend, consider using the Hugging Face Inference API or OpenAI and use a small local model for dev-testing.
# - Prompt engineering: wrap retrieved docs + user message in a clear prompt. LangChain's RetrievalQA does that for you; you can customize the prompt template in more advanced chains.
# - Caching: cache LLM instances and retriever. Re-loading the FAISS index on every request will be slow.
# - Security: validate/sanitize user inputs and set rate limits.

# ---------------------------
# 5) Minimal requirements.txt snippet
# ---------------------------
# django
# djangorestframework
# langchain
# langchain-community
# langchain-huggingface
# sentence-transformers
# faiss-cpu
# transformers
# torch
