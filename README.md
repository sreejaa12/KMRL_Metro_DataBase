# KMRL_Metro_DataBase

KMRL_Metro_DataBase is a document-management and routing project built for Kochi Metro (KMRL). The system allows metro staff to upload operational documents and automatically extracts text, generates AI summaries, and routes notifications to relevant roles (ground staff, manager, loco pilot, etc.) based on the document contents. This repository contains the Flutter mobile app, serverless functions, LLM integration and supporting scripts used to run the extraction, summarization and routing pipeline.

---

## Key features

- Role-based login for staff such as groundstaff, manager, loco pilot, and other operational roles.
- Document upload (images, PDFs) from the app or web portal.
- Automatic OCR/text extraction from uploaded documents.
- AI summarization of document contents using models (BART / mBART, custom HF LLM, and Gemini API).
- Intelligent routing: documents are auto-classified and notifications are sent to the relevant role(s) based on the summarized content.
- Store original documents and extracted text in Firebase Storage / Firestore for audit and traceability.

---

## Tech stack

- Frontend: Flutter (Android / iOS)
- Backend: Firebase (Authentication, Cloud Firestore, Cloud Storage, Cloud Functions)
- AI / LLMs: BART, mBART, custom LLM deployed on Hugging Face, Google Gemini API (for optional summarization/assistant flows)
- Additional libraries & tools: Hugging Face Hub, Transformers, SentencePiece (for mBART), PyTorch or appropriate runtime for model inference

---

## Folder structure (recommended / example)

- /app - Flutter application source
  - /lib - Dart source files
  - /android, /ios - platform directories
- /functions - Firebase Cloud Functions or serverless handlers (document ingestion, routing logic, webhooks)
- /models - model config, tokenizer files, scripts to call external LLMs (Hugging Face, Gemini)
- /scripts - helper scripts (deployment, local testing, preprocessing)
- /docs - operational documents, diagrams, API specs
- README.md - this file

Adjust paths to your repo layout if your tree differs.

---

## Environment and API keys

Create a secure .env (or use Firebase environment config) with at least the following keys:

- GEMINI_API_KEY - (optional) Key for Google Gemini API usage
- HUGGINGFACE_API_TOKEN - for accessing Hugging Face-hosted custom LLM (inference API)
- FIREBASE_CONFIG - or use `firebase login` and `firebase use` for project credentials

Do NOT commit secrets to the repository. Use environment variables or Firebase config.

---

## Installation & local development

1) Flutter app (app/):

- Install Flutter: https://flutter.dev/docs/get-started/install
- From repository root: 
  - cd app
  - flutter pub get
  - flutter run -d <device>

Common Flutter commands:

- flutter pub get - install packages- flutter build apk --release - build Android release- flutter build ios - build iOS app

2) Firebase (functions/):

- Install Firebase CLI: `npm install -g firebase-tools`
- Login and initialize for your project:
  - firebase login
  - firebase init functions firestore hosting storage (select features you use)
- Deploy functions:
  - firebase deploy --only functions,firestore,storage

3) Python AI helpers (if used) or model runners (models/):

- Create virtual environment: `python -m venv .venv && source .venv/bin/activate` (mac/linux) or `.venv\Scripts\activate` (Windows)
- Install dependencies: `pip install -r requirements.txt`

Run local server for testing (example):
- uvicorn functions.api:app --reload --port 8000

---

## Packages (suggested / commonly used)

Flutter dependencies (examples):
- firebase_core
- firebase_auth
- cloud_firestore
- firebase_storage
- google_sign_in
- provider (or riverpod / bloc)
- image_picker
- dio or http

Node / Firebase functions (examples):
- firebase-admin
- firebase-functions
- @google-cloud/storage
- axios or node-fetch (for HTTP requests to LLM APIs)

Python / model runner (examples):
- transformers
- sentencepiece
- huggingface-hub
- torch
- fastapi

---

## Document ingestion & processing flow (conceptual)

1. User logs in (role-aware) and uploads a document from the app.
2. The app uploads file to Firebase Storage and triggers a Cloud Function (onFinalize).
3. Cloud Function downloads the file and runs OCR/text extraction (Tesseract, Google Vision API, or a cloud OCR service).
4. Extracted raw text is sent to the AI summarization pipeline: either
   - local/custom model (BART / mBART) hosted via the models/ runner or Hugging Face Inference API (custom LLM), or
   - Google Gemini API for additional summarization/assistant capabilities.
5. The summarizer produces a short summary and metadata (document type, priority, named entities).
6. Routing logic in Cloud Functions maps the document metadata/summary to roles (groundstaff, manager, loco pilot, safety team).
7. Notifications are sent (Firebase Cloud Messaging, email, or other channels) and the summary + link to the original document are stored in Firestore for auditing.

---

## Example API endpoints (illustrative)

- POST /uploadDocument - upload metadata or pointer to file (used by Flutter app)
- GET /documents/{id} - fetch document summary + link to asset
- POST /summarize - send text or URL for summarization (internal)
Implementations may vary; adapt the endpoints to your serverless function layout.

---

## Deployment notes

- Use Firebase Hosting + Functions for a simple serverless stack.
- For heavy LLM inference, prefer a managed inference endpoint (Hugging Face, Vertex AI) or deploy a model runner on a GPU-enabled service.
- Monitor costs for Gemini / Hugging Face inference calls and optimize by batching or caching summaries.

---

## Contributing

Contributions welcome. Suggested workflow:
- Fork the repo
- Create a feature branch: `git checkout -b feat/some-feature`
- Make changes and push to your fork
- Open a pull request with a clear description and tests if applicable

---

## Security & privacy

- Documents may contain sensitive operational data. Limit access via Firebase security rules and role-based authorization.
- Ensure proper retention and deletion policies are in place and comply with KMRL data policies.

---

## References & further reading

- Flutter: https://flutter.dev
- Firebase: https://firebase.google.com
- Hugging Face Inference API: https://huggingface.co/docs/api/inference
- Google Gemini: https://developers.google.com/learn/

---

## License

Specify a license for your project (e.g., MIT) or update as required by KMRL.
