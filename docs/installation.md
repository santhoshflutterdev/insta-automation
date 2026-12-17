# Installation Guide (MacBook Air M4 / macOS)

## 1. Install Docker Desktop (Apple Silicon)

Docker is required to run n8n and WAHA locally.

Option A — Using Homebrew (recommended):
```bash
brew install --cask docker
open -a Docker
```

Option B — Download directly from [docker.com/products/docker-desktop](https://www.docker.com/products/docker-desktop/) (choose **Mac with Apple silicon**).

Wait until the Docker whale icon in the macOS menu bar shows **Engine running**, then verify:
```bash
docker --version
docker compose version
```

## 2. Configure Environment Variables

```bash
cd /Users/santhosh/automation_task/aquapure_ai_automation
cp .env.example .env
```

Edit `.env` and fill in your credentials (keep `DRY_RUN=true` until you are ready for live posting).

## 3. Start, Stop, and Restart Services

**Start n8n only (for the 25-mark Instagram core):**
```bash
docker compose up -d
```

**Start n8n + WAHA (including +10 mark WhatsApp Status bonus):**
```bash
docker compose --profile whatsapp up -d
```

**Check running containers and logs:**
```bash
docker compose ps
docker compose logs -f n8n
```

**Stop services:**
```bash
docker compose down
```

**Restart services (after editing `.env`):**
```bash
docker compose down && docker compose up -d
```

## 4. Access n8n & Import Workflows

1. Open `http://localhost:5678` in your browser and create your local n8n owner account.
2. Click **Add workflow** → **⋮ (Menu)** → **Import from File**.
3. Import all workflows from `aquapure_ai_automation/workflows/`:
   - `error_handler.json` (import first, then open **Settings** → note its workflow ID or select it as the Error Workflow in the main workflow)
   - `instagram_daily_automation.json`
   - `whatsapp_status_automation.json` (optional)
4. In `instagram_daily_automation`, open **Workflow Settings (⋮ → Settings)** and set **Error Workflow** to **AquaPure - Error Handler & Alerts**.

## 5. Keeping the Mac Awake at 9:00 AM IST

Because n8n runs locally in Docker on your MacBook Air M4, the Mac must be powered on and awake at **9:00 AM IST** for the Schedule Trigger to fire:
- Keep Docker Desktop running in the background.
- In **System Settings → Battery / Lock Screen**, prevent automatic sleep when plugged in, or run `caffeinate -s` in Terminal overnight.
- If the Mac was asleep at 9:00 AM, n8n will not retroactively fire unless you trigger it manually or configure a cloud VM.
