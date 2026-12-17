# Meta Instagram Graph API Setup Guide

Official Meta Instagram Graph API requires an **Instagram Professional (Business or Creator) account** linked to a **Facebook Page**.

## 1. Convert Instagram Account & Link Facebook Page

1. Open the Instagram app → **Settings and privacy** → **Account type and tools** → **Switch to professional account** → choose **Business**.
2. Create (or use) a **Facebook Page** for your brand (e.g., *AquaPure India*).
3. In your Facebook Page → **Settings** → **Linked Accounts** → **Instagram** → connect your Instagram Business account.

## 2. Create a Meta Developer App

1. Go to [developers.facebook.com](https://developers.facebook.com/) and register as a Meta Developer.
2. Click **My Apps** → **Create App**.
3. Choose **Other** → **Business** app type → name it `AquaPure AI Automation`.
4. Add the **Instagram Graph API** (or **Facebook Login for Business**) product to your app.

## 3. Configure Permissions & Generate Access Token

In **Graph API Explorer** (`developers.facebook.com/tools/explorer`):
1. Select your app (`AquaPure AI Automation`).
2. Under **User or Page**, click **Generate Access Token**.
3. Grant these required permissions:
   - `instagram_basic`
   - `instagram_content_publish`
   - `pages_show_list`
   - `pages_read_engagement`
4. Copy the short-lived User Access Token.

## 4. Exchange for a Long-Lived Token (60 Days)

Short-lived tokens expire in 1 hour. Exchange it for a 60-day token:
```bash
curl -G "https://graph.facebook.com/v21.0/oauth/access_token" \
  --data-urlencode "grant_type=fb_exchange_token" \
  --data-urlencode "client_id=YOUR_APP_ID" \
  --data-urlencode "client_secret=YOUR_APP_SECRET" \
  --data-urlencode "fb_exchange_token=SHORT_LIVED_TOKEN"
```
Save the returned `access_token` in `.env` as `INSTAGRAM_ACCESS_TOKEN`.

## 5. Find Your Instagram Business Account ID

1. Get your Facebook Page ID:
   ```bash
   curl "https://graph.facebook.com/v21.0/me/accounts?access_token=YOUR_LONG_LIVED_TOKEN"
   ```
2. Get the linked Instagram Business Account ID:
   ```bash
   curl "https://graph.facebook.com/v21.0/YOUR_PAGE_ID?fields=instagram_business_account&access_token=YOUR_LONG_LIVED_TOKEN"
   ```
3. Copy `instagram_business_account.id` into `.env` as `INSTAGRAM_ACCOUNT_ID`.

## 6. Test Connection Before Live Posting

```bash
curl "https://graph.facebook.com/v21.0/$INSTAGRAM_ACCOUNT_ID?fields=username,media_count&access_token=$INSTAGRAM_ACCESS_TOKEN"
```
If it returns your Instagram `@username` and `media_count`, authentication is working!

## 7. Publishing Flow & Error Handling in n8n

1. `POST /{ig-user-id}/media` creates a media container using the public Cloudinary `image_url` and `caption`.
2. `Wait` node pauses 10 seconds while Meta downloads and processes the image.
3. `GET /{container-id}?fields=status_code` confirms `FINISHED`.
4. `POST /{ig-user-id}/media_publish` publishes the post.
5. `GET /{media-id}?fields=id,permalink` fetches the live Instagram URL.
6. **Duplicate & Timeout Protection:** The workflow checks `Posting History` for today's date before running, and logs `Pending` before calling Instagram so retries never double-post.
