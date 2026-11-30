#!/usr/bin/env python3
"""Conventional-commit check and automatic release for the marketplace.

    scripts/release.py lint <base> <head> [--title "<PR title>"]
        Fail if any non-merge commit in base..head (or the PR title) is not a
        conventional commit. CI runs this on every PR.

    scripts/release.py release [--dry-run]
        Read the commits since the last release, work out the bump, write the
        new version into both manifests and the release notes into
        .release-notes.md, and print the new version. Prints nothing when
        nothing since the last release ships. CI runs this on every push to main.

Bump rules, highest wins:
    breaking (`type!:` or a `BREAKING CHANGE:` footer)   major
    feat                                                 minor
    fix, perf, refactor, revert                          patch
    any other type that touches plugins/                 patch
    anything else (docs, ci, chore outside plugins/...)  no release

The last rule is there because the version is what installs key their cache
on: a change to shipped files with no bump never reaches anyone.
"""
import json, re, subprocess, sys

PLUGIN = "plugins/chriscole-skills/.claude-plugin/plugin.json"
MARKETPLACE = ".claude-plugin/marketplace.json"
PLUGIN_NAME = "chriscole-skills"
NOTES = ".release-notes.md"

TYPES = "feat|fix|perf|refactor|revert|docs|style|test|build|ci|chore"
HEADER = re.compile(rf"^(?P<type>{TYPES})(?:\((?P<scope>[\w./-]+)\))?(?P<bang>!)?: \S")
GITHUB_REVERT = re.compile(r'^Revert ".+"$')  # what GitHub's Revert button writes
RELEASE = re.compile(r"^chore\(release\): ")
BREAKING = re.compile(r"^BREAKING[ -]CHANGE: ", re.M)

LEVELS = {None: 0, "patch": 1, "minor": 2, "major": 3}


def git(*args):
    return subprocess.run(["git", *args], check=True, capture_output=True, text=True).stdout


def commits(rev_range):
    """(sha, subject, body) for each non-merge commit, oldest first."""
    out = git("log", "--no-merges", "--reverse", "--format=%H%x1f%s%x1f%b%x1e", rev_range)
    for rec in out.split("\x1e"):
        rec = rec.strip("\n")
        if rec:
            sha, subject, body = rec.split("\x1f")
            yield sha, subject, body


def valid(subject):
    return bool(HEADER.match(subject) or GITHUB_REVERT.match(subject))


HELP = f"""
Commits here must follow Conventional Commits: `type(scope): summary`, where type is one of
{TYPES.replace('|', ', ')}. Add `!` after the type (or a `BREAKING CHANGE:` footer) for a breaking change.
  feat(pr-review): number the Worth its own PR items
  fix(pr-review): ask about pushing only where the answer counts
To fix: reword the commits (`git rebase -i <base>`, then `reword`) and force-push,
or squash-merge with a conventional PR title.
"""


def lint(base, head, title=None):
    bad = [(sha[:7], s) for sha, s, _ in commits(f"{base}..{head}") if not valid(s)]
    if title is not None and not valid(title):
        bad.append(("PR title", title))
    for where, subject in bad:
        print(f"::error::{where}: not a conventional commit: {subject}")
    if bad:
        print(HELP)
        return 1
    print("All commits are conventional.")
    return 0


def current_version():
    return json.load(open(PLUGIN))["version"]


def last_release(version):
    """The commit the current version was released at."""
    if git("tag", "--list", f"v{version}").strip():
        return f"v{version}"
    # Before the first tag: the last commit that changed the plugin version.
    return git("log", "-1", "--format=%H", "-G", '"version"', "--", PLUGIN).strip()


def touches_plugins(sha):
    files = git("diff-tree", "--no-commit-id", "--name-only", "-r", sha).split()
    return any(f.startswith("plugins/") for f in files)


def bump_for(sha, subject, body):
    if RELEASE.match(subject):
        return None
    m = HEADER.match(subject)
    if m and (m["bang"] or BREAKING.search(body)):
        return "major"
    if m and m["type"] == "feat":
        return "minor"
    if GITHUB_REVERT.match(subject) or (m and m["type"] in ("fix", "perf", "refactor", "revert")):
        return "patch"
    return "patch" if touches_plugins(sha) else None


def next_version(version, level):
    major, minor, patch = map(int, version.split("."))
    if level == "major":
        return f"{major + 1}.0.0"
    if level == "minor":
        return f"{major}.{minor + 1}.0"
    return f"{major}.{minor}.{patch + 1}"


def set_version(path, old, new):
    text = open(path).read()
    pattern = f'"version": "{re.escape(old)}"'
    if len(re.findall(pattern, text)) != 1:
        sys.exit(f"{path}: expected exactly one \"version\": \"{old}\"")
    open(path, "w").write(re.sub(pattern, f'"version": "{new}"', text))


def notes(shipped):
    sections = [("major", "Breaking changes"), ("minor", "Features"), ("patch", "Fixes and other changes")]
    out = []
    for level, heading in sections:
        lines = [f"- {s} ({sha[:7]})" for sha, s, l in shipped if l == level]
        if lines:
            out += [f"### {heading}", *lines, ""]
    return "\n".join(out)


def release(dry_run=False):
    old = current_version()
    entry = [p for p in json.load(open(MARKETPLACE))["plugins"] if p["name"] == PLUGIN_NAME]
    if not entry or entry[0].get("version") != old:
        sys.exit(f"{MARKETPLACE} and {PLUGIN} disagree on the version; fix that by hand first.")

    shipped = []
    for sha, subject, body in commits(f"{last_release(old)}..HEAD"):
        level = bump_for(sha, subject, body)
        if level:
            shipped.append((sha, subject, level))
    if not shipped:
        print(f"Nothing to release since {old}.", file=sys.stderr)
        return 0

    level = max((l for _, _, l in shipped), key=LEVELS.get)
    new = next_version(old, level)
    print(f"{old} -> {new} ({level})", file=sys.stderr)
    if dry_run:
        print(notes(shipped), file=sys.stderr)
    else:
        set_version(PLUGIN, old, new)
        set_version(MARKETPLACE, old, new)
        open(NOTES, "w").write(notes(shipped))
    print(new)
    return 0


def main(argv):
    if len(argv) >= 3 and argv[0] == "lint":
        title = argv[argv.index("--title") + 1] if "--title" in argv else None
        return lint(argv[1], argv[2], title)
    if argv and argv[0] == "release":
        return release(dry_run="--dry-run" in argv)
    print(__doc__)
    return 2


if __name__ == "__main__":
    sys.exit(main(sys.argv[1:]))
