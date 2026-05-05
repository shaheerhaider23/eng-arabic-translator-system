# English to Arabic Translation System

End-to-end English-to-Arabic translation system with three parts:
- FastAPI backend that serves a fine-tuned seq2seq model
- Flutter client app
- Model training notebook and artifacts

## Repository layout
- api/ - FastAPI service that loads the model and exposes REST endpoints
- flutter_app/arabic_translator/arabic_translator/ - Flutter client app
- model/eng_to_arabic/ - Training notebook, datasets, and exported model

## Quick start

### 1) API (FastAPI)

Prereqs:
- Python 3.10+ recommended
- Torch and Transformers (see requirements)

Install and run:
```bash
cd api
python -m venv .venv
source .venv/bin/activate
pip install -r requirments.txt
uvicorn main:app --reload --host 0.0.0.0 --port 8000
```

Health check:
```bash
curl http://localhost:8000/health
```

Translate:
```bash
curl -X POST http://localhost:8000/translate \
  -H "Content-Type: application/json" \
  -d '{"text":"Hello world","max_new_tokens":128}'
```

Environment variables:
- MODEL_DIR: path to the exported model directory. If not set, the API looks for:
  - api/eng_to_arabic/datasets/deven_ar_finetuned
  - api/en_ar_finetuned
- MAX_NEW_TOKENS: default max token count for generation (default: 128)

### 2) Flutter app

Prereqs:
- Flutter SDK 3.8+

Install and run:
```bash
cd flutter_app/arabic_translator/arabic_translator
flutter pub get
flutter run
```

The app calls the API at:
- Web and iOS/macOS: http://localhost:8000
- Android emulator: http://10.0.2.2:8000

Make sure the API is running before testing translations.

### 3) Model training and artifacts

Location:
- model/eng_to_arabic/eng_arab_trasformer.ipynb

Notes:
- Fine-tuning starts from the Helsinki-NLP/opus-mt-en-ar model.
- Training data paths are configured in the notebook under dataset/dev/txt/.
- Exported artifacts are stored under model/eng_to_arabic/datasets/deven_ar_finetuned/.

## API reference

Base URL: http://localhost:8000

Endpoints:
- GET /health
  - Response: {"status":"ok","device":"cpu|cuda","model_dir":"..."}
- POST /translate
  - Body: {"text":"...","max_new_tokens":128}
  - Response: {"arabic":"...","device":"cpu|cuda"}

