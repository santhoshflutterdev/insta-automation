# 40-Second Screen Recording Demonstration Script

**Goal:** Show a crisp, confident, end-to-end walkthrough of genuine workflow execution results in 40 seconds.

---

### [0:00 – 0:08] Introduction & Complete n8n Workflow
- **Screen:** Full n8n canvas showing `AquaPure - Daily Instagram AI Automation`.
- **Say:** *"Hi, I'm [Your Name]. This is AquaPure AI Automation, a daily n8n workflow running in Docker that automatically publishes one water purifier product to Instagram every day at 9:00 AM IST."*

### [0:08 – 0:15] Schedule Trigger & Previous Execution
- **Screen:** Click the `Schedule Trigger (9 AM IST)` node briefly, then switch to the **Executions** tab and open a green successful execution.
- **Say:** *"Here is the daily 9 AM Schedule Trigger with duplicate-post prevention, and here is a completed execution from our run."*

### [0:15 – 0:25] Selected Product, AI Image & AI Caption
- **Screen:** Click `Select Eligible Product` (show `AquaPure RO Plus 10L`), then `Validate Cloudinary URL` (show `secure_url`), then `Parse & Validate AI Caption` (show the 40–80 word caption + 5 hashtags).
- **Say:** *"It selected AquaPure RO Plus 10L, generated a 1080×1080 AI product photo uploaded to Cloudinary, and used Gemini to write a structured caption with 5 hashtags."*

### [0:25 – 0:34] Published Instagram Post
- **Screen:** Switch browser tab to the live Instagram Business profile showing the newly published post with image, caption, and hashtags.
- **Say:** *"Using the official Meta Instagram Graph API two-step container flow, the post was published automatically to our Instagram page."*

### [0:34 – 0:40] Google Sheets Execution History
- **Screen:** Switch to Google Sheets showing the updated `Products` row (`Posting Count = 1`, `Published`) and the `Posting History` tab.
- **Say:** *"Finally, both the Products sheet and Posting History log are updated in Google Sheets, and a success alert is sent. Thank you!"*
