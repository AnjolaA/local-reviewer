# PR Reviewer – AI-Assisted Code Review Skill

A local PR review tool that runs under your own GitHub identity — no bots, no GitHub Apps required. Powered by AI with deep expertise in DevOps, Terraform, Jenkins, Kubernetes, Docker, YAML, Ansible, and cloud infrastructure.


---

## Prerequisites

| Tool | Purpose | Install |
|------|---------|---------|
| [GitHub CLI (`gh`)](https://cli.github.com/) | Fetch PR diffs and post comments | `brew install gh` / `apt install gh` |
| `gh auth login` | Authenticate with GitHub | Run once after installing `gh` |
| Claude Code **or** VS Code + GitHub Copilot | Execute the skill | See below |

---

## Installation

### Interactive (recommended)

```bash
git clone <repo-url>
cd pr-reviewer
./install.sh
```

You will be prompted to choose:

```
  PR Reviewer – Skill Installer
  ─────────────────────────────

  Where would you like to install?

    1) Claude Code   (~/.claude/skills/pr-reviewer/)
    2) GitHub Copilot  (~/.vscode/prompts/)
    3) Both

  Enter choice [1/2/3]:
```

### Non-interactive (CI / dotfile scripts)

```bash
./install.sh --claude     # Claude Code only
./install.sh --copilot    # GitHub Copilot only
./install.sh --both       # Both
```

---

## Usage

### Claude Code

```
/pr-reviewer <PR_NUMBER_OR_URL> [flags]
```

### GitHub Copilot Chat (VS Code)

```
@pr-reviewer <PR_NUMBER_OR_URL> [flags]
```

---

## Flags

| Flag | Description | Default |
|------|-------------|---------|
| `--mode=<mode>` | Review focus (see modes below) | `general` |
| `--inline-comments` | Post per-line comments on the PR | off |
| `--dry-run` | Print review but post nothing to GitHub | off |
| `--output=json` | Output findings as JSON instead of Markdown | `markdown` |
| `--repo=owner/repo` | Override repo detection | auto-detected |

---

## Review Modes

| Mode | Focus |
|------|-------|
| `general` | Bugs, code smells, performance, security, test gaps, policy |
| `security` | OWASP Top 10, injection, auth flaws, hardcoded secrets, PII |
| `performance` | N+1 queries, complexity, memory, blocking I/O, cache bugs |
| `compliance` | PII exposure, data retention, deprecated libs, licence issues |
| `devops` | Infrastructure & pipeline files only (see specialist lenses below) |

> **Auto-detection:** Regardless of mode, the reviewer automatically applies specialist lenses based on the file types present in the PR diff.

---

## Specialist Lenses (auto-applied)

| Files detected | Lens applied |
|---------------|-------------|
| `*.tf`, `*.tfvars` | Terraform — state backend, IAM least-privilege, version pinning, destroy risk |
| `Jenkinsfile`, `jenkins/**` | Jenkins — credentials binding, Groovy injection, timeout/retry |
| `.github/workflows/*.yml` | GitHub Actions — `pull_request_target` risk, SHA-pinned actions, token scoping |
| `.gitlab-ci.yml` | GitLab CI — stage design, secret handling, runner config |
| `Dockerfile*` | Docker — non-root user, multi-stage builds, secret leakage |
| `k8s/**`, `helm/**`, `charts/**` | Kubernetes/Helm — resource limits, probes, RBAC, NetworkPolicy |
| `docker-compose*.yml` | Docker Compose — secret injection, port exposure |
| `ansible/**`, `playbooks/**` | Ansible — idempotency, `no_log`, vault usage |
| `serverless.yml`, CloudFormation | Serverless/CFN — IAM scope, `DeletionPolicy`, `NoEcho` |
| Any `*.yml` / `*.yaml` | General YAML — tabs, boolean gotchas, duplicate keys |

---

## Examples

```bash
# Basic review of PR #42
/pr-reviewer 42

# Security-focused review with inline comments
/pr-reviewer 42 --mode=security --inline-comments

# DevOps/infra review (Terraform, Jenkins, K8s, etc.)
/pr-reviewer 42 --mode=devops

# Full URL, dry-run to preview without posting
/pr-reviewer https://github.com/org/repo/pull/42 --dry-run

# JSON output for scripting/automation
/pr-reviewer 42 --output=json

# Explicit repo for use outside a git directory
/pr-reviewer 42 --repo my-org/my-repo --mode=compliance
```

---

## Output Format

Each review produces:

- **Summary** — 2–4 sentence assessment with a clear verdict (Approve / Request Changes / Block)
- **Findings table** — severity-ranked list (Critical / High / Medium / Low) with file and line references
- **Detailed findings** — what the issue is, why it matters, and a suggested fix with code snippet
- **Positive observations** — good practices worth noting
- **Recommended next steps**

---

## Security & Privacy

- All reviews run locally under your own GitHub identity
- Raw secret values found in diffs are redacted as `[REDACTED]` in output
- Diff content is never written to disk
- `--dry-run` guarantees zero GitHub API mutations

---

## File Structure

```
pr-reviewer/
├── SKILL.md      # The skill definition (Claude Code + Copilot compatible)
├── install.sh    # Installer script
└── README.md     # This file
```
