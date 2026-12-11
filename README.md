# Dotfiles

English · [Русский](README.ru.md)

Personal workstation configuration managed with Chezmoi. Edit the source tree, not the deployed files. The canonical checkout is `~/myGit-repositories/dotfiles`; `private_dot_config/` maps to `~/.config/`.

## Managed configuration

- Umbriel 1.0.0: entry point and modules for session startup, input, displays, layout, appearance, animations, window rules, and keybindings.
- The Umbriel session's `xdg-desktop-portal/umbriel-portals.conf`: Umbriel and GTK backends, GNOME Keyring for Secret, and Luciole with GTK fallback for FileChooser.
- Noctalia's declarative `config.toml`, GTK 3/4 and Qt 6 theme consumers, and `environment.d/90-qt.conf` selecting `qt6ct`.
- `luciole/settings.toml`: browser and file chooser preferences.
- `yazi/yazi.toml`: file manager and preview preferences.
- `zellij/config.kdl`: keybinding preset, theme selection, and startup behavior.
- `btop/btop.conf`, `htop/htoprc`, and `fastfetch/config.jsonc`: CLI monitoring and system information preferences.
- `zed/settings.json` and `Code/User/settings.json`: editor preferences and selected integrations.
- `git/config`: portable Git preferences for delta.
- Kitty: `kitty/kitty.conf`.
- Fish: `fish/config.fish`, `fish/conf.d/{abbreviations,fzf,zoxide}.fish`, and `fish/functions/{abbrs,cat,ls}.fish`.
- Bash: `~/.bash_profile` and `~/.bashrc`.
- fzf: executable preview helper `~/.local/bin/fzf-preview`.
- `git/ignore`: global exclusion for Claude Code’s personal project overrides (`**/.claude/settings.local.json`).

Umbriel and its portal profile have moved from `umbriel-config` into this repository. Do not deploy those paths from the old repository again. Noctalia GUI overrides remain app-managed. Unlisted application settings are not managed here. `codex-config`, `freehand-config`, `tool-updater`, and `asus-user-status-led` remain separate projects.

## Validate and deploy

On a fresh machine install Git, Chezmoi, and Umbriel 1.0.0 with its session launcher. Install Noctalia, the Umbriel and GTK portal backends, GNOME Keyring, Luciole, and `qt6ct` for the configured desktop. Install Yazi and Zellij if you use their configurations. Install btop, htop, and Fastfetch if you use their configurations. The optional Fastfetch Bluetooth status uses BlueZ (`bluetoothctl`). The configured appearance also uses Papirus icons and Inter and Liberation Sans fonts. Full keybinding functionality requires the apps and utilities named in the modules, including Kitty, Firefox, Qalculate GTK, btop, `wpctl`, `playerctl`, `pavucontrol`, and `brightnessctl`.

These examples use Bash. On a fresh machine, clone the source without deploying anything. Skip the clone if the canonical checkout already exists.

```bash
mkdir -p "$HOME/myGit-repositories"
git clone https://github.com/vovanbl411/dotfiles.git "$HOME/myGit-repositories/dotfiles"
```

In the local Chezmoi configuration (`~/.config/chezmoi/chezmoi.toml` by default), set the top-level `sourceDir` to the absolute checkout path for your user, preserving any other settings:

```toml
sourceDir = "/home/YOUR_USER/myGit-repositories/dotfiles"
```

Verify the source and open it with native Chezmoi commands; no source argument is needed. Use `exit` to leave the shell started by `chezmoi cd`.

```bash
chezmoi source-path
chezmoi cd
```

Validate Umbriel and preview the intended targets before deployment:

```bash
umbriel config validate --json -c "$(chezmoi source-path)/private_dot_config/umbriel/config.toml"
targets=(~/.config/{umbriel,xdg-desktop-portal/umbriel-portals.conf,noctalia/config.toml,gtk-3.0,gtk-4.0,qt6ct,environment.d/90-qt.conf,luciole/settings.toml,yazi/yazi.toml,zellij/config.kdl,git/ignore}
         ~/.config/{btop/btop.conf,htop/htoprc,fastfetch/config.jsonc}
         ~/.config/{zed/settings.json,Code/User/settings.json,git/config}
         ~/.config/kitty/kitty.conf ~/.config/fish/config.fish
         ~/.config/fish/conf.d/{abbreviations,fzf,zoxide}.fish
         ~/.config/fish/functions/{abbrs,cat,ls}.fish
         ~/.bash_profile ~/.bashrc ~/.local/bin/fzf-preview)
chezmoi diff "${targets[@]}"
```

Umbriel validation should report `"valid": true` with no diagnostics. On a fresh machine, review `outputs.toml` and `window-rules.toml` for hardware-specific modes and monitor assignments. Review the absolute palette path in `qt6ct/qt6ct.conf` if the home path differs. The ASUS NumberPad service and `user-status-led` binding are hardware-specific and require external installation if used.

Before deploying Fastfetch, make sure its Noctalia community template is disabled (see below). After reviewing the diff, the owner can deploy those targets with `chezmoi apply --interactive "${targets[@]}"`. This writes the selected files to your home directory; skip it when the diff is empty. Validate the deployed Umbriel configuration with `umbriel config validate --json -c ~/.config/umbriel/config.toml`.

## Kitty, shells, and fzf

Kitty launches Fish directly. Bash remains the account login shell and hands off to Fish only on interactive logins with a TTY (including SSH with a PTY), provided Fish is available and is not the parent process. Non-login Bash, Bash commands run with `-c`, and noninteractive sessions do not switch. Fish sets up the user tool directories in `PATH` independently, activates mise when available, and configures GnuPG only for an interactive terminal.

This setup uses Kitty with `kitten` and the Noto Sans Mono font, Fish, Bash, fzf, zoxide, `bat`, and `lsd`. The preview helper uses `/bin/sh`, `file`, `awk`, `rsvg-convert`, `bsdtar`, and FFmpeg with PNG support. The corresponding integrations use `gpg-connect-agent` and mise; abbreviations use Git (and `delta` for `gshs`), Gentoo/Portage tools with `doas`, and systemd tools.

Kitty remote control is intentionally disabled and no socket is configured. Source changes have no effect on running instances. Activate the new configuration after deployment; close and reopen existing Kitty instances to remove their old listening sockets, since a config reload does not close them.

Noctalia generates `kitty/themes/noctalia.conf` and `fzf/themes/noctalia.{fish,sh}`. Do not add them to Chezmoi. `kitty.conf` retains the single `include themes/noctalia.conf` line expected by the Noctalia hook. The fzf theme scripts are not sourced automatically.

## Luciole, Yazi, and Zellij ownership

Chezmoi owns the reviewed Luciole preference baseline. After intentional GUI changes, review `chezmoi diff ~/.config/luciole/settings.toml`, then promote the changes with `chezmoi re-add ~/.config/luciole/settings.toml` and review the source diff. Do not add Luciole’s `colors.toml`, locks, or runtime data; Noctalia owns the palette.

Chezmoi manages only `yazi/yazi.toml`. Noctalia owns the existing `yazi/theme.toml` integration and `yazi/flavors/noctalia.yazi/` output.

Chezmoi manages only `zellij/config.kdl`. Noctalia generates `zellij/themes/noctalia.kdl`; local keymap exports, layouts, downloaded plugins, and session state stay outside Chezmoi.

## btop, htop, and Fastfetch ownership

Chezmoi manages the reviewed btop and htop preference baselines. After intentional interactive changes, review `chezmoi diff <target>`, then promote the changes with `chezmoi re-add <target>` and review the source diff. Use `~/.config/btop/btop.conf` or `~/.config/htop/htoprc` as the target.

Keep Noctalia's built-in btop template enabled: it generates `btop/themes/noctalia.theme` and leaves the existing `color_theme = "noctalia"` selector alone. If you change or disable that template, reconsider the managed selector. Do not import generated themes or runtime files.

Chezmoi manages Fastfetch's primary config independently, with static colors that do not follow Noctalia. Keep the Noctalia Fastfetch community template disabled so its hook cannot write that config; do not import `fastfetch/themes/noctalia.jsonc`. The import does not change the local GUI selection or deploy the config. If Fastfetch is enabled there, the owner must disable only that template in Noctalia before previewing and deploying the managed Fastfetch config.

## Editor settings and theme ownership

Chezmoi manages the Zed and VS Code user settings, not extensions, authentication, workspace data, or caches. Both use JetBrains Mono Nerd Font, Maple Mono as a fallback, and their respective Material Icon Theme extensions.

Zed retains its system-mode Ayu themes. Noctalia owns the separate generated `zed/themes/noctalia.json`; the settings do not select it. Chezmoi manages the declarative model preferences, registry `codex-acp` declaration and `codebase-memory-mcp` connection settings; account access and the MCP installation and index remain local. The MCP command still uses `/home/vladimir/.local/bin/codebase-memory-mcp`: resolution by name from a desktop-launched Zed session was not verified. Review the path on another machine.

VS Code keeps `NoctaliaTheme`. Noctalia owns the generated asset inside `noctalia.noctaliatheme` 0.0.5; the template expects that extension version and path. The YAML formatter and Claude Code panel preferences use `redhat.vscode-yaml` and `anthropic.claude-code`. The Kubernetes extension retains the workstation-local Helm and kubectl paths under `/home/vladimir/.local/state/vs-kubernetes/tools/`; automatic resolution from the desktop-launched extension host was not verified. Review these paths on another machine. Workspace Trust is enabled: untrusted workspaces can open in Restricted Mode, the startup prompt is shown once, and untrusted files open in a new window.

## Git preference ownership

Chezmoi manages `~/.config/git/config` for the delta pager, navigation and line numbers. Install `delta` to use these settings. Git reads the XDG file before `~/.gitconfig`; the latter can override it. Keep identity, signing, `commit.gpgsign`, and credential-helper configuration in the owner-managed `~/.gitconfig`. No include is needed. The managed `git/ignore` is unchanged.

For the one-time migration on an existing workstation, preview the XDG file, review the diff, then deploy just that file:

```bash
chezmoi diff ~/.config/git/config
chezmoi apply --interactive ~/.config/git/config
```

If `~/.gitconfig` contains the three reviewed duplicates, run this check and cleanup. It checks both files before removing only those three local definitions. The three effective values should then come from `~/.config/git/config`: `delta`, `true`, and `true`. If the check fails, review the discrepancy before making changes. On a fresh machine with no duplicates, skip the cleanup.

```bash
(
    set -eu
    xdg="$HOME/.config/git/config"
    local_config="$HOME/.gitconfig"
    for entry in core.pager=delta delta.navigate=true delta.line-numbers=true; do
        key=${entry%%=*}
        expected=${entry#*=}
        if [[ $(git config --file "$xdg" --get-all "$key") != "$expected" ||
              $(git config --file "$local_config" --get-all "$key") != "$expected" ]]; then
            printf 'Unexpected value or count for %s; stop and review.\n' "$key" >&2
            exit 1
        fi
    done
    for key in core.pager delta.navigate delta.line-numbers; do
        git config --file "$local_config" --unset-all "$key"
        git -C "$HOME" config --show-scope --show-origin --get "$key"
    done
)
```

`~/.config/mimeapps.list` and the global `~/.config/mise/config.toml` deliberately remain unmanaged. Keep the existing global `opentofu = "latest"` selection local; project tool configuration belongs to each project.

## Umbriel and theme generation

`umbriel/config.toml` includes the sibling modules and `keybinds/` files using relative paths. Alt+Space opens Noctalia Launcher; Super+Space switches the keyboard layout. Optional local `acous_audio` and `acous_audio_16` effects are not managed and are not required.

Umbriel starts Noctalia. The managed Noctalia config enables the built-in templates for Umbriel, GTK, Qt, and other consumers. Let Noctalia generate `umbriel/noctalia.toml` and the other theme outputs after deployment; do not add them to Chezmoi. The Umbriel include is optional, so the base configuration works before generation.

## Noctalia personalization

`noctalia/config.toml` provides the Noctalia 5.7.0 baseline. Changes made in the GUI are saved to Noctalia's `settings.toml` in its state directory and take precedence. Noctalia also owns histories, caches, downloaded catalogs, materialized plugins, and generated themes.

The baseline enables eleven community templates that generate theme resources without editing primary application configuration. Additional templates that can edit application configs, profiles, or installed resources are not reproduced on a fresh install; existing GUI selections remain untouched. Before adding application configs to Chezmoi, check the enabled template hooks. For example, the built-in Kitty, btop, and cava hooks can edit their main configuration files. Keep the existing GTK imports and the optional Umbriel palette include so their hooks need not add them.

Review the bar, dock, notification, OSD, and lockscreen output names and the lockscreen widget positions on different hardware. Pinned apps need the matching desktop IDs. Wallpapers and mpvpaper videos are external assets; select or assign them locally. Exact media selections are not part of this baseline.
