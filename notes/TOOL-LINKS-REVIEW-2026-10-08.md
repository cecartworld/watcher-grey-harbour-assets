# Tool links review: Watcher of Grey Harbour (2026-10-08, PT)

This is research only. Nothing was installed, signed up for, starred, forked, or run on a paid service.
Sources: the GitHub API (stars, last push, license SPDX), the READMEs and LICENSE files, Hugging Face model cards, and the official product pages.
Box context: no GPU, about 28 GB free on `/` (checked today), Blender + MPFB, Godot pier scene, ComfyUI + vlo in /workspace/tools, open-edit clone, Runpod RTX 6000 Ada at about $0.84/hr (ask before paid use).

## Resolved t.co links
| t.co | Goes to |
|---|---|
| QXCrJrgy6I | https://github.com/Panniantong/Agent-Reach |
| 1N1JNXXxMc | https://github.com/whaleyxbt/patchright-enhanced |
| T8kqCmt66g | https://github.com/d4vinci/Scrapling |
| 6yMYYSQIkj | https://github.com/firecrawl/firecrawl |
| OtHtJWISPG | https://github.com/unclecode/crawl4ai |
| IemUOFGsVY | https://github.com/apify/crawlee |
| IeHIakIQik | https://github.com/scrapy/scrapy |
| TtYEMXo0DP | https://assetfurnace.com/ (the site for Bingeljell/image-to-3dlab, also on the list) |
| POTpeWVrQj | https://github.com/kandinskylab/kandinsky-6 |

## Earlier verdicts rechecked
- **UniMate: the verdict CHANGED.** On 2026-10-05 the maintainer closed PR #9 and said the checkpoints "have been relicensed under CC BY-NC 4.0". The HF card (Linzhan/UniMate, edited 2026-10-07) now says "Checkpoints: CC BY-NC 4.0. Code: MIT."
  - That replaces the earlier "MIT" reply in issue #4 (2026-09-29).
  - The card also warns that the Truebones ZOO training data has *alleged* rips from commercial games (Resident Evil, Skyrim, and others), "treat provenance as unclear". The default v3 checkpoints are trained on Truebones + Mixamo + Objaverse-XL.
  - **What this means:** it's fine for internal rough drafts and previs. Do not ship UniMate motions in anything commercial unless CEC accepts that risk. A commercially friendly alternative is listed below (Kimodo).
- **FreeLLMAPI (tashfeenahmed/freellmapi): still Skip.** It's MIT, with 32k stars. It pools free tiers from 34 providers behind one endpoint, with key rotation and failover. Its own README says "personal experimentation and learning, not production". The ToS and key risk is unchanged.
- **Google Vids: still promo cutdowns only.** I did not re-check it in depth, and nothing on this list replaces it.

## Summary table
Lic = license of the code / weights. C-OK = commercial use allowed for our outputs.

| # | Item (canonical URL) | What it does | Lic / C-OK | Hardware | Maturity | Red flags | Tier |
|---|---|---|---|---|---|---|---|
| 1 | AssetFurnace: github.com/Bingeljell/image-to-3dlab (assetfurnace.com) | Picture or prompt → textured 3D, game cleanup (Finish, ~5k faces, Pixel Match), **prop sheets: 1 image → 9 separate props with LODs**, auto-rig (SkinTokens, MIT) + 21 preset moves (made with NVIDIA Kimodo) → GLB | Apache-2.0 code. Pixal3D MIT + DINOv3 encoder licence ("commercial-conditional"). Hunyuan weights not licensed in EU/UK/KR. **Qwen-Image 2.1 = Qwen Research License (non-commercial)**. Writes a `.provenance.json` for every asset | NVIDIA 16–24 GB+ (Runpod OK) or Apple Silicon. 8.4 GB Pixal3D weights. Needs Blender 4.2+. Won't run on the box (no GPU) | 611★, created 2026-08, pushed today, very active | Installer is `curl \| bash` (short and readable). Fast-moving, so pin a commit | **Use now** (needs a paid-GPU OK) |
| 2 | 3d-asset-server: github.com/arielshad/3d-asset-server (hosted: 3d.shep.bot) | One search across 20 asset sites (Kenney, Polyfork, Poly Haven, ambientCG, Quaternius, BlenderKit free, itch, …). HTTP API, MCP, CLI. Shows each result's licence | Apache-2.0. Assets keep their own licence (CC0 / royalty-free; Polyfork = no redistribution) | CPU, Node. Small | 265★, **created 2026-10-04** (4 days old) | Scrapes 6 sites, but says it caches, sends an honest User-Agent, never bypasses logins/paywalls, and keeps ShareTextures search-only. No Poly Pizza (mcp-for-blender has it) | **Use now** (free trial) |
| 3 | open-edit: github.com/veedstudio/open-edit | Agent-driven editing: subtitles, motion graphics, slides, renders | Apache-2.0. WhisperX transcription is local and free; VEED-hosted transcription and generation spend VEED credits and need a login | CPU OK for render and WhisperX | 1.6k★, pushed 2026-10-07. Our clone is from 2026-09-29 | Avoid the VEED credit paths unless approved | **Use now** (already cloned) |
| 4 | UniMate: github.com/Friedrich-M/UniMate | Text → motion for any skeleton (in use for the Watcher's 34-joint rig) | Code MIT, **checkpoints CC BY-NC 4.0 (since 10-05)**, training-data provenance unclear | GPU (Runpod) | 1.6k★, active | NC license + Truebones allegations | **Use now, drafts only** (CEC decision for anything commercial) |
| 5 | Kandinsky 6.0 Video: github.com/kandinskylab/kandinsky-6 | Text/image → 5 s video **with synced 44 kHz audio + lip-sync**. Lite 3B / Pro 29B, SR to 1080p. Diffusers + ComfyUI nodes | **MIT code and weights** (HF cards: mit) | NVIDIA only. Lite runs on a 16 GB card (RTX 5060 Ti preset); Pro needs offload. About 4–7 min per 5 s Lite clip on a 4090/RTX PRO 6000 | Released 2026-10-06, 222★ | **Made by Sber (Sberbank)**, which is on US sanctions lists. CEC should decide or check before a US person uses it. This is not legal advice | Maybe later |
| 6 | image-blaster: github.com/neilsonnn/image-blaster | Claude skill: one image → 3D props (Hunyuan via FAL), Gaussian-splat environment (World Labs Marble), SFX (ElevenLabs) | MIT. Output terms follow each paid API | CPU locally; all generation is paid cloud (World Labs + FAL keys) | 10.6k★, last push 2026-05 | Paid per use. Godot can't use `.spz` splats out of the box | Maybe later |
| 7 | visualbruno (github.com/visualbruno): ComfyUI-Trellis2, 3DGenStudio, ComfyUI-HY-Motion | ComfyUI wrappers for TRELLIS.2 / Pixal3D / Hunyuan3D 2.1 / HY-Motion. 3DGenStudio = full image→mesh→UV→texture→rig studio over ComfyUI + APIs | Trellis2 wrapper MIT (TRELLIS.2 MIT + DINOv3). 3DGenStudio custom "Community License" (outputs C-OK, no reselling/SaaS). HY-Motion wrapper has no license file; Tencent weights | TRELLIS.2 needs 24 GB+ NVIDIA. Windows-tested wheels (Linux wheels partial) | 854★ / 711★, active | Hunyuan/HY-Motion: Tencent licence, not in EU/UK/KR | Maybe later (an alternative to #1 inside our ComfyUI) |
| 8 | FilmCraft: github.com/storytold/filmcraft (releases) | Premiere-style NLE in Rust; Linux AppImage/deb; MCP + CLI, 650+ commands | MIT OR Apache-2.0 | CPU path exists (Linux has no HW decode yet) | v0.1 on 10-02 → v0.4.0 today; 4.6k★. Self-rated "~50–60% ready for real work" | Very young | Maybe later (animatic editing) |
| 9 | ArtCraft: github.com/storytold/artcraft | "IDE for artists": 2D/3D staging front-end for **paid** image/video/3D/world APIs (Sora, MiniMax, Hunyuan 3D, Meshy, Marble, Suno…) | "ArtCraft License (WIP)", fair-source: free to use, can't resell. Generated media yours | Desktop; generation is cloud credits | 6.7k★, active | Paid credits. License text is admittedly unfinished | Maybe later |
| 10 | mcp-for-blender (formerly blender-mcp): github.com/ahujasid/mcp-for-blender | Lets an MCP client drive a live Blender: run Python, import Poly Haven / Sketchfab / **Poly Pizza** assets, Hunyuan/Tripo/Rodin generation | MIT | CPU | 30k★, active | `execute_blender_code` runs arbitrary Python. An anonymous usage ping is on by default (`DISABLE_TELEMETRY=true` turns it off). "Premium" generators upsell | Maybe later (we already script Blender headless; useful if CEC drives Blender himself) |
| 11 | Mixar: github.com/Mixar-AI/mixar-app | Blender 5.2 fork + AI agent, layered texture painting, AI 3D gen | GPL-3.0 app. **AI features need Mixar's closed hosted backend + account** (or your own API key) | Must build Blender from source | 482★, v2.0 | Account / hosted dependency | Maybe later |
| 12 | shinshin86 (github.com/shinshin86): mesh-avatar-studio, aituber-onair, comfy-agent | One illustration → animated 2D mesh avatar (blink/talk/sway). AI-VTuber toolkit. CLI to run ComfyUI workflows on Colab/Runpod | MIT (most repos) | Node, CPU (avatar). comfy-agent drives a remote GPU | 493★ / 265★ / 17★, active | none found | Maybe later (2D talking Watcher for socials/promos with the Qwen3-TTS voice) |
| 13 | Ollama: github.com/ollama/ollama | Run local LLMs | MIT | CPU OK for small models. Disk per model 2–20 GB | 183k★, mature | Ollama Cloud is a separate, account-based service | Maybe later (private offline drafting on unpublished lore) |
| 14 | colibri: github.com/JustVugg/colibri | Pure-C engine that streams MoE experts from disk; runs huge LLMs on CPU | Apache-2.0. Each model keeps its own licence (it labels Qwen-Image-2.1 as non-commercial) | CPU, 8–16 GB RAM, **≥22 GB disk for the smallest model** (we have ~28 GB) | 40k★, active | Disk would be almost full | Maybe later |
| 15 | NVIDIA Nemotron 3 Ultra 550B-A55B: build.nvidia.com/nvidia/nemotron-3-ultra-550b-a55b | Open reasoning LLM, 1M context | OpenMDW-1.1 (commercial OK) | Self-host needs 8× B200 / 16× H100, so impossible. A free NIM API endpoint exists (needs an NVIDIA account key) | Released 2026-06 | Prompts go to NVIDIA on the free endpoint | Maybe later (API only) |
| 16 | n8n: github.com/n8n-io/n8n | Workflow automation | Sustainable Use License (fair-code; internal use OK) | CPU, Docker, heavy-ish | 207k★, mature | none | Maybe later (no current need) |
| 17 | DeerFlow: github.com/bytedance/deer-flow | Long-horizon "super agent" harness (sub-agents, sandbox, memory) | MIT | Docker + an LLM API | 83k★, active | It duplicates what this assistant already does | Maybe later / not needed |
| 18 | Google Labs Playground: labs.google/playground (playground.google) | Prompt → shareable 2D/3D browser games (Gemini, Nano Banana, Lyria). Unity Spark coming | Google ToS. Games live on Google's platform | Browser. Free weekly tokens, more with Google One | Launched 2026-10-07, US 18+, experimental | Unreleased canon would sit on Google's platform; exporting is unclear | Maybe later (CEC can try throwaway arcade mini-game prototypes himself) |
| 19 | Google Preferred Source button: developers.google.com/search/docs/appearance/preferred-sources | Embed that lets readers add your site as a "preferred source" (Top Stories + a badge in AI answers) | Free | n/a | GA | Only helps a domain-level site that publishes fresh content and is in Google's source tool | Maybe later (if a Watcher news/devlog site launches) |
| 20 | awesome-freellm-apis: github.com/open-free-llm-api/awesome-freellm-apis (freellm.net) | Daily-updated directory of official free LLM tiers + config snippets | MIT (list) | n/a | 3.9k★ | Legit: it links to official sign-ups and warns against shared or leaked keys. Some free tiers train on your prompts (Gemini) or ban commercial use (Cohere) | Maybe later (reference only) |
| 21 | DistScene: coolbeam.github.io/DistScene | Research: one image → compositional 3D scene (env + separate objects), distilled from TRELLIS.2 | Code / checkpoints "coming soon" | Unknown (likely big GPU) | Paper only | Nothing to run yet | Maybe later (watch) |
| 22 | FreeVideo: github.com/FlashML-org/FreeVideo | Local MiniMax H3 video gen on 8 GB GPUs via ComfyUI | Apache-2.0 code, **but the MiniMax H3 Community License excludes the USA (and EU/UK/KR)** from the licence; outputs also may not be used outside the allowed territory | 8 GB+ NVIDIA | 1.3k★, very active | Not licensed where CEC is (US) | **Skip** |
| 23 | nv-tlabs/lyra (Lyra 1/2): github.com/nv-tlabs/lyra | Image → explorable generative 3D world (splats) | Apache-2.0 code; **Lyra 2.0 weights = NVIDIA Internal Scientific Research & Development licence (non-commercial)** | 1× H100 80 GB, about 9 min per 80 frames | 2.6k★ | Research-only weights | **Skip** |
| 24 | threestudio: github.com/threestudio-project/threestudio | SDS-era text/image → 3D framework | Apache-2.0 | 24 GB+ GPU, slow | **No push since 2024-12** | Stale; TRELLIS.2/Pixal3D do this better | **Skip** |
| 25 | 4DAnyone Multi-View (HF Space): huggingface.co/spaces/hugging-apps/4danyone-multiview-demo | One portrait video → synced multi-view videos for 4D splats | Space Apache-2.0; uses **GVHMR (research use only)** + SMPL-X | ZeroGPU A10G | Space from 2026-08 | Research-only parts. Not our need (stylized 3D rigs) | **Skip** |
| 26 | huggingbay.xyz | Third-party catalogue + **mirror** of HF model files, with MCP/API | Per model; many rows say "License: unknown" | n/a | New | Unofficial mirror. Get weights from the official HF repo instead | **Skip** |
| 27 | Locally Uncensored: locallyuncensored.com | Windows-first "uncensored" AI studio (abliterated LLMs, uncensored image/video, CivitAI LoRA downloader) + paid LU Cloud | AGPL-3.0 app. Model licences vary (its own Qwen-Image 2.1 note: "research license, no commercial use") | NVIDIA 6–12 GB+ | Claims 90k downloads | "Uncensored" positioning, mixed model licences, upsell. We already have ComfyUI | **Skip** |
| 28 | patchright-enhanced: github.com/whaleyxbt/patchright-enhanced | Stealth Chrome wrapper: "penetration testing, scraping, and **WAF bypass** … pass Cloudflare, Kasada, DataDome". Proxy list, infinite session loop | **No license** | Node + Chrome | 485★ on a 45 KB repo (package name "ghostprobe") | Built to dodge site protections; ToS-violating; star count looks inflated | **Skip** |
| 29 | Agent-Reach: github.com/Panniantong/Agent-Reach | Gives an agent Twitter/Reddit/XHS/YouTube access using exported login cookies | MIT | CPU | 94k★ | Its README warns of **account-ban risk** and tells you to use throwaway accounts. Cookie = full account access. We already have an official X tool | **Skip** |
| 30 | Scrapling: github.com/D4Vinci/Scrapling | Adaptive scraping framework with stealth/anti-bot fetchers | BSD-3-Clause | CPU | 86k★, mature | Its stealth/Cloudflare-bypass features invite ToS problems. No current need | **Skip** |
| 31 | firecrawl / crawl4ai / crawlee / scrapy | General web crawlers/scrapers for LLM data | AGPL-3.0 / Apache-2.0 / Apache-2.0 / BSD-3 | CPU | All mature | Legit tools; we just have no scraping need. Firecrawl AGPL if self-hosted and modified | **Skip** (not needed) |
| 32 | ai-website-cloner-template: github.com/JCodesMore/ai-website-cloner-template | Agent recreates any website as a Next.js app | MIT | CPU + a paid coding agent | 36k★ | Copying others' sites means copyright/trade-dress risk. No project use | **Skip** |
| 33 | FreeLLMAPI (earlier verdict) | see above | MIT | | | ToS/key pooling | **Skip** |

Extra, not on CEC's list, found while checking AssetFurnace: **NVIDIA Kimodo** (github.com/nv-tlabs/kimodo). Text → human motion. Code Apache-2.0. Kimodo-SOMA models are under the NVIDIA Open Model License (commercial OK) and trained on a "commercially-friendly" mocap set. Needs about 17 GB VRAM, or less with `TEXT_ENCODER_DEVICE=cpu`. It outputs a SOMA 77-joint skeleton, so it would need retargeting to the Watcher's MPFB 34-joint rig. **This is the obvious commercially safe backup if UniMate's NC licence matters.** (The SMPL-X variant is under the R&D licence, so avoid that one.)

## Verdicts

### Use now
1. **AssetFurnace (Bingeljell/image-to-3dlab)** for Grey Harbour props and creatures, e.g. barrels, crates, nets, lanterns, MEAT Clown stew cans, Tavern props, as 9-prop sheets with LODs → Godot GLB.
   - Use Pixal3D (MIT) with **our own concept art / Blender renders as input**. Skip its Qwen-Image text-to-image step (research licence).
   - Keep the `.provenance.json` files next to the assets in the repo.
   - Next step: CEC OKs a Runpod session, then pin a commit, run `install.sh --dry-run` to review, and do one prop sheet + one creature.
   - Cost: about 30–60 min setup + about 3 min per image on a 24–48 GB card, so **about $1.50–3 for a 2–3 hr trial** at $0.84/hr.
2. **3d-asset-server** as the licence-tagged search front-end for the asset protocol (Kenney, Polyfork, Poly Haven, ambientCG, Quaternius in one query).
   - Next step: try the hosted 3d.shep.bot API read-only for the pier set, or self-host later (Node, CPU).
   - Cost: $0. Caveat: it's 4 days old.
3. **open-edit** (already cloned): subtitles, captions and motion graphics for promo cuts, using **local WhisperX only** (free). Next step: `git pull` to the latest when we next use it. Cost: $0.
4. **UniMate**: keep it for rough-draft and previs motion only, now that the checkpoints are CC BY-NC 4.0. Next step: CEC decides if the final work will be commercial. If yes, test Kimodo-SOMA (retarget SOMA77 → MPFB) on Runpod. Cost: about $1 per test hour.

### Maybe later
Kandinsky 6 Lite (I2V+audio from Blender stills; MIT but made by Sber, so CEC/legal check), image-blaster (paid APIs), visualbruno ComfyUI-Trellis2 / 3DGenStudio (an alternative to AssetFurnace inside our ComfyUI), FilmCraft (animatic NLE once it matures), ArtCraft (paid-credit front-end), mcp-for-blender (if CEC drives Blender himself; turn telemetry off), Mixar (needs an account), shinshin86 mesh-avatar-studio / aituber-onair / comfy-agent (2D talking Watcher for socials), Ollama (private lore drafting on CPU), colibri (disk too tight now), Nemotron 3 Ultra (free API only), n8n, DeerFlow, Google Labs Playground (CEC can prototype arcade mini-games), Preferred Source button (only for a future devlog/news site), awesome-freellm-apis (reference), DistScene (watch for code).

### Skip
FreeVideo (MiniMax H3 licence excludes the US), Lyra (research-only weights, H100), threestudio (stale), 4DAnyone (research-only deps, wrong use case), huggingbay (unofficial mirror), Locally Uncensored ("uncensored" models, mixed licences, upsell), patchright-enhanced (WAF bypass, no licence), Agent-Reach (cookie scraping, ban risk), Scrapling (stealth bypass), firecrawl/crawl4ai/crawlee/scrapy (no need), ai-website-cloner (copying risk), FreeLLMAPI (ToS/key pooling).

## Needs CEC's decision
1. **UniMate licence change**: is any Watcher output going to be commercial (sold game, monetized episodes)? If yes, UniMate motions shouldn't be in the final work, so test Kimodo-SOMA or other cleanly licensed motion.
2. **A paid Runpod trial of AssetFurnace** (about $1.50–3).
3. **Kandinsky 6**: OK to use a Sber-made model at all (sanctions/comfort question)? Only after that, about $1–2 for a Runpod test.
4. Anything account-based (Google Playground, NVIDIA NIM key, Mixar, VEED credits) needs CEC to sign in himself. I signed up for nothing.

---

## Follow-up (2026-10-08, ~9:45 AM PT): Spawn Tools, spawn.co, Genie 3, Playground
Context: CEC has decided the Watcher work **will be commercial** (UniMate = drafts only; Kimodo being tested). This is research only. No sign-ups and no installs. spawn.co's `llms.txt` invites agents to sign up via its API with no human involved. I did not do that.

### Are spawntools.ai and spawn.co related? No. They are two different companies.
- **spawntools.ai** = Spawn Tools LLC (ToS effective 2024-07-12; founders "Zaid and Ruud/Rudy").
- **spawn.co** = AI Tools Inc. (founder Jacob Sansbury; beta since Feb 2026; team of under 10).
- They share a name and nothing else I could find.

### Spawn Tools (https://spawntools.ai, app at app.spawntools.ai)
- **What it is:** a hosted "Spawn3D" service: text/image → rigged + animated 3D characters and props, 360° backgrounds, music clips, 2D sprites, plus "Lumi" AI-agent NPCs.
  - Its blog shows a character exported to Blender with skeleton and animation intact, and STL for 3D printing. The site doesn't publish a format list (I couldn't confirm GLB vs FBX).
  - Its docs banner says "Replicate and HuggingFace APIs for Spawn3D are back online", which suggests it wraps hosted third-party models.
- **Red flags (sketchy):**
  - Crypto/Web3 at the core: a **$SPAWN token** with "bonding curves", an onchain-agents partnership (ChainsAtlas), and a CoinGecko "preview" listing (token not tradable yet).
  - Its docs pitch blockchain ownership and an NFT-style asset marketplace. Telegram + Discord community. Token2049 appearance.
  - It claims "we train only on licensed, ethically sourced datasets", which I can't verify and which sits oddly with wrapping Replicate/HF models.
  - The output-ownership promise ("100% yours, commercial OK, no attribution") is **only in a June 2025 blog post**. The actual ToS grants you only a license to use the Services for "personal or internal business purposes", gives them a sublicensable licence over your User Content, and says nothing explicit about who owns generated outputs.
- **Availability / age:** public web app with a free tier; 18+ per ToS.
- **Pricing (from its refund-policy page):** Free $0 (10 points, about 2 assets/mo), Starter $14.99/mo (150 pts), Pro $49.99 (550 pts), Max $74.99 (1000 pts), Enterprise custom. Private mode by default only on Pro and up, so free/Starter generations are probably public.
- **Pipeline fit:** a rigged FBX/GLB → Blender could technically work. But our citizens are on MPFB rigs and AssetFurnace/Pixal3D already covers props.
- **Verdict: Skip.** It's a crypto-token project, the commercial rights aren't in its ToS, and other tools already cover what it offers.

### spawn.co (https://www.spawn.co)
- **What it is:** a Roblox-style platform where you build **multiplayer browser games by chatting with "Savi"** (an AI designer on Claude Opus 5.5 by default). Engine v6.0 (Sep 2026). 2D/3D, places/portals, god-mode editor, mods.
  - You can import GLB/PNG/MP3/WAV, and each game has a Git repo you can clone. You can bring your own coding agent.
- **Availability:** public beta, free. Web + desktop app; iOS beta via Discord. ToS: no one under 13, under 18 needs a parent.
- **Pricing:** free to make and play. Revenue only through in-game "spoins", split **50/50 with Spawn**, inside Spawn only. No paid access or subscriptions for makers.
- **Commercial / IP terms (ToS):**
  - Your game is "yours" (FAQ), **but** you grant Spawn a **perpetual, irrevocable, transferable, multi-tier sublicensable, worldwide licence to use, adapt, make derivatives of, and *sell*** your User Content "in connection with the Services and our business".
  - Your **inputs may be used to train** Spawn's and its providers' ML models. Outputs "may not be unique across users".
  - Disputes go to AAA arbitration.
- **Exports:** "there's nothing to export and nowhere else to ship it". No Steam export. The cloned code is Spawn-engine code, with assets referenced by name rather than bundled.
  - Importing a Godot game means the code is **rewritten to Spawn's engine**, and you leave Godot behind.
- **Pipeline fit:** poor. It's a walled garden, and the licence terms would put Watcher characters and lore under a broad perpetual licence to Spawn.
- **Verdict: Skip for the Watcher IP.** At most, CEC could make a throwaway non-canon toy there for fun, using no Watcher characters, names or lore.

### Google Genie 3 / Project Genie (https://labs.google/projectgenie, help: support.google.com/labs/answer/16875695)
- **What it is:** DeepMind's real-time **world model**. Text, image or Street View (US places) → a navigable world you explore for **60 seconds**, first or third person, with WASD.
  - Known issues listed by Google: control latency, the character running backwards, streams darkening over time.
- **Availability:** **Google AI Ultra only** (personal account, 18+), in 140+ countries. Not available on Ultra for Business. There may be a queue during high demand. It doesn't use AI credits.
- **Pricing:** requires Google AI Ultra. US prices today: **$99.99/mo (Ultra 5×) or $199.99/mo (Ultra 20×)**. Google's May blog said "Ultra $200 subscribers", so check which tier includes Genie before buying.
- **Exports:** **only a downloaded video of your 60-second session.** No meshes, scenes, code or engine export, and no public API. The "export your data" route is a GDPR-style email request, not an asset export.
- **Commercial use:** governed by Google's ToS + Generative AI Prohibited Use Policy. There are no Genie-specific commercial terms I could find, and it's labelled an experimental research prototype. I didn't verify the commercial use of the clips on an official page.
- **Pipeline fit:** none for Godot/Blender. At most it's a mood/previs video generator ("walk the Grey Harbour pier at dusk") for reference.
- **Verdict: Skip.** At least $100/mo just to get 60-second videos that can't be exported to our pipeline. Revisit if Google adds an API or 3D export.

### Google Labs Playground (https://labs.google/playground → playground.google; terms: playground.google/terms)
- **What it is:** an experimental platform (launched 2026-10-07) for **prompt-built 2D/3D browser games** (Gemini + Nano Banana + Lyria). Single player or multiplayer (preview), leaderboards, share by link or publish to the Explore gallery. A Unity Spark integration is coming (waitlist, closed beta later in 2026).
- **Availability:** **US only, 18+**, Google account. **Not Ultra-only**: there's a free creation tier with weekly tokens, and Google One AI plans get higher limits.
- **Pricing:** $0 to start. A subscription only raises limits.
- **Commercial / IP terms (Playground Additional Terms, modified 2026-09-20):**
  - "Google will not claim ownership over Your Games", but Google keeps its rights in the Google-provided assets and features used to make them.
  - You grant Playground the right to monetize your game on Playground (ads), "we will take your permissions" first. No creator payout program exists.
  - You must not remove AI-generated watermarks/labels.
  - You must have rights to any third-party IP. Community guidelines restrict external URLs.
  - Uploaded images are restyled into assets, not embedded as-is.
- **Exports:** third-party write-ups citing Google's Help Center describe **Export → ZIP of HTML/JS/CSS + generated assets**. I could not open that help page myself, so treat it as reported, not verified. Hosted multiplayer and leaderboards probably won't work off-platform.
  - A web-tech export does **not** port into Godot. It would be reference or prototype material only.
- **Pipeline fit:** fine for **quick throwaway gameplay prototypes** (e.g. Grey Harbour Arcade mini-game mechanics, a MEAT Clown Bottomless Stew game) to test the fun before building it properly in Godot. Not a production path.
- **Verdict: Maybe later (low-risk, free).** CEC can try it himself under his own Google account. Keep unreleased canon light or use placeholder names, since published games are public and Google's assets stay Google's. Don't treat anything from it as shippable Watcher content.

### Follow-up summary
| Item | Verdict | Cost | Reason |
|---|---|---|---|
| spawntools.ai | Skip | Free tier; $14.99–74.99/mo | Crypto ($SPAWN token) project; ToS doesn't actually grant output ownership; not related to spawn.co |
| spawn.co | Skip (for Watcher IP) | Free; 50/50 in-platform revenue | Walled garden, no export; ToS takes a perpetual, sublicensable licence to sell your content and trains on your inputs |
| Google Genie 3 (Project Genie) | Skip | Google AI Ultra $99.99–199.99/mo | Only 60 s session videos; no 3D or engine export; no API |
| Google Labs Playground | Maybe later | $0 (more with Google One) | Free US 18+ browser-game prototyping; Google doesn't claim ownership; reported HTML/JS ZIP export, but no Godot path |
