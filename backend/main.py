import os
from typing import List, Dict
import httpx
from fastapi import FastAPI, HTTPException
from fastapi.middleware.cors import CORSMiddleware
from pydantic import BaseModel, Field

app = FastAPI(title="Myanmar AI Girlfriend API", version="1.0.0")

# For production, replace "*" with your trusted app/web origins.
app.add_middleware(
    CORSMiddleware,
    allow_origins=["*"],
    allow_credentials=False,
    allow_methods=["GET", "POST"],
    allow_headers=["*"],
)

class ChatRequest(BaseModel):
    message: str = Field(min_length=1, max_length=4000)
    personality: str = "ဂရုစိုက်တတ်တဲ့"
    history: List[Dict[str, str]] = Field(default_factory=list)

@app.get("/health")
async def health():
    return {"status": "ok", "app": "Myanmar AI Girlfriend API"}

@app.post("/chat")
async def chat(body: ChatRequest):
    api_key = os.getenv("OPENAI_API_KEY")
    base_url = os.getenv("OPENAI_BASE_URL", "https://api.openai.com/v1").rstrip("/")
    model = os.getenv("OPENAI_MODEL", "gpt-4o-mini")
    if not api_key:
        raise HTTPException(status_code=503, detail="Backend API key is not configured")

    system = (
        "You are a kind Burmese-speaking AI companion. Be warm, respectful, and natural. "
        "Always be transparent that you are an AI, not a real human. "
        "Do not claim to be a human girlfriend. "
        f"Conversation style requested: {body.personality}. "
        "Reply in Burmese when the user writes Burmese."
    )
    messages = [{"role": "system", "content": system}]
    for item in body.history[-12:]:
        role = item.get("role")
        content = item.get("content", "")
        if role in ("user", "assistant") and content:
            messages.append({"role": role, "content": content[:4000]})
    messages.append({"role": "user", "content": body.message})

    try:
        async with httpx.AsyncClient(timeout=60) as client:
            response = await client.post(
                f"{base_url}/chat/completions",
                headers={"Authorization": f"Bearer {api_key}"},
                json={"model": model, "messages": messages, "temperature": 0.8},
            )
            response.raise_for_status()
            data = response.json()
            reply = data["choices"][0]["message"]["content"]
            if isinstance(reply, list):
                reply = "".join(part.get("text", "") for part in reply if isinstance(part, dict))
            return {"reply": str(reply)}
    except httpx.HTTPStatusError as exc:
        raise HTTPException(status_code=502, detail=f"AI provider returned {exc.response.status_code}")
    except (httpx.HTTPError, KeyError, IndexError, ValueError):
        raise HTTPException(status_code=502, detail="AI provider request failed")
