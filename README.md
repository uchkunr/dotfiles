# dotfiles

Shell, terminal and editor config for Windows, macOS and Linux.

```
dotfiles/
├── install.sh                 # macOS / Linux
├── install.ps1                # Windows
├── shell/
│   ├── profile.ps1            # PowerShell 7
│   ├── bashrc                 # bash (also Git Bash)
│   └── zshrc                  # zsh
└── config/
    ├── starship.toml          # one prompt style for all three shells
    ├── alacritty/             # alacritty.toml + macos.toml / windows.toml
    ├── nvim/                  # LazyVim
    └── ccstatusline/          # Claude Code status line
```

## Install

The installers symlink everything into place. Files already there are kept as
`<name>.bak-<timestamp>`.

**Windows** (PowerShell 7, with Developer Mode on or as admin):

```powershell
git clone https://github.com/uchkunr/dotfiles.git $HOME\dotfiles
& $HOME\dotfiles\install.ps1
```

**macOS / Linux:**

```bash
git clone https://github.com/uchkunr/dotfiles.git ~/dotfiles
~/dotfiles/install.sh
```

| Config | Windows | macOS / Linux |
|---|---|---|
| `shell/profile.ps1` | `$PROFILE` | – |
| `shell/bashrc` | `~/.bashrc` | `~/.bashrc` |
| `shell/zshrc` | – | `~/.zshrc` |
| `config/starship.toml` | `~/.config/starship.toml` | `~/.config/starship.toml` |
| `config/alacritty` | `%APPDATA%\alacritty` | `~/.config/alacritty` |
| `config/nvim` | `%LOCALAPPDATA%\nvim` | `~/.config/nvim` |
| `config/ccstatusline` | `~/.config/ccstatusline` | `~/.config/ccstatusline` |

## Tools

The shells work without any of these and turn each one on when it is installed:
[starship](https://starship.rs), [eza](https://eza.rocks), [bat](https://github.com/sharkdp/bat),
[zoxide](https://github.com/ajeetdsouza/zoxide), [fzf](https://github.com/junegunn/fzf),
PSFzf (PowerShell), zsh-autosuggestions and zsh-syntax-highlighting (zsh).
Alacritty and eza icons expect **CodeNewRoman Nerd Font**.

## Local settings

Settings for one machine only go in an untracked file, loaded last:
`~/.profile.local.ps1`, `~/.bashrc.local`, `~/.zshrc.local`. Secrets go in `~/.secrets` (bash and zsh).

## Claude Code status line

`config/ccstatusline/pretty.js` needs [Bun](https://bun.sh). In `~/.claude/settings.json`:

```json
"statusLine": {
  "type": "command",
  "command": "bun ~/.config/ccstatusline/pretty.js",
  "padding": 0,
  "refreshInterval": 10
}
```
