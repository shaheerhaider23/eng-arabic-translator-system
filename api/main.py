import os
from pathlib import Path
import torch
from fastapi import FastAPI, HTTPException
from pydantic import BaseModel, Field
from transformers import AutoTokenizer, AutoModelForSeq2SeqLM
from fastapi.middleware.cors import CORSMiddleware

CURRENT_DIR = Path(__file__).resolve().parent

def resolve_model_dir() -> Path:
    env_model_dir = os.getenv("MODEL_DIR")
    if env_model_dir:
        candidate = Path(env_model_dir).expanduser()
        return candidate if candidate.is_absolute() else (CURRENT_DIR / candidate).resolve()

    default_candidates = [
        CURRENT_DIR / "eng_to_arabic" / "datasets" / "deven_ar_finetuned",
        CURRENT_DIR / "en_ar_finetuned",
    ]
    for path in default_candidates:
        if path.exists():
            return path
    return default_candidates[0]

MODEL_DIR = resolve_model_dir()
MAX_NEW_TOKENS = int(os.getenv("MAX_NEW_TOKENS", "128"))

app = FastAPI(title="EN->AR Translator API", version="1.0.0")

app.add_middleware(
    CORSMiddleware,
    allow_origins=["*"],  # restrict in production
    allow_credentials=True,
    allow_methods=["*"],
    allow_headers=["*"],
)

device = "cuda" if torch.cuda.is_available() else "cpu"

try:
    tokenizer = AutoTokenizer.from_pretrained(str(MODEL_DIR))
    model = AutoModelForSeq2SeqLM.from_pretrained(str(MODEL_DIR)).to(device)
    model.eval()
except Exception as e:
    raise RuntimeError(f"Failed to load model from {MODEL_DIR}: {e}")

class TranslateRequest(BaseModel):
    text: str = Field(..., min_length=1, max_length=5000)
    max_new_tokens: int | None = Field(default=None, ge=8, le=512)

class TranslateResponse(BaseModel):
    arabic: str
    device: str

@app.get("/health")
def health():
    return {"status": "ok", "device": device, "model_dir": str(MODEL_DIR)}

@app.post("/translate", response_model=TranslateResponse)
def translate(req: TranslateRequest):
    text = req.text.strip()
    if not text:
        raise HTTPException(status_code=400, detail="Input text is empty.")

    try:
        inputs = tokenizer([text], return_tensors="pt", truncation=True).to(device)
        with torch.no_grad():
            output_ids = model.generate(
                **inputs,
                max_new_tokens=req.max_new_tokens or MAX_NEW_TOKENS,
                num_beams=4,
                early_stopping=True
            )
        arabic = tokenizer.decode(output_ids[0], skip_special_tokens=True)
        return TranslateResponse(arabic=arabic, device=device)
    except Exception as e:
        raise HTTPException(status_code=500, detail=str(e))
