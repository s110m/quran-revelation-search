"""Generate the offline data asset consumed by the Flutter application.

Run from the repository root with::

    python tools/export_flutter_data.py

The Python tables remain the editable source of truth. Keeping generation in
one place prevents the desktop and mobile implementations from drifting.
"""

from __future__ import annotations

import json
import sys
from pathlib import Path


ROOT = Path(__file__).resolve().parents[1]
sys.path.insert(0, str(ROOT))

from search_software import (  # noqa: E402
    QURAN_TEXT,
    SURAH_NO_TO_NAME,
    normalize_arabic,
    table,
)


OUTPUT = ROOT / "quran_app" / "assets" / "data" / "quran_data.json"


def build_payload() -> dict:
    verses = []
    for surah_number, ayahs in QURAN_TEXT.items():
        surah_name = SURAH_NO_TO_NAME[surah_number]
        for ayah_number, text in ayahs.items():
            verses.append(
                {
                    "surahNumber": surah_number,
                    "surahName": surah_name,
                    "ayahNumber": ayah_number,
                    "text": text,
                    "normalizedText": normalize_arabic(text),
                }
            )

    metadata = []
    name_to_number = {name: number for number, name in SURAH_NO_TO_NAME.items()}
    for row in table:
        metadata.append(
            {
                "surahNumber": row.get("surah_no") or name_to_number[row["surah"]],
                "surahName": row["surah"],
                "ranges": [list(value) for value in row["ranges"]],
                "topic": row["topic"],
                "year": row["year"],
                "revelationOrder": row["revelation_order"],
            }
        )

    return {"schemaVersion": 1, "verses": verses, "metadata": metadata}


def main() -> None:
    OUTPUT.parent.mkdir(parents=True, exist_ok=True)
    OUTPUT.write_text(
        json.dumps(build_payload(), ensure_ascii=False, separators=(",", ":")),
        encoding="utf-8",
    )
    print(f"Wrote {OUTPUT.relative_to(ROOT)} ({OUTPUT.stat().st_size:,} bytes)")


if __name__ == "__main__":
    main()
