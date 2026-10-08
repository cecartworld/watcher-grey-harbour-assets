# Full-size Folding The Fog editions

One folder per full-size book PDF from CEC's Drive (read-only). Each folder's README gives the exact size, how many pieces under 95 MiB it needs, and its status.

**Status (8 Oct 2026, PT): none of the 8 could be downloaded.** The Drive tools cap downloads at 100 MB (DownloadFile) and 10 MB (download_file_content), and Drive gives no text or snippets for these files. What could be learned from nearby Drive files is in `../BOOKS-NEW-LORE.md`.

| Folder | Drive title | Bytes | MiB | Pieces (95 MiB) | Pieces (95 MB) |
|---|---|---|---|---|---|
| `final-poetry-placement-4-13-2026/` | Folding The Fog - FINAL POETRY PLACEMENT 4-13-2026.pdf | 331,636,766 | 316.3 | 4 | 4 |
| `4-12-2026/` | Folding The Fog - The Watcher of Grey Harbour 4-12-2026.pdf | 170,390,899 | 162.5 | 2 | 2 |
| `preface-octopus-librarian/` | Folding The Fog - The Watcher of Grey Harbour - Preface by Octopus Librarian.pdf | 318,723,991 | 304.0 | 4 | 4 |
| `full-book/` | The Watcher of Grey Harbour - Folding The Fog - Full Book | 288,319,885 | 275.0 | 3 | 4 |
| `new-edit-3/` | Folding The Fog - The Watcher of Grey Harbour - NEW EDIT 3.pdf | 290,866,182 | 277.4 | 3 | 4 |
| `newest-edit/` | Folding The Fog - The Watcher of Grey Harbour - NEWEST EDIT.pdf | 290,869,057 | 277.4 | 3 | 4 |
| `watcher-2/` | Folding The Fog - The Watcher of Grey Harbour 2.pdf | 288,341,747 | 275.0 | 3 | 4 |
| `watcher-plain/` | Folding The Fog - The Watcher of Grey Harbour.pdf | 288,348,658 | 275.0 | 3 | 4 |
| **Total** | | 2,267,497,185 | 2162 | 25 | 30 |

`split_book.py` does the splitting and text extraction once a PDF is on the box. It was tested on the 50 MiB NEW EDIT PDF: 3 pieces, with text and OCR for each.

`_related-drive-assets/` holds the small files from these books' Drive folders that were read for lore: the submission docx and the page-art PNG/JPG cards, plus their extracted text in `txt/`.
