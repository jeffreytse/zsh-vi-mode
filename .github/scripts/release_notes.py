#!/usr/bin/env python3
"""Turn release-please's notes into the style of the zsh-vi-mode releases.

usage: release_notes.py vX.Y.Z < generated.md > styled.md

The style is the one of the hand-written v0.12.0 and v0.13.0 notes: a
"🚀 Release" title and an introduction, emoji sections with "(#PR) (sha)"
references, then "🔑 Highlights", an upgrade line and the Full Changelog
link. The introduction and highlights are drafted from the entries; polish
them, and group many fixes by area, by editing the release (CONTRIBUTING.md).

Notes that already have the title are printed unchanged, so a polished
release is never overwritten.
"""
import re
import sys

REPO = 'https://github.com/jeffreytse/zsh-vi-mode'
SECTIONS = [  # (heading, names release-please may give the section)
    ('✨ Features', ('Features',)),
    ('🐛 Bug Fixes', ('Bug Fixes',)),
    ('⚡ Performance', ('Performance', 'Performance Improvements')),
    ('⏪ Reverts', ('Reverts',)),
    ('📚 Documentation', ('Documentation',)),
]
OTHER = '🛠 Chores'


def heading(name):
    """The emoji heading for a release-please section name."""
    bare = re.sub(r'^[^\w]+', '', name).strip()
    for title, names in SECTIONS:
        if bare in names:
            return title
    return OTHER


def entry(text):
    """'* **scope:** add x ([#1](url)) ([abc1234](url))' -> 'Add x (#1) (abc1234)'."""
    text = re.sub(r'\(\[#(\d+)\]\([^)]*\)\)', r'(#\1)', text)
    text = re.sub(r'\(\[([0-9a-f]{7,40})\]\([^)]*\)\)',
                  lambda m: f'({m.group(1)[:7]})', text)
    text = re.sub(r'\[#(\d+)\]\([^)]*\)', r'#\1', text)  # closes/refs lists
    text = re.sub(r'^\*\*[^*]+:\*\*\s*', '', text)         # drop the scope
    return text[:1].upper() + text[1:]


def plain(text):
    """An entry without its references, for the highlights."""
    return re.sub(r'(\s*\((#\d+(, #\d+)*|[0-9a-f]{7})\))+$', '', text)


def parse(body):
    """Return (previous tag or None, {heading: [entries]})."""
    prev = None
    m = re.search(r'/compare/(v?[\w.-]+?)\.\.\.', body)
    if m:
        prev = m.group(1)
    sections, current = {}, None
    for line in body.splitlines():
        h = re.match(r'#{2,4}\s+(.*)', line)
        if h and not h.group(1).startswith('['):
            current = heading(h.group(1))
            sections.setdefault(current, [])
        elif current and re.match(r'\s*[*-]\s+', line):
            indent = len(line) - len(line.lstrip())
            text = entry(re.sub(r'^\s*[*-]\s+', '', line))
            sections[current].append(('  ' * (indent >= 2)) + '* ' + text)
    return prev, {k: v for k, v in sections.items() if v}


def count(n, one, many):
    return f'{n} {one if n == 1 else many}'


def style(tag, body):
    prev, sections = parse(body)
    top = lambda s: [e for e in sections.get(s, []) if e.startswith('* ')]
    feats, fixes, perf = top('✨ Features'), top('🐛 Bug Fixes'), top('⚡ Performance')

    parts = []
    if feats:
        parts.append(f'**{count(len(feats), "new feature", "new features")}**')
    if fixes:
        parts.append(f'**{count(len(fixes), "bug fix", "bug fixes")}**')
    if perf:
        parts.append(f'**{count(len(perf), "performance improvement", "performance improvements")}**')
    what = ', '.join(parts[:-1]) + (' and ' if len(parts) > 1 else '') + (parts[-1] if parts else '')
    since = f' since {prev}' if prev else ''
    intro = (f'This release brings {what}{since}. Upgrading is recommended for all users.'
             if parts else f'This release brings maintenance updates{since}.')

    out = [f'# 🚀 Release {tag}', '', intro, '']
    order = [t for t, _ in SECTIONS] + [OTHER]
    for title in order:
        if title in sections:
            out += [f'## {title}', '', *sections[title], '']

    out += ['### 🔑 Highlights', '', 'This release mainly introduces:', '']
    picks = [f'* **{plain(e[2:])}**' for e in feats[:4]]
    if fixes:
        picks.append(f'* {"Numerous" if len(fixes) > 3 else "Several" if len(fixes) > 1 else "A"} '
                     f'**bug {"fixes" if len(fixes) > 1 else "fix"}** improving reliability')
    if perf:
        picks.append('* **Performance improvements**')
    out += picks or ['* Maintenance updates']
    out += ['', '👉 Upgrading to this version is recommended for the best experience.', '']
    link = f'{REPO}/compare/{prev}...{tag}' if prev else f'{REPO}/commits/{tag}'
    out += [f'**Full Changelog**: {link}']
    return '\n'.join(out) + '\n'


def main():
    if len(sys.argv) != 2:
        sys.exit(__doc__)
    body = sys.stdin.read()
    if body.lstrip().startswith('# 🚀 Release'):
        sys.stdout.write(body)
        return
    sys.stdout.write(style(sys.argv[1], body))


if __name__ == '__main__':
    main()
