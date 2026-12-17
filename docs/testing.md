# Testing & Verification Guide

## 1. Automated Offline Validation (Dart)

Run the included Dart validation & dry-run test script before starting Docker:
```bash
dart run aquapure_ai_automation/scripts/validate_and_dry_run.dart
```
This verifies:
- `products.csv` has 60 products across all 10 categories and 16 required columns
- `posting_history_template.csv` has all 13 required columns
- All 3 n8n workflow JSON files parse cleanly and have valid node connections
- Product selection, cycle restart, and duplicate-post prevention logic work as expected

## 2. Dry-Run Mode in n8n (Recommended First Run)

1. Keep `DRY_RUN=true` in `.env`.
2. Start n8n: `docker compose up -d`.
3. Open `instagram_daily_automation` in n8n and click **Test workflow** (Manual Trigger).
4. Verify every node turns green:
   - Product `AQ001` is selected
   - AI image is generated and validated
   - Image is uploaded to Cloudinary (`AquaPure/` folder)
   - Gemini returns JSON with caption (40–80 words) and 5 hashtags
   - `Simulate Instagram Publish` runs instead of calling Meta
   - Both `Products` and `Posting History` Google Sheets tabs are updated
   - Success notification is sent

## 3. Live Publishing Test (After Confirmation)

1. Verify your Instagram Graph API token (`docs/instagram_api_setup.md`).
2. Change `DRY_RUN=false` in `.env` and run `docker compose down && docker compose up -d`.
3. Run one manual test, confirm the post appears on your Instagram Business profile, and activate the workflow toggle (**Active = ON**) for daily 9:00 AM IST execution.
