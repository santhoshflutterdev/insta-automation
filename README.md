# AquaPure AI Automation

**Project:** AI-Powered Daily Instagram & WhatsApp Social Media Automation  
**Assignment:** Califnco Software Developer – Round 1  
**Total Cost:** ₹0 / $0 (100% Free & Open-Source Stack)  
**Schedule:** Runs automatically every day at **9:00 AM IST (`Asia/Kolkata`)**

---

## 1. What This Project Does

Every day at **9:00 AM IST**, this automation:
1. Picks **1 water purifier product** from a **60-product Google Sheets catalog** (`AQ001`–`AQ060`).
2. Generates a **1080×1080 AI product image** tailored to that product.
3. Uploads the image to **Cloudinary** to get a public HTTPS URL.
4. Generates an **AI marketing caption (40–80 words) + 5 hashtags** in structured JSON.
5. Publishes the post automatically to **Instagram** via the official Meta Graph API.
6. Updates **Google Sheets** (`Products` + `Posting History`) and sends a notification.
7. *(Bonus)* Publishes the same image and caption to **WhatsApp Status** at **9:15 AM IST** using WAHA.

---

## 2. Tools & Services Used (Free vs. Paid)

All tools used in this project are **100% free** (no paid plans or billing enabled):

- **n8n (Self-Hosted via Docker, v3.6.5)** — **Free (Open Source)**  
  Runs locally on MacBook Air M4 with unlimited workflows and executions.

- **Docker Desktop (Apple Silicon)** — **Free (Personal Plan)**  
  Runs n8n and optional WAHA in isolated containers with persistent storage and `Asia/Kolkata` timezone.

- **Google Sheets + Google OAuth2** — **Free**  
  Acts as the 60-product database (`Products` tab) and execution log (`Posting History` tab).

- **Pollinations.ai (`flux` model)** — **Free (Free API Key)**  
  Generates 1080×1080 commercial product images.  
  *Note: Hugging Face Inference API removed free monthly credits (`$0` on free accounts / `HTTP 402`), so Pollinations.ai was chosen as the zero-cost online alternative.*

- **ComfyUI + Stable Diffusion XL** — **Free (Local/Offline Alternative)**  
  Included (`comfyui/product_image_workflow.json`) for 100% offline image generation on Apple Silicon M4.

- **Google Gemini API (`gemini-3.1-flash-lite`)** — **Free (Google AI Studio Free Tier)**  
  Generates engaging captions and 5 hashtags in strict JSON format (`responseMimeType: "application/json"`). *(Groq free tier is also supported as an alternative.)*

- **Cloudinary (Free Plan)** — **Free (25 Credits/Month)**  
  Hosts the generated AI image and provides a public `https://` URL required by Instagram Graph API.

- **Official Meta Instagram Graph API (`v21.0`)** — **Free**  
  Publishes posts to an Instagram Business Account linked to a Facebook Page.

- **WAHA Core (`devlikeapro/waha:latest`)** — **Free (Open Source)** *(Optional Bonus)*  
  Publishes WhatsApp Status updates locally via Docker (Status endpoints are included free in WAHA Core since v2026.6.1).

- **ntfy.sh Webhook** — **Free**  
  Sends instant success and error alert notifications.

- **Dart SDK** — **Free**  
  Powers `scripts/validate_and_dry_run.dart` to validate CSVs, workflow JSONs, duplicate prevention, and image generation.

---

## 3. How the Automation Works

```text
Schedule Trigger (9:00 AM IST) / Manual Test
   │
   ▼
Read Products (60 items) & Posting History (Google Sheets)
   │
   ▼
Select Next Eligible Product + Check Duplicate for Today
   ├──► Already posted today? ──► Skip Duplicate Post (Stop Safely)
   │
   ▼
Log "Pending" in Posting History
   │
   ▼
Generate 1080×1080 AI Product Image (Pollinations.ai / ComfyUI)
   │
   ▼
Upload Image to Cloudinary ──► Get Public HTTPS URL
   │
   ▼
Generate Caption & 5 Hashtags JSON (Gemini 3.1 Flash-Lite)
   │
   ▼
Publish to Instagram (Meta Graph API: /media → Wait 10s → /media_publish)
   │
   ▼
Update "Products" & "Posting History" in Google Sheets + Send Notification
```

### Built-in Safety & Reliability
- **No Duplicate Posts:** Checks `Posting History` for today's date (`Asia/Kolkata`) before generating or publishing.
- **Automatic Cycle Restart:** Posts all 60 products one by one, then automatically restarts from `AQ001`.
- **Dry-Run Mode (`DRY_RUN=true`):** Lets you test AI generation, Cloudinary, and Google Sheets safely without posting publicly.
- **Error Handling (`workflows/error_handler.json`):** Catches any failure, retries API calls up to 3 times, logs errors to `Posting History`, and sends an alert.

---

## 4. Project Structure

```text
aquapure_ai_automation/
├── workflows/
│   ├── instagram_daily_automation.json   # Main 9:00 AM IST Instagram workflow
│   ├── error_handler.json                # Dedicated error-handling workflow
│   └── whatsapp_status_automation.json   # Optional 9:15 AM IST WhatsApp Status workflow
├── data/
│   ├── products.csv                      # 60 Indian water purifier products (10 categories)
│   └── posting_history_template.csv      # 13-column execution history template
├── prompts/                              # AI image & caption prompt templates
├── comfyui/                              # Local Apple Silicon Stable Diffusion workflow
├── config/                               # Credential structure reference
├── scripts/                              # Dart validation & dry-run test script
├── docs/                                 # Setup guides, 15 interview Q&As & 40s demo script
├── docker-compose.yml
├── .env.example
└── .gitignore
```

---

## 5. Quick Start (MacBook Air M4)

```bash
cd aquapure_ai_automation
cp .env.example .env              # Add your free API keys
docker compose up -d              # Start n8n on http://localhost:5678
```

*(Optional WhatsApp Status bonus: run `docker compose --profile whatsapp up -d`)*  
To run the offline validation test:
```bash
dart run scripts/validate_and_dry_run.dart
```
