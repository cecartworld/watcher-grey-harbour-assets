# 3D multi-view (character sheet → 3D) tools: free-tier check

Checked **Wed 2026-09-30 (PT)** against official pricing pages, docs, help centers, HF Space code/config, and public login screens.
Research only: **no sign-ups, no credits spent, no payment entered.**
(Note: the `tooling/` folder did not exist before this; this file is its first entry. Format follows `../3d-model/README.md`.)

Legend: ✅ confirmed · ❌ wrong · ⚠️ partly right / needs a caveat · ❓ couldn't verify

## TL;DR

| Tool | Multi-view on **free** tier? | Max views | Slot order | Free-tier licence |
|------|------------------------------|-----------|------------|-------------------|
| Tripo | ❌ Studio web = Pro feature (pricing page) | 2–4 (API/blog) | fixed **front, left, back, right**; front required | Non-commercial, public models |
| Hunyuan3D, HF Space `tencent/Hunyuan3D-2mv` | ✅ free (ZeroGPU) | 4 | labelled **Front / Back / Left / Right**; front used as main | Tencent Hunyuan Community Licence (not valid in EU/UK/S. Korea; needs a separate licence above 1M MAU) |
| Hunyuan, HY 3D Global web (3.1) | Probably (20 free gens/day, per Tencent) ❓ web UI not seen | up to 8 (3.1) | front + tagged views (left/right/back/top/bottom/left_front/right_front) | ❓ ToS not reviewed |
| Rodin (Hyper3D) | ⚠️ "Limited" on Free | 5 | **no fixed order**: tag each image with a direction, "pose-free"; 1st image drives material | ⚠️ commercial use "depending on your subscription plan"; free plan does **not** list "any use" |
| 3D AI Studio | ❌ "Multi-image models are available on paid plans only" | 2–8 depending on the engine | engine-specific (fixed F/L/B/R for Prism/Tripo) | Site says commercial use OK on all models |
| Meshy (reference) | ❌ paid only (help center) | 4 (1 main + 3) | **first = front**, the other 3 in any order (API); web = Front/Back/Left/Right slots | Free = CC BY 4.0 (commercial OK with credit), but free users **can't download** Meshy 6/7 models |

## 1. Tripo: https://www.tripo3d.ai (Studio: https://studio.tripo3d.ai)

| Item | Finding | Source |
|------|---------|--------|
| Max views | **2–4** (at least 2, front required). A feature page says "2–6 views", which conflicts with the API and blog. | developers.tripo3d.ai multiview-to-model; tripo3d.ai/blog/multi-view-to-3d; tripo3d.ai/features/image-to-3d-model/from-2d-image |
| Slot order | Positional **[front, left, back, right]**; empty string skips a slot. The new "view-key" API form accepts any order and reorders to that. | API docs (H2/H3) |
| Free tier | **200 credits/mo (≈13 models)**, 1 concurrent task, **public models · non-commercial use**, 10 models stored, 1-day edit history, **up to 15 H2.5 downloads/mo**. **"Multi-view to 3D" is listed under the Pro "Advanced Production Toolkit"**, not under Free. | tripo3d.ai/pricing; Tripo Help "Which plan is right for me" |
| Watermark | None mentioned on official pages ❓ | n/a |
| Sign-in | Email or **Sign in with Google** (seen on the Studio login modal) | studio.tripo3d.ai |
| Outputs | GLB, FBX, OBJ, STL, USD, 3MF; textured / PBR options | Tripo blog |
| API | Pay-before-you-go (no free API); multiview costs 20 credits (no texture) or 30 (textured) | docs.tripo3d.ai pricing |

Claims: 2–4 views ✅ · slot order front, left, back, right (unlike Meshy) ✅ (Meshy only fixes front first) · free = non-commercial ✅ · **caveat: multi-view appears to be Pro-only in the Studio web app** ⚠️ (inferred from the pricing page; the free UI wasn't tested because that needs sign-in).

## 2. Hunyuan3D (Tencent)

### 2a. HF Space `tencent/Hunyuan3D-2mv`: https://huggingface.co/spaces/tencent/Hunyuan3D-2mv
- Status 2026-09-30: **RUNNING** on ZeroGPU (a10g). Title "Hunyuan3D 2mv Turbo", model `hunyuan3d-dit-v2-mv-turbo`.
- Inputs (from the live `/config`): **Front, Back, Left, Right** image slots (all optional, but code uses `front` as the main image). The model card example uses front/left/back.
- **Shape only:** the "Gen Textured Shape" button and "Include Texture" are **hidden** (visible=false), so output is an untextured mesh. Export as **GLB / OBJ / PLY / STL**.
- Sign-in: **not required.** ZeroGPU daily quota (HF docs): **unauthenticated 2 min, free account 5 min**, PRO 40 min. The shape call asks for 40 s of GPU, so expect roughly 2–3 runs/day anonymously and ~7 with a free HF account. HF login shows email/password + GitHub; Google SSO wasn't found ❓.
- This box's anonymous ZeroGPU quota was already exhausted during the v2 attempt (see `../3d-model/README.md`).
- Licence: **Tencent Hunyuan 3D Community Licence.** It excludes EU/UK/South Korea, bars use of output outside that territory, and requires a separate licence if you have >1M MAU. It is not MIT.

### 2b. HF Space `tencent/Hunyuan3D-2.1`
- Has multi-view code paths, but `MV_MODE = 'mv' in model_path` and the Space loads `tencent/Hunyuan3D-2.1`, so **it runs single-image only.** No official 2.1-mv Space or model exists on HF.
- Earlier on this box: ZeroGPU "duration > max without Pro" (see `../3d-model/README.md`).

### 2c. Hunyuan 3.0 / 3.1 (closed models, hosted)
- **China site https://3d.hunyuan.tencent.com**: login is **WeChat QR / QQ / Email** (seen on the login screen). **No Google.**
- **Global site https://3d.hunyuanglobal.com** now redirects to **https://hy3d.tencent.ai**. Tencent's launch post: **20 free generations/day**, image-to-3D with **up to 4 multi-view images**, OBJ/GLB output. Reports from Jan 2026 say **3.1 raised this to up to 8 views**. Login page shows **email entry** only. Google SSO **not confirmed** ❓ (the site's EdgeOne firewall blocked my headless browser, so the full login UI wasn't seen). Whether the daily free quota covers multi-view on the web ❓.
- Tencent Cloud API (not really free): one-time **200 credits/user, valid 1 year**. Pro job = 25 credits, **+10 for MultiViewImages**, +10 PBR. View types: `left, right, back` (3.0) plus `top, bottom, left_front, right_front` (3.1 only), with the main image as the front. Needs a Tencent Cloud account (verification + billing set-up), so it doesn't fit "free only".
- Third-party wrappers seen (paid/credit-based, not verified free): Scenario, Runware, 302.ai, 3D AI Studio (Hunyuan 3.1 Pro Multi-view, 45 cr, paid plans only).

Claims: 2mv takes front/side/back ✅ (4 slots: F/B/L/R) · "2.1 mv" ❌ (no public 2.1 multi-view Space or model) · 3.x up to 4 → 8 views ✅ (3.0 = 4, 3.1 = 8) · sign-in: HF Space none ✅, official sites need login (CN: WeChat/QQ/email; Global: email; Google ❓).

## 3. Rodin (Hyper3D): https://hyper3d.ai (app: https://hyper3d.ai/workspace)

| Item | Finding | Source |
|------|---------|--------|
| Max views | **1–5 images** (Gen-2.5); **first image drives material/texture** | docs.hyper3d.ai Gen-2.5 spec |
| Slot order | **None fixed.** Web app lets you tag each image: Front / Front Left / Front Right / Left / Right / Back / Back Left / Back Right / Up / Down / Unknown. The app calls multiview "pose-free" and says it "helps you separate multiview design images". | public workspace UI text |
| Free tier | "Pay by result": generate and preview free, **credits are spent only when you confirm/download**. Free plan: 10 private assets, public gallery, "Export from legacy models", **Multi-image to 3D: "Limited"**, "Basic" redos. "Unlimited export and any use" is **paid (Creator+)**. | hyper3d.ai/pricing |
| Free credits | **Not stated on official pages ❓.** Third-party (costbench, Aug 2026) says 10 starter credits, no monthly refresh. Official UI mentions "Share your Story with Rodin to get free credits". API base Gen-2.5 cost = 0.5 credit. | n/a |
| Commercial | ToS: export "for private or commercial use **depending on your subscription plan**". Free plan doesn't list commercial rights, so **assume not commercial on Free** ⚠️ | hyper3d.ai/legal/terms |
| Watermark | None mentioned ❓ | n/a |
| Sign-in | Email/password, **Sign in with Google**, GitHub, SSO (seen) | hyper3d.ai/workspace/login |
| Outputs | GLB (default), USDZ, FBX, OBJ, STL; textured (2K–12K depending on tier), PBR | API spec |
| Other | Banner offers a "Free 7-Day Trial" of Creator; that's a subscription, likely needs a card. **Don't start it.** | n/a |

Claims: up to ~5 views ✅ · free generation credits ⚠️ (preview is free, downloads cost credits; the number isn't officially stated) · commercial terms: plan-dependent, not clearly granted on Free ⚠️.

## 4. 3D AI Studio: https://www.3daistudio.com

| Item | Finding | Source |
|------|---------|--------|
| Character-sheet split | ✅ **Character Sheet Generator** makes a 4-view grid (front, left, right, back) from one image. The built-in **Grid Splitter** lets you drag split lines, relabel views, and export panels as JPEG. **Free users can preview only; downloading the sheet/panels needs a paid plan.** Views "can be fed directly into multi-view Image to 3D". Flow (node canvas) also has a "Split Grid" node. | docs.3daistudio.com/image-studio/character-sheet; /flow/nodes |
| Multi-view engines | Prism 3.1 MV (4 fixed F/L/B/R, 40 cr), Hunyuan 3.1 Pro MV (1–8 assigned views, 45), Tripo P1/P2 MV (4 fixed, 65/75), Meshy 7.1 (1–4, 45), Rodin 2.5 (2–5, 35), Forge Gen-2 (2–5, 40), Hunyuan 3.0 MV (4, 45) | docs /3d-generation/image-to-3d |
| Free tier | "**Multi-image models are available on paid plans only.**" Signup gives free credits, no card; docs say "exact amount may vary… typically 3–5 generations". The ImageTo3D page's metadata says "100 free credits per month" (conflicting ❓). Paid starts at Basic $19/mo (1,000 cr); Multi-Image is listed under Studio ($29/mo). | FAQ, pricing, docs |
| Commercial | "Commercial use allowed on all generated models"; assets private and customer-owned | pricing page |
| Watermark | None mentioned ❓ | n/a |
| Sign-in | **Email or Google** | docs /getting-started |
| Outputs | GLB, FBX, OBJ, STL, USDZ, BLEND, 3MF, DAE, PLY; textured, optional PBR | docs |

Claims: can split a sheet into F/L/R/B and feed multi-view ✅ (**but both the split download and multi-view need a paid plan** ❌ for free use).

## 5. Meshy (reference): https://www.meshy.ai
- Multi-View = **Meshy 7 only, paid subscribers only** (Help: "exclusive to paid subscribers").
- Up to 4 images (1 primary + 3). **API: first image = front; the rest (left/back/right) in any order.** Web app uses Front/Back/Left/Right uploads. Help tip: crop orthographic sheets into single views first.
- Free: 100 credits/mo, CC BY 4.0 (commercial OK with credit to Meshy). **Free users can't download Meshy 6/7 models.**
- Formats: FBX, OBJ, USDZ, GLB, STL, BLEND.
- So Tripo's fixed F/L/B/R slots differ from Meshy's "front first, rest any order" ✅.

## Recommendation (free, multi-view character sheets)

Try **`tencent/Hunyuan3D-2mv`** first. It's the only confirmed free multi-view option with real downloads (GLB/OBJ, shape only). Crop the sheet into Front/Back/Left/Right PNGs yourself and sign in with a free HF account to get 5 min/day of GPU. Then texture the mesh with the local planar bake (see `../3d-model/README.md`). **Rodin's free preview** is the next thing to try for a textured result, but multi-image is "Limited" on Free, downloads cost credits, and commercial use isn't granted on Free. HY 3D Global (20 free/day, up to 8 views) is worth a manual look once CEC signs in.

## Unverified / flagged
- Tripo free-plan multi-view: inferred from the pricing page (listed under Pro). Not tested in the UI.
- Rodin free-credit amount (10 is third-party only); free-tier download of multi-image results.
- HY 3D Global: Google SSO, whether the free daily quota covers multi-view, web commercial terms, watermark. Site blocked headless browsing (EdgeOne).
- 3D AI Studio exact free credits (signup grant vs "100/month").
- Watermarks: none of the four official pricing pages mention one; not confirmed either way.
