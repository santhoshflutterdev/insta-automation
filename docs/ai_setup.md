# AI Image & Caption Setup Guide (Zero-Cost Stack)

## 1. AI Product Image Generation

### Primary Zero-Cost Online Options: Pollinations.ai (`flux`) or Cloudflare Workers AI
Why we use **Pollinations.ai** / **Cloudflare Workers AI** / **ComfyUI** instead of Hugging Face:
- **Hugging Face Inference API** removed monthly free inference credits (`$0` on Free accounts), causing `HTTP 402 Payment Required` on FLUX image generation without billing.
- **Pollinations.ai** (`https://gen.pollinations.ai/image/{prompt}?width=1080&height=1080&nologo=true&model=flux`) offers a free tier with a free API key from [enter.pollinations.ai](https://enter.pollinations.ai/) (`Authorization: Bearer <POLLINATIONS_API_KEY>`). Note: unauthenticated requests now return `HTTP 401`, so set `POLLINATIONS_API_KEY` in `.env`.
- **Cloudflare Workers AI** (`@cf/black-forest-labs/flux-1-schnell`) also provides **10,000 free neurons/day** with a free Cloudflare account (`CLOUDFLARE_ACCOUNT_ID` + `CLOUDFLARE_API_TOKEN`), no credit card required.

### Local Apple Silicon Alternative: ComfyUI on MacBook Air M4
If you want 100% offline image generation on your M4 Mac:
1. Install ComfyUI:
   ```bash
   git clone https://github.com/comfyanonymous/ComfyUI.git
   cd ComfyUI && python3 -m venv venv && source venv/bin/activate
   pip install torch torchvision torchaudio
   pip install -r requirements.txt
   ```
2. Download `sd_xl_base_1.0.safetensors` into `ComfyUI/models/checkpoints/`.
3. Start ComfyUI on port `8188`:
   ```bash
   python main.py --listen 0.0.0.0 --port 8188
   ```
4. Use `comfyui/product_image_workflow.json` via `POST http://host.docker.internal:8188/prompt`.

---

## 2. AI Caption & Hashtag Generation

### Option A: Google Gemini API (Default, Free Tier)
1. Visit [aistudio.google.com/apikey](https://aistudio.google.com/apikey).
2. Click **Create API Key** (no credit card required on free tier).
3. Add `GEMINI_API_KEY` to `.env`.
4. The workflow uses `gemini-2.5-flash` with `responseMimeType: "application/json"` so the output is guaranteed structured JSON (`caption` + 5 `hashtags`).

### Option B: Groq API (Alternative Free Tier)
1. Visit [console.groq.com/keys](https://console.groq.com/keys) and create a free API key.
2. Note: Groq's free tier provides open-weights models such as `openai/gpt-oss-20b` and `qwen/qwen3.8-27b` (10 RPM / 100 RPD), while Llama models moved to enterprise/paid tiers.
3. To switch the n8n HTTP Request node to Groq, set URL to `https://api.groq.com/openai/v1/chat/completions` with header `Authorization: Bearer {{ $env.GROQ_API_KEY }}` and `response_format: { "type": "json_object" }`.
