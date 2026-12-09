# dotfiles

My terminal setup for Windows, macOS and Linux: one look across PowerShell, bash
and zsh, plus Alacritty, Neovim and the Claude Code status line.

```
dotfiles git:master !? took 3s
❯
```

Everything is plain grey text: no icons in the prompt and no colour noise. The
same prompt, aliases and tools load in every shell.

## What's inside

| Path | What it is |
|---|---|
| `shell/profile.ps1` | PowerShell 7 profile (Windows) |
| `shell/bashrc` | bash: Linux, macOS and Git Bash on Windows |
| `shell/zshrc` | zsh: macOS and Linux |
| `config/starship.toml` | the shared prompt |
| `config/alacritty/` | `alacritty.toml` for every OS, plus `macos.toml` and `windows.toml` |
| `config/nvim/` | Neovim, built on LazyVim |
| `config/ccstatusline/` | Claude Code status line (model, context, limits, git, time, lunch countdown) |
| `install.ps1` / `install.sh` | link it all into place |

## Install

The installers only create symlinks, so a `git pull` updates every machine.
Anything already at a target is moved aside as `<name>.bak-<timestamp>`.
Running an installer again is safe.

### Windows

PowerShell 7 with Developer Mode on (Settings → System → For developers), or an
elevated shell:

```powershell
git clone https://github.com/uchkunr/dotfiles.git $HOME\dotfiles
& $HOME\dotfiles\install.ps1
```

### macOS and Linux

```bash
git clone https://github.com/uchkunr/dotfiles.git ~/dotfiles
~/dotfiles/install.sh
```

### Where things go

| From | Windows | macOS / Linux |
|---|---|---|
| `shell/profile.ps1` | `$PROFILE` | – |
| `shell/bashrc` | `~/.bashrc` | `~/.bashrc` |
| `shell/zshrc` | – | `~/.zshrc` |
| `config/starship.toml` | `~/.config/starship.toml` | `~/.config/starship.toml` |
| `config/alacritty` | `%APPDATA%\alacritty` | `~/.config/alacritty` |
| `config/nvim` | `%LOCALAPPDATA%\nvim` | `~/.config/nvim` |
| `config/ccstatusline` | `~/.config/ccstatusline` | `~/.config/ccstatusline` |

## Tools

None of these is required. Each shell checks for a tool and only sets it up when
it is installed.

| Tool | Used for |
|---|---|
| [starship](https://starship.rs) | the prompt |
| [eza](https://eza.rocks) | `ls`, `ll`, `la` |
| [bat](https://github.com/sharkdp/bat) | `cat` |
| [zoxide](https://github.com/ajeetdsouza/zoxide) | `z` to jump between directories |
| [fzf](https://github.com/junegunn/fzf) | fuzzy history and file search |
| [Neovim](https://neovim.io) | `vim`, `$EDITOR` |
| PSFzf | fzf in PowerShell: `Ctrl+T`, `Ctrl+R`, Tab |
| zsh-autosuggestions, zsh-syntax-highlighting | zsh only |
| CodeNewRoman Nerd Font | Alacritty font and eza icons |

**Windows** ([Scoop](https://scoop.sh)):

```powershell
scoop bucket add extras; scoop bucket add nerd-fonts
scoop install starship eza bat zoxide fzf neovim extras/alacritty nerd-fonts/CodeNewRoman-NF
Install-Module PSFzf -Scope CurrentUser
```

**macOS** ([Homebrew](https://brew.sh)):

```bash
brew install starship eza bat zoxide fzf neovim zsh-autosuggestions zsh-syntax-highlighting
brew install --cask alacritty font-code-new-roman-nerd-font
```

**Linux:** use your package manager. On Debian and Ubuntu, `bat` installs as
`batcat`: link it as `~/.local/bin/bat` to get the `cat` alias.

## Aliases

Every shell has the same aliases:

| Alias | Runs |
|---|---|
| `ls`, `ll`, `la` | `eza`, long, long with hidden files (with git status) |
| `cat` | `bat --paging=never` |
| `vim` | `nvim` |
| `g`, `gs`, `gaa`, `gc`, `gp`, `gl`, `gd`, `gco`, `gb` | `git`, status, add all, commit, push, pull, diff, checkout, branch |
| `claude` | `claude --dangerously-skip-permissions` |
| `codex` | `codex --dangerously-bypass-approvals-and-sandbox` |

In PowerShell these replace the built-in `ls`, `cat`, `gc`, `gp` and `gl` aliases.

## Per-machine settings

Settings for one machine only go in an untracked file that loads last:

| Shell | File |
|---|---|
| PowerShell | `~/.profile.local.ps1` |
| bash | `~/.bashrc.local` |
| zsh | `~/.zshrc.local` |

bash and zsh also load secrets from `~/.secrets`. Keep it out of git.

## Alacritty per OS

`alacritty.toml` holds the colours, font, cursor and window settings for every
OS. It imports `platform.toml`, which the installer links to the right file:

- **`macos.toml`:** 16 pt font, borderless window with blur, Option+key sends Alt.
- **`windows.toml`:** 12 pt font, starts `pwsh`.
- **Linux:** no platform file, the defaults apply.

`platform.toml` is in `.gitignore`.

## Claude Code status line

`config/ccstatusline/pretty.js` needs [Bun](https://bun.sh). Point Claude Code at
it in `~/.claude/settings.json`:

```json
"statusLine": {
  "type": "command",
  "command": "bun ~/.config/ccstatusline/pretty.js",
  "padding": 0,
  "refreshInterval": 10
}
```

It shows the model and effort, context use, the 5-hour and weekly limits, the
git branch (only inside a repo) and the time (Tashkent), then a countdown:

- **Before lunch:** time until lunch starts.
- **During lunch:** time until lunch ends.
- **After lunch:** time until 18:00.
- **After 18:00:** no countdown.

Lunch is 13:00–14:00, and 12:00–15:00 on Fridays.

## Uninstall

Delete the symlinks listed in [Where things go](#where-things-go). Then rename
any `<name>.bak-<timestamp>` back to `<name>` to restore what was there before.

## License

[MIT](LICENSE)
