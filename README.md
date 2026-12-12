# dot

My shell and agent setup for macOS (and the occasional Linux box). Most of the work happens in
agent tools like Claude Code, T3 Code and cmux, so this repo holds only what those tools sit on
top of: a fast zsh, the global agent instructions, and a light Neovim for reading files.

## Setup

```sh
git clone git@github.com:aabishkaryal/dot.git ~/repos/dot
~/repos/dot/init.sh
```

`init.sh` is safe to re-run. It sets up git, installs a few base tools, oh-my-zsh and
Powerlevel10k, then symlinks the config below into place. Existing files are moved to
`<name>.backup` rather than overwritten. Install Node afterwards with `fnm install --lts`.

## What's here

| Path | Linked to | What it is |
|---|---|---|
| `.claude/CLAUDE.md` | `~/.claude` | Global instructions for Claude Code. |
| `.claude/skills/` | `~/.claude/skills` | Skills Claude Code loads. Most are links into `.agents/skills`; the rest are Claude-only (Cloudflare and similar). Sessions and settings in `~/.claude` stay untracked. |
| `.agents/skills/` | `~/.agents` | Shared skill library for every agent tool, including my own (`grill-me`, `orchestrate-work`). `.skill-lock.json` records where installed skills came from, so `npx skills` keeps managing them. |
| `.zshrc`, `.zshenv`, `.zprofile`, `*.mac`, `*.linux` | `~/` | zsh with oh-my-zsh and Powerlevel10k, split by platform. |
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
