"""Check the reviewed version-specific body before a publisher can create tags."""
from pathlib import Path
import re
import sys

ROOT = Path(__file__).resolve().parents[1]
BASE = "https://github.com/haidaitoubaba/SkiCoach-AI-Community"
SITE = "https://haidaitoubaba.github.io/turnpeek/"


def validate(notes: str, version: str) -> None:
    if not re.fullmatch(r"v(?:0|[1-9]\d*)\.(?:0|[1-9]\d*)\.(?:0|[1-9]\d*)", version):
        raise ValueError("Use an exact stable version")
    targets = ["#user-content-english", "#user-content-chinese"]
    nav = [f"[English]({targets[0]})", f"[简体中文]({targets[1]})"]
    parts = re.split(r'^<a name="(english|chinese)"></a>$', notes, flags=re.M)
    if len(parts) != 5 or parts[1::2] != ["english", "chinese"] or parts[0].strip() != " · ".join(nav):
        raise ValueError("Check language order, top navigation and unique targets")
    asset = f"{BASE}/releases/download/{version}/SkiCoach-AI-Community-{version}-source.zip"
    help_page = f"{BASE}/blob/{version}/docs/setup.md"
    for index, section in enumerate(parts[2::2]):
        language = ["English", "简体中文"][index]
        heading = f"## SkiCoach AI Community {version} · {language}"
        reverse = nav[1 - index]
        if not section.strip().startswith(heading + "\n") or section.count(reverse) != 1:
            raise ValueError("Check version, heading and return navigation")
        if re.findall(r"\]\(([^)]+)\)", section) != [SITE, asset, help_page, targets[1 - index]]:
            raise ValueError("Check the web address, direct source download and versioned help for each language")
        if any(key not in section for key in ("SkiCoach.command", "02_Video_Analysis/Auto", "uv", "1 GB")):
            raise ValueError("Include requirements, launcher, upload limit and report path")


if __name__ == "__main__":
    validate((ROOT / "docs/release-notes.md").read_text(encoding="utf-8"), sys.argv[1])
    if not (ROOT / "docs/setup.md").is_file():
        raise SystemExit("Missing Mac setup guide")
