# Dotfiles

Personal dotfiles for macOS (Apple Silicon).

## Quick Start

```bash
git clone https://github.com/J00MZ/dotfiles.git ~/Document/repos/dotfiles
cd ~/Document/repos/dotfiles
./install.sh
```

## What's Included

### Shell Configuration
- **zshrc** - Main shell config with pyenv, asdf, nvm, starship, atuin, fzf
- **aliases** - Git, Terraform, Docker, Kubernetes shortcuts
- **functions** - Docker cleanup, git helpers, AWS SSO, Tailscale routing

### Tool Configs
- **starship.toml** - Prompt customization
- **atuin/config.toml** - Shell history with fuzzy search
- **gh/config.yml** - GitHub CLI configuration

## Installation Options

```bash
./install.sh all    # Full installation (default)
./install.sh brew   # Install Homebrew packages only
./install.sh link   # Link dotfiles only
./install.sh aliases # Link aliases and functions only, keep your .zshrc
```

## Managing Dotfiles

After installation, use these aliases:

```bash
dotfiles           # cd to dotfiles directory
dotsync            # Commit and push all changes
dotpull            # Pull latest changes
dotedit            # Open dotfiles in VS Code
```

## Tools

| Tool | Purpose |
|------|---------|
| [asdf](https://asdf-vm.com/) | Version manager for multiple runtimes |
| [atuin](https://atuin.sh/) | Shell history with sync and search |
| [fzf](https://github.com/junegunn/fzf) | Fuzzy finder |
| [starship](https://starship.rs/) | Cross-shell prompt |
| [pyenv](https://github.com/pyenv/pyenv) | Python version management |
| [nvm](https://github.com/nvm-sh/nvm) | Node.js version management |
| [uv](https://github.com/astral-sh/uv) | Fast Python package manager |

## Backup Location

Original dotfiles are backed up to `~/.dotfiles_backup/<timestamp>/` before being replaced.

## License

MIT

