"""Fix words that speech recognition often gets wrong (names, titles, slang) in an SRT file.

자주 틀리는 단어(고유명사, 작품 이름 등)를 SRT 자막에서 한 번에 고칩니다.

usage: python3 fix_words.py <file.srt> <words.txt>
words.txt: one rule per line, "wrong => right". Lines starting with # are ignored.
Only subtitle text lines are changed; numbers and timecodes are left alone.
"""
import re
import sys


def load_rules(path):
    rules = []
    with open(path, encoding="utf-8") as f:
        for line in f:
            line = line.strip()
            if not line or line.startswith("#") or "=>" not in line:
                continue
            wrong, right = (s.strip() for s in line.split("=>", 1))
            if wrong:
                rules.append((wrong, right))
    # longest first, so "듐 파트2" is fixed before "듐"
    return sorted(rules, key=lambda r: -len(r[0]))


def fix(srt_path, rules):
    timecode = re.compile(r"^\d{2}:\d{2}:\d{2}[,.]\d{3} --> ")
    with open(srt_path, encoding="utf-8") as f:
        lines = f.read().split("\n")
    changed = 0
    for i, line in enumerate(lines):
        if not line.strip() or line.strip().isdigit() or timecode.match(line):
            continue
        new = line
        for wrong, right in rules:
            new = new.replace(wrong, right)
        if new != line:
            lines[i] = new
            changed += 1
    with open(srt_path, "w", encoding="utf-8") as f:
        f.write("\n".join(lines))
    return changed


if __name__ == "__main__":
    if len(sys.argv) != 3:
        sys.exit(__doc__)
    n = fix(sys.argv[1], load_rules(sys.argv[2]))
    print(f"{sys.argv[1]}: fixed {n} line(s)")
