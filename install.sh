#!/usr/bin/env bash
set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"

# ── helpers ────────────────────────────────────────────────────────────────────
print_banner() {
  echo ""
  echo "  PR Reviewer – Skill Installer"
  echo "  ─────────────────────────────"
  echo ""
}

ask_choice() {
  echo "  Where would you like to install?"
  echo ""
  echo "    1) Claude Code   (~/.claude/skills/pr-reviewer/)"
  echo "    2) GitHub Copilot  (~/.vscode/prompts/)"
  echo "    3) Both"
  echo ""
  printf "  Enter choice [1/2/3]: "
  read -r choice
  echo ""
}

# ── installers ─────────────────────────────────────────────────────────────────
install_claude() {
  local dest="${HOME}/.claude/skills/pr-reviewer"
  echo "  → Installing for Claude Code..."
  mkdir -p "$dest"
  cp "${SCRIPT_DIR}/SKILL.md" "$dest/SKILL.md"
  echo "    Installed to: $dest/SKILL.md"
  echo "    Usage in Claude Code: /pr-reviewer <PR_NUMBER>"
}

install_copilot() {
  local dest="${HOME}/.vscode/prompts"
  local target="${dest}/pr-reviewer.prompt.md"
  echo "  → Installing for GitHub Copilot..."
  mkdir -p "$dest"

  # Copilot prompt files use a different frontmatter format.
  # We rewrite the header block; the body instructions are identical.
  cat > "$target" << 'PROMPT'
---
mode: agent
description: >
  AI-assisted PR review. Fetches a GitHub PR diff and performs structured
  code review covering bugs, security, performance, DevOps (Terraform,
  Jenkins, GitHub Actions, Kubernetes, Docker, YAML, Ansible), and compliance.
  Usage: @pr-reviewer <PR_NUMBER_OR_URL> [--mode=general|security|performance|compliance|devops] [--inline-comments] [--dry-run]
---
PROMPT

  # Append everything from SKILL.md after the frontmatter block
  awk '/^---$/{found++; if(found==2){p=1; next}} p' "${SCRIPT_DIR}/SKILL.md" >> "$target"

  echo "    Installed to: $target"
  echo "    Usage in Copilot Chat: @pr-reviewer <PR_NUMBER>"
  echo ""
  echo "    Note: VS Code loads prompt files from ~/.vscode/prompts/ automatically."
  echo "    Restart VS Code if the prompt does not appear immediately."
}

# ── main ───────────────────────────────────────────────────────────────────────
print_banner

# Allow non-interactive install via flag: ./install.sh --claude | --copilot | --both
if [[ "${1:-}" == "--claude" ]]; then
  install_claude
elif [[ "${1:-}" == "--copilot" ]]; then
  install_copilot
elif [[ "${1:-}" == "--both" ]]; then
  install_claude
  install_copilot
else
  ask_choice
  case "$choice" in
    1) install_claude ;;
    2) install_copilot ;;
    3) install_claude && install_copilot ;;
    *) echo "  Invalid choice. Run ./install.sh again." && exit 1 ;;
  esac
fi

echo ""
echo "  Done."
