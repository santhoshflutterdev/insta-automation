# Cloudinary Setup Guide

Instagram Graph API cannot accept raw binary image uploads—it requires a **publicly accessible HTTPS image URL**. Cloudinary provides free, fast, reliable image hosting.

## 1. Create a Free Cloudinary Account

1. Sign up at [cloudinary.com](https://cloudinary.com/) (Free plan: 25 monthly credits, no credit card required).
2. From the **Dashboard**, copy your **Cloud Name** and set `CLOUDINARY_CLOUD_NAME` in `.env`.

## 2. Create an Unsigned Upload Preset

1. Go to **Settings (Gear Icon) → Upload → Upload presets**.
2. Click **Add upload preset**.
3. Configure:
   - **Upload preset name:** `aquapure_unsigned_preset`
   - **Signing Mode:** `Unsigned`
   - **Folder:** `AquaPure`
   - **Allowed formats:** `jpg, jpeg, png`
4. Save and set `CLOUDINARY_UPLOAD_PRESET=aquapure_unsigned_preset` in `.env`.

## 3. How n8n Uploads to Cloudinary

The `Upload Image to Cloudinary` node sends a `multipart/form-data` `POST` request to:
```text
https://api.cloudinary.com/v1_1/{{ $env.CLOUDINARY_CLOUD_NAME }}/image/upload
```
Cloudinary returns a JSON object containing `secure_url` (e.g., `https://res.cloudinary.com/.../AquaPure/AQ001_2026-12-16.jpg`), which is validated and passed to Instagram Graph API.
