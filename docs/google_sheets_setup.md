# Google Sheets Setup Guide

## 1. Create the Google Spreadsheet

1. Go to [sheets.google.com](https://sheets.google.com) and create a new spreadsheet named **AquaPure Product & Posting Database**.
2. Copy the Spreadsheet ID from the URL:
   `https://docs.google.com/spreadsheets/d/<THIS_IS_YOUR_GOOGLE_SHEETS_ID>/edit`
3. Paste it into `.env` as `GOOGLE_SHEETS_ID`.

## 2. Import the Two Tabs

### Tab 1: `Products`
1. Rename `Sheet1` to `Products`.
2. Go to **File → Import → Upload** and select `aquapure_ai_automation/data/products.csv`.
3. Choose **Replace current sheet** and click **Import data**.
4. Verify there are **60 products** (`AQ001` to `AQ060`) and **16 columns**.

### Tab 2: `Posting History`
1. Click **+** at the bottom left to add a second tab named `Posting History`.
2. Import `aquapure_ai_automation/data/posting_history_template.csv` into this tab (13 header columns).

## 3. Connect Google Sheets in n8n (OAuth2)

1. Open [console.cloud.google.com](https://console.cloud.google.com/).
2. Create a new project (e.g., `AquaPure-n8n`).
3. Enable **Google Sheets API** and **Google Drive API**.
4. Configure **OAuth consent screen** (External → add your Gmail as a Test User).
5. Create **OAuth 2.0 Client ID** (Web application):
   - Authorized redirect URI: `http://localhost:5678/rest/oauth2-credential/callback`
6. In n8n → **Credentials → Add Credential → Google Sheets OAuth2 API**:
   - Paste **Client ID** and **Client Secret**.
   - Click **Sign in with Google** and approve access.
7. Select this credential in all Google Sheets nodes inside the imported workflows.
