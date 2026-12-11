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
- `git/ignore`: global exclusion for Claude Code’s personal project overrides (`**/.claude/settings.local.json`).

Umbriel and its portal profile have moved from `umbriel-config` into this repository. Do not deploy those paths from the old repository again. Noctalia GUI overrides remain app-managed. Kitty, shell, and other unlisted application settings are not managed here. `codex-config`, `freehand-config`, `tool-updater`, and `asus-user-status-led` remain separate projects.

## Validate and deploy

On a fresh machine install Git, Chezmoi, and Umbriel 1.0.0 with its session launcher. Install Noctalia, the Umbriel and GTK portal backends, GNOME Keyring, Luciole, and `qt6ct` for the configured desktop. Install Yazi and Zellij if you use their configurations. The configured appearance also uses Papirus icons and Inter and Liberation Sans fonts. Full keybinding functionality requires the apps and utilities named in the modules, including Kitty, Firefox, Qalculate GTK, btop, `wpctl`, `playerctl`, `pavucontrol`, and `brightnessctl`.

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
targets=(~/.config/{umbriel,xdg-desktop-portal/umbriel-portals.conf,noctalia/config.toml,gtk-3.0,gtk-4.0,qt6ct,environment.d/90-qt.conf,luciole/settings.toml,yazi/yazi.toml,zellij/config.kdl,git/ignore})
chezmoi diff "${targets[@]}"
```

Umbriel validation should report `"valid": true` with no diagnostics. On a fresh machine, review `outputs.toml` and `window-rules.toml` for hardware-specific modes and monitor assignments. Review the absolute palette path in `qt6ct/qt6ct.conf` if the home path differs. The ASUS NumberPad service and `user-status-led` binding are hardware-specific and require external installation if used.

After reviewing the diff, the owner can deploy those targets with `chezmoi apply --interactive "${targets[@]}"`. This writes the selected configuration to `~/.config/`; skip it when the diff is empty. Validate the deployed Umbriel configuration with `umbriel config validate --json -c ~/.config/umbriel/config.toml`.

## Luciole, Yazi, and Zellij ownership

Chezmoi owns the reviewed Luciole preference baseline. After intentional GUI changes, review `chezmoi diff ~/.config/luciole/settings.toml`, then promote the changes with `chezmoi re-add ~/.config/luciole/settings.toml` and review the source diff. Do not add Luciole’s `colors.toml`, locks, or runtime data; Noctalia owns the palette.

Chezmoi manages only `yazi/yazi.toml`. Yazi 26.9.1 reads `[mgr]` and ignores the preserved legacy `[manager]` section; changing it would activate the saved hidden-file and sorting preferences. Noctalia owns the existing `yazi/theme.toml` integration and `yazi/flavors/noctalia.yazi/` output.

Chezmoi manages only `zellij/config.kdl`. Noctalia generates `zellij/themes/noctalia.kdl`; local keymap exports, layouts, downloaded plugins, and session state stay outside Chezmoi.

## Umbriel and theme generation

`umbriel/config.toml` includes the sibling modules and `keybinds/` files using relative paths. Alt+Space opens Noctalia Launcher; Super+Space switches the keyboard layout. Optional local `acous_audio` and `acous_audio_16` effects are not managed and are not required.

Umbriel starts Noctalia. The managed Noctalia config enables the built-in templates for Umbriel, GTK, Qt, and other consumers. Let Noctalia generate `umbriel/noctalia.toml` and the other theme outputs after deployment; do not add them to Chezmoi. The Umbriel include is optional, so the base configuration works before generation.

## Noctalia personalization

`noctalia/config.toml` provides the Noctalia 5.7.0 baseline. Changes made in the GUI are saved to Noctalia's `settings.toml` in its state directory and take precedence. Noctalia also owns histories, caches, downloaded catalogs, materialized plugins, and generated themes.

The baseline enables eleven community templates that generate theme resources without editing primary application configuration. Additional templates that can edit application configs, profiles, or installed resources are not reproduced on a fresh install; existing GUI selections remain untouched. Before adding application configs to Chezmoi, check the enabled template hooks. For example, the built-in Kitty, btop, and cava hooks can edit their main configuration files. Keep the existing GTK imports and the optional Umbriel palette include so their hooks need not add them.

Review the bar, dock, notification, OSD, and lockscreen output names and the lockscreen widget positions on different hardware. Pinned apps need the matching desktop IDs. Wallpapers and mpvpaper videos are external assets; select or assign them locally. Exact media selections are not part of this baseline.
