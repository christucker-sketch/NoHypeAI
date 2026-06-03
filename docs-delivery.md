# NoHypeAI Delivery Setup

## Current model

NoHypeAI uses the existing Cloudflare Worker deployment with a private R2 bucket for paid product files.

The paid PDFs/ZIPs are **not committed to GitHub**. They are packaged locally into `private-downloads/` and uploaded to Cloudflare R2.

## Products

| Product | Price idea | R2 key | Public route |
|---|---:|---|---|
| Starter Pack | £3 | `products/nohypeai-starter-pack-2026-v1.pdf` | `/downloads/starter-pack-a8f31c9d42.pdf` |
| Deep-Dive Library | £9 | `products/nohypeai-deep-dive-library-2026-v1.zip` | `/downloads/deep-dive-library-f92bd7c1aa.zip` |
| Complete Bundle | £12 | `products/nohypeai-complete-bundle-2026-v1.zip` | `/downloads/complete-bundle-c5e8b30f77.zip` |

These routes are intentionally long/non-obvious but are **not DRM**. Anyone with the link can download. That is acceptable for launch pricing; move to Stripe-token gated access if sales volume justifies it.

## Required Cloudflare resources

- R2 bucket: `nohypeai-downloads`
- Optional preview bucket: `nohypeai-downloads-preview`
- Worker R2 binding: `DOWNLOADS`
- Static assets binding: `ASSETS`

`wrangler.toml` already declares these bindings.

## Package local files

From the repo root:

```bash
./scripts/package-downloads.sh
```

By default this uses the latest reviewed local Content4 output:

```text
/home/ct_admin/.openclaw/workspace/tmp/nohypeai-content4-review/outputs
```

Override if needed:

```bash
CONTENT_DIR=/path/to/outputs ./scripts/package-downloads.sh
```

## Upload to R2

Requires Wrangler auth locally or `CLOUDFLARE_API_TOKEN`.

```bash
npx wrangler r2 bucket create nohypeai-downloads
npx wrangler r2 bucket create nohypeai-downloads-preview
./scripts/upload-downloads-r2.sh
```

## Delivery flow for launch

1. Stripe Payment Link per product.
2. Stripe success/receipt points buyer to the relevant `/downloads/...` route.
3. Worker streams file from private R2 bucket.
4. Email is only used for receipt/access links, not as the fulfilment backbone.

## Later upgrade

If it takes off, replace static long routes with signed/tokenised routes:

- Stripe webhook creates order entitlement.
- `/download?session_id=...` verifies paid Stripe session.
- Worker shows only purchased files.
- Resend page issues fresh access link.
