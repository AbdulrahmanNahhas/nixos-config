#!/usr/bin/env python3
"""Static Markdown FULL-review contract checks; NOT an artistic/factual grader.

Usage: python3 scripts/check_review.py review.md series [--json]
Only Markdown FULL reviews with explicit axis and screening rows are supported.
Host-native rich UI (DIL, JSX, HTML) requires a different renderer-specific test.
"""

from __future__ import annotations

import argparse
import json
import re
import sys
from pathlib import Path
from typing import cast

AXES = {
    "series": [
        "القصة والبناء السردي",
        "الشخصيات وتطورها",
        "العمق الفكري والنفسي",
        "العالم والبيئة",
        "الإخراج والتنفيذ البصري",
        "الحوار والكتابة",
        "الموسيقى والصوت",
        "الإيقاع والاستمرارية / النهاية",
    ],
    "film": [
        "القصة والبناء السردي",
        "الشخصيات وتطورها",
        "العمق والأثر العاطفي",
        "الإخراج والتنفيذ البصري",
        "الموسيقى والصوت",
        "الإيقاع والتماسك",
    ],
    "novel": [
        "القصة والبناء السردي",
        "الشخصيات وتطورها",
        "العمق الفكري والنفسي",
        "العالم والبيئة",
        "الأسلوب الأدبي والحوار",
        "الإيقاع والأثر العاطفي",
    ],
    "manga": [
        "القصة والبناء السردي",
        "الشخصيات وتطورها",
        "العمق الفكري والنفسي",
        "الرسم والهوية الفنية",
        "الإخراج البصري وتسلسل اللوحات",
        "الإيقاع والتماسك",
    ],
    "story-game": [
        "القصة والسرد",
        "الشخصيات",
        "العمق الفكري والنفسي",
        "القتال وأسلوب اللعب",
        "العالم والاستكشاف",
        "الرسومات والتوجه الفني",
        "الموسيقى والصوت",
        "التصميم التقني والتوازن",
    ],
    "gameplay-game": [
        "أسلوب اللعب والميكانيكيات",
        "عمق الأنظمة والخيارات",
        "تصميم المراحل أو المحتوى",
        "التحدي والتوازن",
        "التحكم وواجهة الاستخدام",
        "الهوية البصرية والرسومات",
        "الموسيقى والمؤثرات الصوتية",
        "الأداء التقني وإعادة اللعب",
    ],
}
CATEGORIES = ["المحتوى الجنسي والشذوذ", "العنف والدماء", "المخالفات العقدية للإسلام"]
SEVERITY = ["معلومات غير كافية", "لا يوجد", "منخفض", "متوسط", "مرتفع"]
VERDICTS = [
    "أنصح به بشدة",
    "لا أنصحك به",
    "أنصح به",
    "بشروط",
    "بتحفظ",
    "غير موصى به لك",
]
SCORE = re.compile(r"(?<![\d.])(?:10(?:\.0)?|[0-9](?:\.\d)?)/10(?!\d)")
NO_SCORE = re.compile(r"غير قابل للتقييم|[—–](?!\w)")
HEADER = re.compile(r"(?m)^\s*#{1,4}\s+(.+?)\s*$")


def extract_section(text: str, title: str) -> tuple[str, int, int] | None:
    headers = list(HEADER.finditer(text))
    for i, m in enumerate(headers):
        norm = re.sub(r"[*_`#]", "", m.group(1)).strip()
        if norm == title:
            end = headers[i + 1].start() if i + 1 < len(headers) else len(text)
            return text[m.end() : end], m.start(), end
    return None


def extract_labeled_score(text: str) -> str | None:
    match = re.search(r"التقييم النقدي[^\n]{0,100}", text)
    if match:
        m = SCORE.search(match.group(0))
        if m:
            return m.group(0)
        if "غير قابل للتقييم" in match.group(0):
            return "غير قابل للتقييم"
    return None


def extract_labeled_verdict(text: str) -> str | None:
    match = re.search(r"التوصية الشخصية[^\n]{0,130}", text)
    if not match:
        return None
    s = match.group(0)
    for verdict in VERDICTS:
        if verdict in s:
            return "لا أنصحك به" if verdict == "غير موصى به لك" else verdict
    return None


def validate(review: str, medium: str) -> list[str]:
    if medium not in AXES:
        return [f"Unknown medium: {medium}"]
    issues: list[str] = []
    lines = [x.strip() for x in review.splitlines() if x.strip()]
    first = lines[0] if lines else ""
    if not re.match(r"^[\u0621-\u064A]", first) or not re.search(r"[.؟!]$", first):
        issues.append(
            "First visible line must be a complete informative Arabic sentence."
        )

    ratings = extract_section(review, "التقييم التفصيلي")
    if ratings is None:
        issues.append("Missing 'التقييم التفصيلي' section.")
    else:
        body = ratings[0]
        found_positions: list[int] = []
        for axis in AXES[medium]:
            matching = [
                (i, line) for i, line in enumerate(body.splitlines()) if axis in line
            ]
            if len(matching) != 1:
                issues.append(
                    f"Axis must appear exactly once: {axis!r} (found {len(matching)})."
                )
                continue
            line_no, line = matching[0]
            found_positions.append(line_no)
            after = line.split(axis, 1)[1]
            if not (SCORE.search(after) or NO_SCORE.search(after)):
                issues.append(f"Axis has no explicit score/NA: {axis!r}.")
        if found_positions != sorted(found_positions):
            issues.append("Axes are out of order.")
        # False-positive guard: extra actual scoring lines should not be introduced.
        unlabelled = [
            line
            for line in body.splitlines()
            if SCORE.search(line)
            and not any(axis in line for axis in AXES[medium])
            and not line.strip().startswith("| ---")
        ]
        if unlabelled:
            issues.append("Unexpected additional scored row(s) in detailed ratings.")

    screening = extract_section(review, "مدى الملاءمة")
    if screening is None:
        issues.append("Missing 'مدى الملاءمة' section.")
    else:
        body = screening[0]
        found_positions = []
        for category in CATEGORIES:
            matching = [
                (i, line)
                for i, line in enumerate(body.splitlines())
                if category in line
            ]
            if len(matching) != 1:
                issues.append(
                    f"Screening category must appear exactly once: {category!r} (found {len(matching)})."
                )
                continue
            line_no, line = matching[0]
            found_positions.append(line_no)
            after = line.split(category, 1)[1]
            if not any(severity in after for severity in SEVERITY):
                issues.append(
                    f"Screening category has no explicit severity/unknown: {category!r}."
                )
        if found_positions != sorted(found_positions):
            issues.append("Screening categories are out of order.")
        # In a Markdown suitability table a fourth severity-coded row is invalid;
        # explanatory prose paragraphs remain permitted.
        for line in body.splitlines():
            if not line.lstrip().startswith("|") or not any(
                tag in line for tag in SEVERITY
            ):
                continue
            if not any(category in line for category in CATEGORIES):
                issues.append("Unexpected fourth severity-coded screening row.")

    verdict = extract_section(review, "الحكم النهائي")
    if verdict is None:
        issues.append("Missing 'الحكم النهائي' section.")
    else:
        hero_text = review[: ratings[1] if ratings else verdict[1]]
        hero_score, final_score = (
            extract_labeled_score(hero_text),
            extract_labeled_score(verdict[0]),
        )
        hero_verdict, final_verdict = (
            extract_labeled_verdict(hero_text),
            extract_labeled_verdict(verdict[0]),
        )
        if not hero_score or not final_score:
            issues.append(
                "Hero and verdict must both show a labeled editorial score/NA."
            )
        elif hero_score != final_score:
            issues.append(f"Editorial score mismatch: {hero_score} vs {final_score}.")
        if not hero_verdict or not final_verdict:
            issues.append(
                "Hero and verdict must both show a labeled personal recommendation."
            )
        elif hero_verdict != final_verdict:
            issues.append(
                f"Recommendation mismatch: {hero_verdict} vs {final_verdict}."
            )
    return issues


def main(argv: list[str] | None = None) -> int:
    parser = argparse.ArgumentParser(description=__doc__)
    _ = parser.add_argument("file", type=Path)
    _ = parser.add_argument("medium", choices=AXES)
    _ = parser.add_argument("--json", action="store_true")
    args = parser.parse_args(argv)
    errors = validate(
        cast(Path, args.file).read_text(encoding="utf-8"), cast(str, args.medium)
    )
    if cast(bool, args.json):
        print(
            json.dumps(
                {
                    "pass": not bool(errors),
                    "issues": errors,
                    "scope": "static Markdown FULL structural checks only",
                },
                ensure_ascii=False,
                indent=2,
            )
        )
    else:
        print(
            "PASS: Markdown FULL structure; no semantic/model verification"
            if not errors
            else "FAIL:"
        )
        for error in errors:
            print(" -", error)
    return int(bool(errors))


if __name__ == "__main__":
    sys.exit(main())
