# claude-skills

- Commit messages must be Conventional Commits (`feat(pr-review): …`, `fix: …`, `docs: …`); CI rejects PRs otherwise. Use `feat!:` only for a real breaking change.
- Never bump `version` in `plugin.json` or `marketplace.json` by hand: every push to `main` releases automatically (see README, "Editing a skill").
