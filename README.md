# Dotfiles

English · [Русский](README.ru.md)

## Overview

Personal workstation configuration managed by Chezmoi. The canonical checkout is `~/myGit-repositories/dotfiles`. Edit the source, not the deployed files; `private_dot_config/` maps to `~/.config/`.

## Managed configurations

The 52 managed files cover:

- Umbriel: `umbriel/config.toml` and relative modules for session startup and environment, input, displays, layout, appearance, animations, window rules, and keybindings. `xdg-desktop-portal/umbriel-portals.conf` selects Umbriel and GTK by default, GNOME Keyring for Secret, and Luciole with GTK fallback for FileChooser.
- Desktop themes: `noctalia/config.toml`, GTK 3/4 and Qt 6 consumer settings, and `environment.d/90-qt.conf` selecting `qt6ct`.
- Applications: `luciole/settings.toml`, `yazi/yazi.toml`, `zellij/config.kdl`, `btop/btop.conf`, `htop/htoprc`, and `fastfetch/config.jsonc`.
- Terminal and shells: `kitty/kitty.conf`, `glow/glow.yml`, `fish/config.fish`, `fish/conf.d/{abbreviations,fzf,zoxide}.fish`, `fish/functions/{abbrs,cat,ls}.fish`, `~/.bash_profile`, `~/.bashrc`, and `~/.local/bin/fzf-preview`.
- Editors and Git: `zed/settings.json`, `Code/User/settings.json`, `nano/nanorc` and `nano/syntax/*.nanorc`, `git/config` (delta pager, navigation, and line numbers), and `git/ignore` (excludes `**/.claude/settings.local.json`).

Paths above are under `~/.config/` unless shown with `~/`.

## Requirements

- **Base and desktop:** Git, Chezmoi, and Bash; Umbriel 1.0.0 with its session launcher; Noctalia 5.7.0; the Umbriel and GTK portal backends, GNOME Keyring, Luciole, and `qt6ct`. The appearance uses Papirus icons and Inter and Liberation Sans fonts. Umbriel bindings use Kitty, Firefox, Qalculate GTK, btop, `wpctl`, `playerctl`, `pavucontrol`, and `brightnessctl`.
- **Terminal and CLI:** Kitty with `kitten` and Noto Sans Mono, Fish, fzf, zoxide, `bat`, and `lsd`. The preview helper uses `/bin/sh`, `file`, `awk`, `rsvg-convert`, `bsdtar`, and FFmpeg with PNG support; graphics use Kitty's `icat`. Shell integrations use mise and `gpg-connect-agent` when available. Some abbreviations assume Gentoo/Portage tools with `doas`, systemd, or `delta`. Install Yazi, Zellij, btop, htop, and Fastfetch as needed; Fastfetch's optional Bluetooth module uses BlueZ (`bluetoothctl`). Git's pager requires `delta`.
- **Editors:** GNU nano 9.3 for the managed `nanorc`. Zed and VS Code use JetBrains Mono Nerd Font, Maple Mono as fallback, and their respective Material Icon Theme extensions. VS Code uses `redhat.vscode-yaml`, `anthropic.claude-code`, the Kubernetes extension with Helm and kubectl, and `noctalia.noctaliatheme` **0.0.5** for the configured theme integration.

## Installation and deployment

On a fresh machine, clone the source without deploying it. Skip this step if the checkout already exists.

```bash
mkdir -p "$HOME/myGit-repositories"
git clone https://github.com/vovanbl411/dotfiles.git "$HOME/myGit-repositories/dotfiles"
```

In the local Chezmoi configuration (`~/.config/chezmoi/chezmoi.toml` by default), set the top-level `sourceDir` to the absolute checkout path, preserving other settings:

```toml
sourceDir = "/home/YOUR_USER/myGit-repositories/dotfiles"
```

Before deploying on another machine, review `umbriel/outputs.toml` and `umbriel/window-rules.toml` for display modes and assignments, and Noctalia's output names, lockscreen widget positions, and pinned desktop IDs. Wallpapers and mpvpaper videos are local assets. The ASUS NumberPad user service and `user-status-led` binding are hardware-specific and require separate installation if used. Review the absolute palette path in `qt6ct/qt6ct.conf` and the editor paths below.

Check the native source, validate Umbriel, and preview the changes (examples use Bash):

```bash
chezmoi source-path
umbriel config validate --json -c "$(chezmoi source-path)/private_dot_config/umbriel/config.toml"
chezmoi diff
```

Umbriel should report `"valid": true` with no diagnostics. Confirm the Fastfetch template is disabled as described below. Deploy only the changes you reviewed; for a selective update, pass the same target paths to `diff` and `apply`. Skip deployment if the diff is empty. After deployment, verify the files and validate Umbriel again:

```bash
chezmoi apply --interactive
chezmoi verify
umbriel config validate --json -c ~/.config/umbriel/config.toml
```

## Configuration ownership

- **Noctalia:** Umbriel starts Noctalia. Chezmoi owns the baseline; GUI overrides in Noctalia's state-directory `settings.toml` take precedence. Noctalia owns generated themes, palettes, catalogs and plugin resources, and its runtime data. Keep the built-in Kitty, btop, GTK, Qt, and Umbriel templates enabled. Preserve Kitty's single `include themes/noctalia.conf`, btop's `color_theme = "noctalia"`, the GTK `noctalia.css` imports, the Qt palette path, and Umbriel's optional `noctalia.toml` include. Umbriel works without the generated palette; its optional local `acous_audio` and `acous_audio_16` effects are also unmanaged.
- **bat, lsd, and Glow:** Keep the `bat`, `lsd`, and `glow` community templates enabled; all three are in the Noctalia baseline. Noctalia writes `bat/themes/noctalia.tmTheme` and `lsd/colors.yaml`; its hooks own the selectors in `bat/config` and `lsd/config.yaml` and rebuild the Bat cache. Leave those files and `~/.cache/bat/` unmanaged by Chezmoi. Chezmoi owns `glow/glow.yml`; Noctalia owns the required `glow/noctalia.json`. Noctalia must generate that file before Glow can use the configured style. Its absolute path is workstation-specific: adjust it for a different home or config directory.
- **Other themes:** Noctalia owns Luciole's `colors.toml`, Yazi's `theme.toml` integration and `flavors/noctalia.yazi/` output, Zellij's `themes/noctalia.kdl`, and `fzf/themes/noctalia.{fish,sh}` (not sourced automatically). Fastfetch instead uses a managed static configuration: **keep the Noctalia Fastfetch community template disabled**, including in GUI overrides, so its hook cannot overwrite `fastfetch/config.jsonc`.
- **Zed:** Chezmoi owns model preferences, the registry `codex-acp` declaration, and `codebase-memory-mcp` connection settings. Accounts, the MCP installation and its index are local. The configured MCP executable is `/home/vladimir/.local/bin/codebase-memory-mcp`. Zed selects system-mode Ayu, not the separate Noctalia-generated theme.
- **VS Code:** Workspace Trust is enabled: untrusted workspaces can open in Restricted Mode, the startup prompt is shown once, and untrusted files open in a new window. VS Code selects `NoctaliaTheme`; Noctalia writes the theme asset inside the specified extension version. The Kubernetes extension uses explicit workstation paths under `/home/vladimir/.local/state/vs-kubernetes/tools/`. Review the executable paths used by both editor integrations on another machine; do not assume desktop-launched processes resolve them by name.
- **Git and local state:** Git reads `~/.config/git/config` before `~/.gitconfig`, which can override it. Keep identity, signing (including `commit.gpgsign`), and credential-helper settings in the owner-managed `~/.gitconfig`; no include is needed. Credentials, editor extensions, caches, histories, and runtime or workspace data are unmanaged. MIME associations (`~/.config/mimeapps.list`) and global mise settings (`~/.config/mise/config.toml`, including the local `opentofu` selection) are deliberately unmanaged; project tool settings belong to each project.
- **Separate projects:** `codex-config`, `freehand-config`, `tool-updater`, and `asus-user-status-led` remain independent. System configuration, packaging, overlays, and infrastructure are outside this repository.

### GNU nano

Nano reads the system `nanorc` first. For user settings, `~/.nanorc` or another config at `$XDG_CONFIG_HOME/nano/nanorc` can take precedence over `~/.config/nano/nanorc`. The managed file leaves `/etc/nanorc` and its syntax includes intact, uses terminal palette colors from Kitty/Noctalia, and leaves keybindings unchanged. Cursor positions and lock files are generated by nano and are not managed by Chezmoi.

The local include supplements the installed Gentoo definitions with TOML (`.toml`), Fish (`.fish` and Fish shebangs), HCL/Terraform/OpenTofu (`.hcl`, `.tf`, `.tfvars`, `.tofu`, `.tofuvars`), INI (including `.ini`, `.cfg`, `.desktop`), systemd units and their `.conf` drop-ins, Dockerfiles/Containerfiles, Git configuration (such as `.gitconfig`, `.gitmodules`, `.git/config`, and `~/.config/git/config`), and KDL (`.kdl`). Terraform JSON variants retain system JSON highlighting. On another machine, check which syntaxes its system configuration already loads before adding the same ones locally.

TOML, Fish, HCL, INI, Dockerfile, and Git configuration are adapted from [scopatz/nanorc at `1aa64a8`](https://github.com/scopatz/nanorc/tree/1aa64a86cf4c750e4d4788ef1a19d7a71ab641dd). The TOML file retains its MIT notice; the other five are GPL-3.0-or-later (see [GPL text](LICENSES/GPL-3.0.txt)). The systemd and KDL rules were written for this repository. These definitions are for highlighting, not format validation.

`chezmoi diff --recursive ~/.config/nano` previews just nano’s managed targets without deploying them. After deployment, `nano --listsyntaxes` should show the supplemental syntaxes alongside the system ones, including Gentoo’s `ebuild` and `/etc/portage` on this workstation.

## Maintenance

In Umbriel, Alt+Space opens the Noctalia launcher and Super+Space switches the keyboard layout.

Kitty launches Fish directly; remote control is disabled and no socket is configured. Restart Kitty for startup-only settings to take effect. Bash remains the account login shell and hands off to Fish only on an interactive login with a TTY, including SSH with a PTY, when Fish is available and is not the parent process. Non-login Bash, Bash commands run with `-c`, and noninteractive sessions do not switch. Fish sets up the user tool paths independently, activates mise when present, and sets up GnuPG only for an interactive terminal. In Fish, fzf's file picker uses the preview helper; its directory picker uses an `lsd` tree.

For intentional application-side preference changes in Luciole, btop, or htop, inspect the target diff and re-add only that file if the changes belong in the baseline. For example:

```bash
chezmoi diff ~/.config/luciole/settings.toml
chezmoi re-add ~/.config/luciole/settings.toml
git -C "$(chezmoi source-path)" diff -- private_dot_config/luciole/private_settings.toml
```

Review the resulting source diff. Before changing theme integrations, check whether enabled Noctalia hooks write to managed files; preserve the includes and selectors they expect.
