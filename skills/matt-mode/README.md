# matt-mode: install on a new machine

This fork (AkiraKh98/skills) is mattpocock/skills plus one skill, `/matt-mode`.
A daily GitHub Action merges upstream into `main`; if it fails, run
`scripts/sync-upstream.sh` from a clone.

On each machine, once:

```bash
claude plugin marketplace add AkiraKh98/skills
```

```bash
claude plugin install mattpocock-skills@mattpocock
```

Then turn on auto-update so upstream changes arrive by themselves: in a Claude
Code session open `/plugin`, go to Marketplaces, pick `mattpocock`, turn on
auto-update. (Or add `"autoUpdate": true` to the `mattpocock` entry under
`extraKnownMarketplaces` in `~/.claude/settings.json`.)

In a project, type `/matt-mode` once. It writes the setup and the working
agreement into the project's `AGENTS.md`, so later sessions there follow it
without the command.

If the claude.ai copy of mattpocock-skills is also installed on a machine,
remove one of the two, or every skill shows up twice.
