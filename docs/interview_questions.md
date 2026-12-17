# 15 Technical Interview Questions & Answers (AquaPure AI Automation)

### 1. What is n8n?
n8n is an open-source workflow automation tool that connects APIs, databases, and AI models using visual nodes. Unlike SaaS tools with strict task limits, self-hosting n8n in Docker gives us unlimited executions and full data privacy at zero cost.

### 2. How does scheduling work?
The workflow uses n8n's **Schedule Trigger** node configured to fire once every day at **9:00 AM** in the **Asia/Kolkata (IST)** timezone (set via `TZ=Asia/Kolkata` and `GENERIC_TIMEZONE=Asia/Kolkata` in Docker). A **Manual Trigger** is also attached for on-demand testing.

### 3. How does AI image generation work?
A Code node builds a detailed commercial photography prompt from the selected product's name, category, and features. An HTTP Request node sends this prompt to **Pollinations.ai (`flux` model)** (or local **ComfyUI** on Apple Silicon) to generate a 1080×1080 square product image, which is validated for binary image MIME type before upload.

### 4. How does caption generation work?
The workflow calls the **Google Gemini API (`gemini-2.5-flash`)** with a structured marketing prompt and `responseMimeType: "application/json"`. The model returns a JSON object with a 40–80 word caption (including product name, INR price, features, 2–4 emojis, and a CTA) plus exactly 5 hashtags. A validation node parses the JSON and verifies the rules before publishing.

### 5. What is an API?
An API (Application Programming Interface) is a structured way for two software systems to communicate over HTTP using requests and responses (typically JSON). In this project, n8n acts as the client calling Google Sheets, Gemini, Cloudinary, Meta Instagram, and WAHA APIs.

### 6. What is an access token?
An access token is a secure credential string issued after authentication that proves our app has permission to act on behalf of an account. For Instagram, we exchange a short-lived token (1 hour) for a **long-lived User Access Token (60 days)** with `instagram_content_publish` and `instagram_basic` permissions.

### 7. How does Instagram publishing work?
Instagram Graph API uses a **two-step container flow**:
1. `POST /{ig-user-id}/media` creates a media container with the public `image_url` and `caption`, returning a `creation_id`.
2. After waiting and checking `status_code=FINISHED`, `POST /{ig-user-id}/media_publish` publishes the container to the Instagram feed and returns the final media ID and permalink.

### 8. Why is Cloudinary required in this workflow?
Meta's Instagram Graph API does not accept raw image file uploads directly in the `/media` request; it requires a **publicly reachable HTTPS URL** (`image_url`) so Meta's servers can fetch the image. Cloudinary receives our binary AI image, stores it in the `AquaPure` folder, and returns a fast, public `https://` URL.

### 9. How are duplicate posts prevented?
Before generating anything, the `Select Eligible Product` Code node reads `Posting History` and checks if any row already has today's IST date with status `Published` or `Dry-Run Published`. If found, the `IF Already Posted Today` node routes to a no-op branch and exits safely. It also picks the product with the lowest `Posting Count` and oldest `Last Posted Date`, automatically restarting the cycle after all 60 products are posted.

### 10. How are API failures handled?
Two layers handle failures:
1. **Node-level retries:** Image generation, Cloudinary upload, and Gemini calls retry up to 3 times with 2–3 second delays.
2. **Dedicated Error Workflow (`error_handler.json`):** Triggered automatically by n8n's `Error Trigger`, it logs the failed node and error message into `Posting History` and sends an instant alert via webhook.

### 11. How is Google Sheets integrated?
Using n8n's built-in **Google Sheets OAuth2** node. The `Products` tab stores our 60-product catalog and tracking columns (`Last Posted Date`, `Posting Count`, `Posting Status`), while `Posting History` acts as an append/update audit log for every execution.

### 12. How does Docker work?
Docker packages n8n (and optionally WAHA) with all dependencies into isolated containers defined in `docker-compose.yml`. Using named volumes (`n8n_data`), our workflows, credentials, and execution logs persist across container restarts on macOS Apple Silicon.

### 13. How are credentials protected?
No API keys or tokens are hardcoded in workflows or committed to Git. Secrets live in `.env` (which is listed in `.gitignore`) and in n8n's encrypted Credentials store. `.env.example` and `config/credentials.example.json` only contain placeholder names.

### 14. How can the automation run continuously?
Locally on MacBook Air M4, Docker uses `restart: unless-stopped` and the Mac must stay awake at 9:00 AM IST (e.g., via `caffeinate -s` or Energy settings). For 24/7 cloud uptime without keeping a laptop open, the exact same `docker-compose.yml` can be deployed on a free-tier cloud VM (e.g., Oracle Cloud Always Free ARM VM).

### 15. How can the workflow be scaled?
- **More platforms:** Add parallel branches after `Parse & Validate AI Caption` (we already demonstrate this with the independent WhatsApp Status workflow).
- **Larger catalog:** Move from Google Sheets to PostgreSQL/Supabase while keeping the same n8n selection logic.
- **Higher throughput:** Run n8n in **Queue Mode** with Redis and multiple worker containers.
