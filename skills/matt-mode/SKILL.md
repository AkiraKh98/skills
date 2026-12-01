---
name: matt-mode
description: Turn a project over to the mattpocock skills workflow. Sets up the issue tracker and domain docs if missing, writes the working agreement (route each task to its skill, one PR per finished feature carrying its docs, CI only on non-docs changes) into the project's agent file, then routes the task at hand.
disable-model-invocation: true
---

# Matt mode

The user typed this to say: in this project, work the way the mattpocock skills
describe, every time, in every session. Your job is to make that true on disk
(so later sessions inherit it without the command) and then get on with the
task.

The sibling skills live next to this one in the same plugin. Read them from
there, never from memory:

- `${CLAUDE_PLUGIN_ROOT}/skills/engineering/setup-matt-pocock-skills/SKILL.md`
- `${CLAUDE_PLUGIN_ROOT}/skills/engineering/ask-matt/SKILL.md`

If `CLAUDE_PLUGIN_ROOT` is unset, find them with
`find ~/.claude/plugins -path '*setup-matt-pocock-skills/SKILL.md'`.

## 1. Setup, if missing

Look for an `## Agent skills` block in `AGENTS.md` or `CLAUDE.md` at the repo
root. If it is there and `docs/agents/` exists, skip to step 2.

Otherwise read `setup-matt-pocock-skills/SKILL.md` and follow it in full:
explore, ask section by section, confirm, write. The user typing `/matt-mode`
is their request to run it. Lead with these recommendations, which are the
user's standing preferences:

- **Agent file.** Neither exists: recommend `AGENTS.md` holding the content and
  a `CLAUDE.md` whose only line is `@AGENTS.md`, so Codex and Claude read the
  same rules. One exists: edit that one, as the setup skill says.
- **Issue tracker.** GitHub remote: GitHub Issues with the default triage
  labels. Create any default label the repo lacks (`gh label create`).
- **Domain docs.** Single-context unless the setup skill finds monorepo
  signals. If the repo already keeps a glossary or decision log under another
  name, say so and point `docs/agents/domain.md` at it rather than starting a
  second one.

## 2. The working agreement

Add this block to the same agent file, after `## Agent skills`. If a
`## Working agreement (matt-mode)` block already exists, replace it in place.
Do not touch the rest of the file.

```markdown
## Working agreement (matt-mode)

- **Every task goes to its skill.** Route by the map in `/ask-matt`: ideas
  through `/grill-with-docs`, multi-session builds through `/to-spec` and
  `/to-tickets`, building through `/implement` (which drives `/tdd` and
  `/code-review`), hard bugs through `/diagnosing-bugs`, and so on. Invoke a
  skill directly when you can. When a skill can only be started by the user,
  name the command in one line and wait for them to type it.
- **Tickets are issues, not PRs.** One feature is one branch and one PR. The
  PR closes every ticket it finishes (`Closes #12, closes #13`). Never a PR
  per ticket.
- **Finished means pushed.** When the feature is finished and its checks pass
  locally: commit on the feature branch, push, open the PR. Do not stop at a
  local commit, and do not open the PR before the work is done (a draft PR
  only if the user asks). Merging stays with the user or the reviewer.
- **The PR carries its docs.** Any README, doc, glossary entry or ADR that
  the change makes stale is updated in the same PR, never in a separate docs
  PR. The PR body has two lists: what changed, and which docs changed with it
  (or "no docs affected", with the reason).
- **A design ships with what it designs.** A design doc, spec or ADR for
  work not built yet is not a PR on its own. It rides in the PR that builds
  it. When the build is in another repo, the design PR is opened as a draft,
  each PR links the other, and the design PR is marked ready and merged
  together with the build PR.
- **No follow-up PRs.** While a PR for the work is open, every further change
  to it (a fix, a doc, a status line) is a commit on its branch, never a new
  PR. After a merge, do not open a PR only to record that it merged: the
  status page catches up in the next feature PR.
- **CI only for significant changes.** A PR that touches only documentation
  (`docs/**`, `**/*.md`) skips CI. Anything else runs it.
```

## 3. CI that skips docs-only PRs

Look in `.github/workflows/` for workflows triggered by `pull_request`. For
each one, propose adding to its `pull_request` trigger:

```yaml
  pull_request:
    paths-ignore:
      - "docs/**"
      - "**/*.md"
```

Before proposing it, check that none of that workflow's jobs lints or builds
markdown (a docs site, a link checker, a markdown linter). If one does, leave
that workflow alone and say why.

Then check whether a workflow's checks are **required** to merge
(`gh api repos/<owner>/<repo>/branches/<default>/protection`, and rulesets).
A required check that never starts leaves a docs-only PR waiting forever. If
any are required, do not use `paths-ignore`: instead add a first job that
diffs the PR against its base and have the other jobs run only when something
outside the docs paths changed, so the check still reports.

Show the diff, apply it on a yes. No CI in the repo: skip this step silently.

## 4. Commit the setup

Everything this command wrote is work like any other: put it on a branch
(`matt-mode-setup` unless the user is already on a feature branch), and under
the working agreement it is committed, pushed and opened as a PR once the
setup is finished, with the PR body listing the files written.

Follow the user's own commit rules (for example, no co-author trailers if
their instructions say so).

## 5. Then the task

If the user brought a task with the command, read `ask-matt/SKILL.md`, say in
one line which skill or flow fits and why, and start it (or name the command
for them to type, if it is user-only). With no task, say the project is in
matt mode and stop.
