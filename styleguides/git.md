---
category: styleguide
tool: git
---

# Git Style Guide

## Branches

| Branch | Purpose |
|---|---|
| `master` | Stable, reviewed releases only — **never commit directly** |
| `development` | Ongoing development — default working branch |
| `feature/<name>` | Short-lived branches per session/feature — always branch off `development` |

### Rules

- At the start of each session, create a new `feature/<name>` branch from `development`
- Delete feature branches after merging into `development`
- **Never merge into `development` or `master` autonomously** — always wait for explicit approval
- Merges into `master` happen **only on explicit instruction** and only when the state is complete and error-free
- Releases on `master` are marked with a **version tag** (e.g. `v0.1.0`, `v1.0.0`)

### Workflows

#### Session start: branch check

Before starting any work, check the active branch:

```bash
git branch --show-current
```

- If the branch is `master`, `development`, or starts with `feature/` — proceed as normal
- If the branch name does **not** match any of the above conventions, ask the user:
  - Continue on the current branch as-is?
  - Or create a new `feature/<name>` branch from `development`?

**Never assume an unconventional branch name is intentional — always confirm.**

---

#### Standard development

```bash
git checkout development
git pull origin development
git checkout -b feature/my-feature

# ... make changes, commit ...

git checkout development
git merge --no-ff feature/my-feature
git branch -d feature/my-feature
```

#### Create a release

```bash
git checkout master
git merge development
git tag -a v1.0.0 -m "Release version 1.0.0"
git push origin master --tags
git checkout development
```

---

## Commit Messages

### Format

```
<Type>: <short description>
```

- Prefer written in **English**, use most recent used language
- Short description is imperative, lowercase after the colon (e.g. `Add: user auth module`)
- Commit in **small, atomic steps** — one logical change per commit

### Types

| Type | Meaning |
|---|---|
| `Add:` | New files or features |
| `Upd:` | Larger updates to existing code (e.g. function signatures, engine-version changes) |
| `Chg:` | Small changes (e.g. values, flags, minor adjustments) |
| `Fix:` | Bug fixes |
| `Del:` | Deletion of code or logic |
| `Ref:` | Refactoring (no functional change) |
| `Ren:` | Renames |
| `Mve:` | File moves |
| `Rem:` | File deletions |
| `Docs:` | Documentation changes |

### Examples

```
Add: player inventory system
Fix: collision not detected on steep slopes
Upd: rework player movement parameters for Godot 4.3
Chg: increase jump force from 400 to 500
Docs: add setup instructions to README
Ref: extract damage calculation into separate function
```
