# dot

My shell and agent setup for macOS. Most of the work happens in agent tools like Claude Code,
T3 Code and cmux, so this repo holds only what those tools sit on top of: a fast zsh, agent
instructions and skills, and a light Neovim for reading files.

## Setup

Follow [init.md](init.md). It lists the tools to install and the symlinks to create, and it's
written so an agent can run through it for you.

## What's here

| Path | Linked to | What it is |
|---|---|---|
| `.claude/CLAUDE.md` | `~/.claude` | Global instructions for Claude Code. |
| `.claude/skills/` | `~/.claude/skills` | Skills Claude Code loads. Most are links into `.agents/skills`; the rest are Claude-only (Cloudflare and similar). Sessions and settings in `~/.claude` stay untracked. |
| `.agents/skills/` | `~/.agents` | Shared skill library for every agent tool, including my own (`grill-me`, `orchestrate-work`). `.skill-lock.json` records where installed skills came from, so `npx skills` keeps managing them. |
| `.zshenv`, `.zshrc` | `~/` | Plain zsh tuned for startup: no framework, no subprocesses before the prompt, a small built-in prompt with async git status, completion and history loaded off the startup path, tools like SDKMAN loaded on first use. Reaches the prompt as fast as an empty config. |
| `functions` | `~/.functions` | Shell helpers (`secret`/`secret-set` for Keychain, git branch cleanup, `mkcd`, ...). |
| `scripts/` | `~/.scripts` (on `PATH`) | `audio` (video to MP3), `remove_pdf_page`, `create-symlink`. |
| `docs/` | — | Runbooks, such as production server hardening. |
| `nvim/` | `~/.config/nvim` | Neovim as a viewer: Tokyo Night, Treesitter, Telescope. No LSP or IDE features. |
| `tmux/` | `~/.config/tmux` | Lean tmux config with the Tokyo Night theme. No plugins. |
| `cmux/`, `ghostty/` | `~/.config/...` | cmux settings. cmux also reads the Ghostty config for font and theme. |
| `.ssh/config` | `~/.ssh/config` | Shared SSH defaults only. |

## Local, untracked files

This repo is public. Anything personal or machine-specific goes in files git ignores:

| File | For |
|---|---|
| `~/.zshenv.local` | Secrets and environment variables (template: `.zshenv.local.template`) |
| `~/.zshrc.local` | Machine-specific aliases and functions |
| `~/.ssh/config.local` | Personal SSH hosts (included by `.ssh/config`) |

Prefer the Keychain helpers in `functions` over plain-text secrets.

## Neovim keys

Leader is space. `<leader>ff` find files, `<leader>fg` grep, `<leader>fb` buffers,
`<leader>fr` recent files. Buffers reload automatically when an agent changes a file on disk.
