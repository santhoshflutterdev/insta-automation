# Troubleshooting Guide

| Issue | Likely Cause | Fix |
| :--- | :--- | :--- |
| `Error: Access to env vars denied` in n8n | `N8N_BLOCK_ENV_ACCESS_IN_NODE` is `true` by default in newer n8n | Already fixed in `docker-compose.yml` (`N8N_BLOCK_ENV_ACCESS_IN_NODE=false`). Restart Docker if edited. |
| Pollinations image request times out | Temporary upstream load | Node retries 3 times with 3s delay. Alternatively start local ComfyUI (`docs/ai_setup.md`). |
| Gemini returns `400` or `403` | Invalid or missing `GEMINI_API_KEY` | Verify key in `.env` and restart n8n (`docker compose down && docker compose up -d`). |
| Cloudinary `Upload preset not found` | Preset name mismatch or set to `Signed` | Ensure preset `aquapure_unsigned_preset` exists and Signing Mode is **Unsigned**. |
| Instagram `OAuthException (190)` | Access token expired or invalid | Re-generate long-lived 60-day token (`docs/instagram_api_setup.md`). |
| Instagram `Only photo or video can be accepted` | Cloudinary URL not public HTTPS or still processing | Verify `secure_url` opens in an incognito browser tab. |
| Duplicate post prevention skipped execution | `Posting History` already has a `Published` or `Dry-Run Published` row for today | Expected behavior! Delete today's test row in `Posting History` if you want to re-test on the same day. |
| WAHA session `SCAN_QR_CODE` | WhatsApp Web session not scanned yet | Open `http://localhost:3000/dashboard`, start `default` session, and scan QR with secondary WhatsApp number. |
