"""Drive the official NVIDIA Kimodo HF Space (nvidia-kimodo.hf.space) headlessly:
set prompt(s) on the timeline, generate, download NPZ + BVH. One browser session per job.
Usage: python drive.py JOBNAME "seconds|prompt" ["seconds|prompt" ...]"""
import asyncio, sys, time, json, os, io
from PIL import Image
from playwright.async_api import async_playwright
OUT = os.environ.get("KIMODO_OUT", "/workspace/watcher-grey-harbour/kimodo-test/raw")
X0, PXF, BAR_Y = 92.0, 4.567, 861   # timeline origin x, px per frame, prompt-row y (1600x1000 viewport)
FPS = 30
job = sys.argv[1]
segs = [(float(s.split("|",1)[0]), s.split("|",1)[1]) for s in sys.argv[2:]]
shots = f"{OUT}/{job}_shots"; os.makedirs(shots, exist_ok=True)
CAL = {"x0": X0, "pxf": PXF}
def fx(frame): return CAL["x0"] + frame * CAL["pxf"]
async def bars(pg):
    """Return list of (left,right) pixel runs of prompt bars on the prompt row (colored, non-grey pixels)."""
    png = await pg.screenshot(clip={"x": 0, "y": BAR_Y - 3, "width": 1600, "height": 6})
    im = Image.open(io.BytesIO(png)).convert("RGB"); w = im.size[0]
    col = [im.getpixel((x, 3)) for x in range(w)]
    isbar = [ (max(c) - min(c)) > 35 and max(c) < 245 for c in col ]
    runs, i = [], 0
    while i < w:
        if isbar[i]:
            j = i
            while j + 1 < w and isbar[j + 1]: j += 1
            if j - i > 20: runs.append((i, j))
            i = j + 1
        else: i += 1
    return runs
async def calibrate(pg, frames_in_first_bar=180):
    r = await bars(pg)
    if r:
        l, rr = r[0][0], r[-1][1]
        CAL["x0"] = float(l); CAL["pxf"] = (rr - l + 1) / frames_in_first_bar
    return r
async def shot(pg, n): await pg.screenshot(path=f"{shots}/{n}.png")
async def edit_bar(pg, x, text):
    await pg.mouse.dblclick(x, BAR_Y); await pg.wait_for_timeout(600)
    await pg.keyboard.press("Control+A"); await pg.keyboard.type(text, delay=5)
    await pg.keyboard.press("Enter"); await pg.wait_for_timeout(600)
async def drag(pg, x1, x2):
    await pg.mouse.move(x1, BAR_Y); await pg.mouse.down(); 
    for i in range(1, 11): await pg.mouse.move(x1 + (x2-x1)*i/10, BAR_Y); await pg.wait_for_timeout(30)
    await pg.mouse.up(); await pg.wait_for_timeout(600)
async def main():
    log = {"job": job, "segments": segs, "t_start": time.strftime("%H:%M:%S")}
    async with async_playwright() as p:
        b = await p.chromium.launch(channel="chrome", headless=True, args=["--use-gl=swiftshader","--enable-webgl","--ignore-gpu-blocklist"])
        ctx = await b.new_context(viewport={"width":1600,"height":1000}, accept_downloads=True)
        pg = await ctx.new_page()
        await pg.goto("https://nvidia-kimodo.hf.space/", timeout=120000)
        await pg.get_by_text("Start Demo").click(timeout=240000)
        try: await pg.get_by_text("Got it").click(timeout=15000)
        except Exception: pass
        await pg.wait_for_timeout(1500)
        if len(segs) > 1:
            await pg.mouse.move(700, BAR_Y)
            await pg.keyboard.down("Shift")
            for _ in range(3): await pg.mouse.wheel(0, 100); await pg.wait_for_timeout(200)
            await pg.keyboard.up("Shift"); await pg.wait_for_timeout(500)
        if len(segs) > 1: CAL["x0"], CAL["pxf"] = 92.0, 3.327   # 3 shift-wheel steps -> 450 frames visible (measured from tick labels)
        log["calib"] = dict(CAL); print("calib", CAL, flush=True)
        await shot(pg, "calib")
        # segment 1: edit default bar (0..179), resize to its duration
        start = 0
        for i, (sec, text) in enumerate(segs):
            nfr = int(sec*FPS) - 1
            if i == 0:
                await edit_bar(pg, fx(40), text)
                cur_end = 179
                if nfr != cur_end: await drag(pg, fx(cur_end + 1)-2, fx(nfr + 1)-2)
            else:
                # click empty space right after previous segment to add a prompt
                await pg.mouse.click(fx(start)+0.4*CAL["pxf"]*30, BAR_Y); await pg.wait_for_timeout(900)
                await shot(pg, f"seg{i}_added")
                await drag(pg, fx(start + 180) - 2, fx(start + nfr + 1) - 2)
                await edit_bar(pg, fx(start) + 0.5 * CAL["pxf"] * 30, text)
            start += nfr + 1
            await shot(pg, f"seg{i}")
            print("seg", i, await pg.evaluate("document.body.innerText.match(/Total duration: ([0-9.]+)/)?.[1]"), flush=True)
        tot = await pg.evaluate("document.body.innerText.match(/Total duration: ([0-9.]+)/)?.[1]")
        log["ui_total_duration"] = tot; print("UI total duration", tot, flush=True)
        await pg.get_by_role("button", name="Generate", exact=True).click()
        t0 = time.time()
        # wait for generation completion notification / button re-enabled
        await pg.get_by_text("Motion generation finished").first.wait_for(timeout=180000)
        await pg.wait_for_timeout(1500)
        log["gen_seconds"] = round(time.time()-t0,1)
        await shot(pg, "generated")
        await pg.get_by_text("Exports", exact=True).last.click(); await pg.wait_for_timeout(1000)
        await shot(pg, "exports")
        nm = await pg.locator("input[value='output']:visible").last.element_handle()
        await nm.fill(job); await nm.press("Enter"); await pg.wait_for_timeout(300)
        async with pg.expect_download(timeout=60000) as dl:
            await pg.get_by_role("button", name="Download", exact=True).click()
        d = await dl.value; await d.save_as(f"{OUT}/{job}.npz"); print("saved npz", flush=True)
        # switch format to BVH
        fmt = await pg.locator("input[value='NPZ']:visible").last.element_handle()
        await fmt.click(); await pg.wait_for_timeout(500)
        await pg.get_by_role("option", name="BVH", exact=True).click(); await pg.wait_for_timeout(800)
        async with pg.expect_download(timeout=60000) as dl:
            await pg.get_by_role("button", name="Download", exact=True).click()
        d = await dl.value; await d.save_as(f"{OUT}/{job}.bvh"); print("saved bvh", flush=True)
        await shot(pg, "done")
        await b.close()
    log["t_end"] = time.strftime("%H:%M:%S")
    json.dump(log, open(f"{OUT}/{job}.log.json","w"), indent=1)
asyncio.run(main())
