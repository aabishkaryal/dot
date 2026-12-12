# Working in this repo

These are personal dotfiles for macOS, symlinked into `$HOME` as described in `init.md`. Editing a
file here changes the live config immediately. When you add or remove a linked file or a required
tool, update `init.md` too.

- **This repo is public.** Never commit secrets, IP addresses, hostnames of personal or work
  machines, or client-specific tooling. Those belong in the untracked `~/.zshenv.local`,
  `~/.zshrc.local` and `~/.ssh/config.local` (see README).
- **Keep it lean.** Only add config for tools that are installed and used. Remove config when a
  tool goes away.
- **Verify before committing:**
  - zsh: `zsh -i -c exit` must print nothing. Startup must stay free of subprocesses
    (`$(...)`, `eval "$(tool init)"`, `$commands[...]`, `zstyle`): load slow things on first use.
  - Neovim: `nvim --headless +qa` must print nothing.
  - SSH: compare `ssh -G <host>` before and after.
- Small, focused commits. Never mention AI tools in commits, comments or docs.
