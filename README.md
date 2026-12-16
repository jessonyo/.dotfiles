# .dotfiles

My personal dotfiles for Neovim, Zsh, and Tmux.

## Installation

### Quick Setup

```bash
# Clone the repository
git clone https://github.com/jessonyo/.dotfiles.git ~/.dotfiles

# Create symlinks
ln -sf ~/.dotfiles/nvim ~/.config/nvim
ln -sf ~/.dotfiles/zsh/.zshrc ~/.zshrc
ln -sf ~/.dotfiles/tmux/.tmux.conf ~/.tmux.conf
ln -sf ~/.dotfiles/git/.gitconfig ~/.gitconfig

# Start Neovim (lazy.nvim will auto-install plugins)
nvim
```

### Requirements

- **Neovim** >= 0.11.0
- **Zsh** with Oh My Zsh
- **Tmux** with TPM
- **git-delta** (pager used by `git/.gitconfig`)

### Machine-specific config

These files are sourced/included if present and are not tracked:

- `~/.zshrc.local`: sourced at the end of `.zshrc`
- `~/.gitconfig.local`: included at the end of `.gitconfig` (put `user.email` here)
- `~/.local/share/nvim/rust-analyzer.local.lua` should return a function that
  customizes the client config after Neovim loads the workspace settings.
  Use `config.root_dir` to scope overrides to a particular workspace.

### Manual Setup (External Plugins)

These require separate installation:

| Plugin | URL |
|--------|-----|
| Powerlevel10k | https://github.com/romkatv/powerlevel10k |
| zsh-autosuggestions | https://github.com/zsh-users/zsh-autosuggestions |
| zsh-syntax-highlighting | https://github.com/zsh-users/zsh-syntax-highlighting |
| TPM (Tmux Plugin Manager) | https://github.com/tmux-plugins/tpm |

## Neovim Shortcuts

### Custom

| Shortcut | Action |
|----------|--------|
| `<leader>pv` | Netrw file explorer |
| `<leader>x` | Make file executable |
| `<leader>y` | Yank to system clipboard |
| `<leader>p` | Paste from black hole register |

### LSP

| Shortcut | Action |
|----------|--------|
| `K` | Hover |
| `<leader>ge` | Show diagnostic in float |
| `gd` | Go to definition |
| `gD` | Go to declaration |
| `gi` | Go to implementation |
| `go` | Go to type definition |
| `gr` | Go to references |
| `gs` | Signature help |
| `<F2>` | Rename |
| `<F3>` | Format |
| `<F4>` | Code action |

### Telescope

| Shortcut | Action |
|----------|--------|
| `<leader>pf` | Find files |
| `<leader>ps` | Grep string |
| `<C-p>` | Git files |

### Harpoon

| Shortcut | Action |
|----------|--------|
| `<leader>a` | Add file to harpoon |
| `<C-e>` | Toggle harpoon menu |
| `<C-h>` | Go to file 1 |
| `<C-t>` | Go to file 2 |
| `<C-n>` | Go to file 3 |
| `<C-s>` | Go to file 4 |

### Git (Fugitive)

| Shortcut | Action |
|----------|--------|
| `<leader>gs` | Git status (opens in new tab) |
| `gd` | Diff (opens in new tab) |

### Other

| Shortcut | Action |
|----------|--------|
| `<leader>u` | Toggle Undotree |
