# Commitment — AI Meeting Commitment & Accountability Tracker

A local single-user GenAI application built with Python, FastAPI, React, SQLite, Ollama and Qwen3. Converts meeting notes into commitments, decisions, risks, unresolved questions and follow-up status updates.

## Windows setup (PowerShell or CMD)
Install Python 3.11+, Node.js 20+ and Ollama (https://ollama.com/download). Extract the ZIP and open a terminal in the extracted project folder.

Terminal 1 — backend:
```powershell
python -m venv .venv
.venv\Scripts\python.exe -m pip install -r backend\requirements.txt
.venv\Scripts\python.exe -m uvicorn backend.main:app --host 127.0.0.1 --port 8000
```
Terminal 2 — frontend:
```powershell
cd frontend
npm install
npm run dev
```
Open http://localhost:5173. API documentation: http://127.0.0.1:8000/docs.

Terminal 3 — AI model:
```powershell
ollama pull qwen3:4b
ollama list
```
Ollama normally runs in the background after installation. If not, run `ollama serve` in a separate terminal. The model requires several GB of disk space and sufficient RAM. For lower-memory computers use `ollama pull qwen3:1.7b`, then set `$env:OLLAMA_MODEL='qwen3:1.7b'` in PowerShell before starting the backend (CMD: `set OLLAMA_MODEL=qwen3:1.7b`). Smaller models may be less accurate. Restart backend after changing settings.

## Demonstration
1. New meeting → title Kickoff, project Alpha, choose Qwen3, upload samples/meeting1.txt (or use Load sample notes). Analyze.
2. Inspect commitments, owners, deadlines, decisions, risks and questions. Open commitment register and note task IDs.
3. Create a second meeting using exactly the same project name Alpha and upload samples/meeting2.txt. AI should match Rahul's completed API and Priya's blocked UI based on explicit evidence. Verify the resulting statuses and history; LLM output is not guaranteed.
4. Export the register as CSV, or manually correct status with an explanation.

Without Ollama, select Rule-based demo for both meetings. Use samples/meeting1.txt first and samples/demo_followup.txt second, replacing IDs in the latter with actual IDs from your register. Demo only recognizes the documented line patterns; it is not GenAI and does not semantically match free-form text.

## Architecture
React → Vite proxy → FastAPI → PyMuPDF/python-docx text extraction → Ollama structured JSON → Pydantic validation and evidence checks → SQLite → React dashboard.

Tables: meetings (original notes and extracted report), tasks (current commitment state), history (status-change audit trail). Follow-ups use exact project name and existing non-completed tasks. Silence never automatically changes status. Deadlines preserve the original wording; no date guessing. Missing owners/deadlines display as unassigned/not specified. Statuses: pending, in_progress, blocked, completed. The report displays detected proposals; the register is authoritative for applied updates.

## Tests
From project root, after dependency installation:
```powershell
.venv\Scripts\python.exe -m pytest -q
```
Tests use temporary SQLite, not your real database. They exercise demo ingestion, follow-up update, audit history, CSV export, upload and validation. Live model testing requires Ollama. Frontend production build: `cd frontend; npm run build`.

## API
GET /api/health, GET/POST /api/meetings, GET /api/meetings/{id}, GET /api/tasks, PATCH /api/tasks/{id}, GET /api/tasks/{id}/history, GET /api/export.

## Scope and limitations
- Local single-user prototype, not a production multi-tenant system. No authentication; keep services bound to localhost. Notes and reports are stored unencrypted in backend/tracker.db. Do not use confidential notes without authorization. Back up this database when the server is stopped.
- Text-based PDF, DOCX and UTF-8 TXT supported (10 MB, 20,000 characters total). Scanned PDFs require OCR outside this app. Very long transcripts or large task registers may exceed the model context.
- AI status updates are applied automatically when IDs, status and quoted evidence pass validation; a quote alone does not prove the interpretation is correct. Review the register and correct mistakes manually. For production add human approval before application, authentication, encryption and evaluation on real transcripts.
- Matching is by project and open task context; exact duplicate open task/owner pairs are suppressed, but semantic duplicates can occur. Upload meetings in chronological order. No automatic overdue calculation for relative deadlines.
- No cloud API key needed. Model download and package installation require internet; after setup, inference and storage are local.
