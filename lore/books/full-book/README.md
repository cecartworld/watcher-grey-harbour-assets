# The Watcher of Grey Harbour - Folding The Fog - Full Book

| | |
|---|---|
| Drive file ID | `11Cq7mjHZmCIyko26NLuKpBBMBGHVnTyc` |
| Size | 288,319,885 bytes (275.0 MiB) |
| Pieces needed (under 95 MiB each) | **3**, about 92 MiB each (if 95 MB means 95,000,000 bytes: 4) |
| Date | Uploaded to Drive Sep 17, 2026 9:32 AM PT |
| Status | **Not downloaded.** No pieces or text yet |

## Why it isn't here
Every sanctioned route was tried on 8 Oct 2026 (PT). All of them failed:
- DownloadFile: "Nothing was downloaded: file <id> on user-Google-drive is over the 100.0 MB limit for DownloadFile." (tried on all 8)
- Drive connector download_file_content: "File too large for download, over limit of 10 MB. For downloading larger files, use the standard Google Drive API." (tested on 4-12-2026, the smallest; the 10 MB cap rules out all eight)
- Drive connector read_file_content: returned empty fileContent (tried on all 8); get_file_metadata (MAX snippet): empty contentSnippet; fullText search: no index hits.

No other route was used: no browser, cookies or tokens, and nothing on Drive was changed, copied or shared.

## Closest lore already on the box
No exact twin. Its size is within 30 KB of '2' and 'plain', so it is probably the same edition re-saved. The closest text is '2 - compressed' (lore/text/).

## How to fill this folder
1. Get the PDF onto the box without touching Drive. For example, CEC downloads it on his computer ("MoneyMaker", offline right now) and the agent pulls it in with CopyToBox, which has no size limit.
2. Run:
   `python3 ../split_book.py source.pdf . --limit-mb 95 --title "The Watcher of Grey Harbour - Folding The Fog - Full Book" --drive-id 11Cq7mjHZmCIyko26NLuKpBBMBGHVnTyc`
   This writes `part-01_pNNN-NNN.pdf` … pieces, a `text/` file for each piece (pdftotext, with tesseract OCR for image-only pages) and rewrites this README with the page ranges.
3. Delete `source.pdf` once the pieces check out.
