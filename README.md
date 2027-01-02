# Dotfiles & System Setup

Cross-platform dotfiles and setup scripts for **Arch Linux** and **Windows**. The repository keeps application configuration in one place and uses symbolic links to install it, so edits to the repository are reflected in the installed config.

## Supported platforms

- Arch Linux
- Windows

## Quick start

Run the installer from the repository root. Review the scripts before running them: they install packages, alter configuration links, and enable services.

### Arch Linux

```bash
./scripts/arch/install.sh
```

By default, the installer updates the system with `pacman -Syu`. To skip that update:

```bash
./scripts/arch/install.sh --no-update
```

The installer uses `pacman` and `yay` to install packages, links the configured dotfiles into `~/.config`, links local utilities into `~/.local/bin`, and enables the configured system and user services. Existing non-symlink config paths are backed up before links are created. The managed config list and service lists are in [`scripts/arch/configurations.conf`](scripts/arch/configurations.conf); package groups are in [`scripts/arch/packages.conf`](scripts/arch/packages.conf).

If you want Fish as your login shell after installation, set it with:

```bash
chsh -s "$(command -v fish)"
```

The repository's Typst package and `xdg-terminals.list` are linked separately by the Arch installer.

### Windows

If PowerShell blocks the installer, open an elevated PowerShell and allow locally created scripts to run:

```powershell
Set-ExecutionPolicy -ExecutionPolicy RemoteSigned
```

Then, from the repository root, run:

```powershell
.\scripts\windows\install.ps1
```

The installer uses Scoop to install packages, then links the shared Neovim configuration to `$env:LOCALAPPDATA\nvim` and the repository PowerShell profile to `$PROFILE`. Linking may use `gsudo` to create symbolic links.

## What's included

- **Editor:** shared Neovim configuration, managed with `lazy.nvim` and pinned in `nvim/lazy-lock.json`.
- **Desktop and input:** Hyprland, UWSM, Wayle, Fcitx5, Rofi, and desktop wallpapers.
- **Shell and terminal:** Fish and Kitty.
- **File management:** Yazi.
- **Application integrations:** OpenCode, MCPHub, and Vesktop.
- **Developer and document tools:** Rust formatting settings and a local Typst package.
- **Utilities:** scripts in `bin/` for desktop actions and development workflows.

## Repository layout

| Path | Purpose |
| --- | --- |
| `scripts/arch/` | Arch Linux installer, package groups, config/service lists, and shared helpers. |
| `scripts/windows/` | Windows installer, Scoop package definitions, and PowerShell helpers. |
| `nvim/` | Cross-platform Neovim configuration, plugins, and editor references. |
| `powershell/` | PowerShell profile linked by the Windows installer. |
| `fcitx5/`, `fish/`, `hypr/`, `kitty/` | Input method, shell, compositor, and terminal configuration. |
| `rofi/`, `uwsm/`, `wayle/`, `yazi/` | Launcher, Wayland session, desktop shell, and file-manager configuration. |
| `mcphub/`, `opencode/`, `vesktop/` | MCP, AI-agent, and Discord-client configuration. |
| `bin/`, `wallpapers/` | Local utility scripts and desktop image assets. |
| `rustfmt/`, `typst/` | Rust formatting configuration and a reusable local Typst package. |

## Neovim

- The leader key is `<Space>`.
- Add a `desc` to key mappings so their purpose is discoverable.
- Plugin versions are pinned in [`nvim/lazy-lock.json`](nvim/lazy-lock.json).
- See the [shortcut reference](nvim/shortcuts.md) and [requirements](nvim/requirements.md).

## Configuration conventions

- Keep managed configurations symlinked rather than copied.
- On Arch, `DOT_CONFIGS` in [`scripts/arch/configurations.conf`](scripts/arch/configurations.conf) defines which directories are linked into `~/.config`.
- The Windows installer currently links Neovim and the PowerShell profile; it does not install every Linux desktop configuration.
- Keep the Catppuccin Mocha palette consistent across applications that use it.
- Prefer XDG and environment-variable-based paths over machine-specific paths.
- Keep real credentials out of committed configuration files.

## Security

The Windows installer downloads and executes the Chris Titus WinUtil script through `gsudo` with elevated privileges. Review that behavior and the remote source before running the installer. Both platform installers make system-level changes, so inspect package, service, and linking changes before use.

## Validation

There is no dedicated automated test suite. For configuration changes, validate the affected application or script. Running an installer is a system-changing operation; use it only on a machine where those changes are intended.
