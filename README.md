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
| `.zshrc`, `.zshenv`, `.zprofile` | `~/` | Plain zsh, no framework: Powerlevel10k prompt, `z` via zoxide, cached completion. Starts in about 150 ms. |
| `functions` | `~/.functions` | Shell helpers (`secret`/`secret-set` for Keychain, git branch cleanup, `mkcd`, ...). |
| `scripts/` | `~/.scripts` (on `PATH`) | Small media and PDF utilities. |
| `nvim/` | `~/.config/nvim` | Neovim as a viewer: Tokyo Night, Treesitter, Telescope. No LSP or IDE features. |
| `tmux/` | `~/.config/tmux` | Lean tmux config, kept for when it is needed. |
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
