# Dotfiles

Personal workstation configuration managed with Chezmoi. Edit the source tree, not the deployed files. On this workstation `chezmoi source-path` points to `~/.local/share/chezmoi`; `private_dot_config/` maps to `~/.config/`.

## Managed configuration

- Umbriel 1.0.0: entry point and modules for session startup, input, displays, layout, appearance, animations, window rules, and keybindings.
- The Umbriel session's `xdg-desktop-portal/umbriel-portals.conf`: Umbriel and GTK backends, GNOME Keyring for Secret, and Luciole with GTK fallback for FileChooser.
- Noctalia's declarative `config.toml`, GTK 3/4 and Qt 6 theme consumers, and `environment.d/90-qt.conf` selecting `qt6ct`.

Umbriel and its portal profile have moved from `umbriel-config` into this repository. Do not deploy those paths from the old repository again. Noctalia GUI overrides, Luciole preferences, Kitty, shell, and other application settings are not managed here yet. `codex-config`, `freehand-config`, `tool-updater`, and `asus-user-status-led` remain separate projects.

## Validate and deploy

On a fresh machine install Git, Chezmoi, and Umbriel 1.0.0 with its session launcher. Install Noctalia, the Umbriel and GTK portal backends, GNOME Keyring, Luciole, and `qt6ct` for the configured desktop. The configured appearance also uses Papirus icons and Inter and Liberation Sans fonts. Full keybinding functionality requires the apps and utilities named in the modules, including Kitty, Firefox, Qalculate GTK, btop, `wpctl`, `playerctl`, `pavucontrol`, and `brightnessctl`.

Initialize the source without applying it, then validate Umbriel and preview the intended targets. Skip `init` when this source is already set up. These examples use Bash.

```bash
chezmoi init https://github.com/vovanbl411/dotfiles.git
umbriel config validate --json -c "$(chezmoi source-path)/private_dot_config/umbriel/config.toml"
targets=(~/.config/{umbriel,xdg-desktop-portal/umbriel-portals.conf,noctalia/config.toml,gtk-3.0,gtk-4.0,qt6ct,environment.d/90-qt.conf})
chezmoi diff "${targets[@]}"
```

Umbriel validation should report `"valid": true` with no diagnostics. On a fresh machine, review `outputs.toml` and `window-rules.toml` for hardware-specific modes and monitor assignments. Review the absolute palette path in `qt6ct/qt6ct.conf` if the home path differs. The ASUS NumberPad service and `user-status-led` binding are hardware-specific and require external installation if used.

After reviewing the diff, the owner can deploy those targets with `chezmoi apply --interactive "${targets[@]}"`. This writes the selected configuration to `~/.config/`; skip it when the diff is empty. Validate the deployed Umbriel configuration with `umbriel config validate --json -c ~/.config/umbriel/config.toml`.

## Umbriel and theme generation

`umbriel/config.toml` includes the sibling modules and `keybinds/` files using relative paths. Alt+Space opens Noctalia Launcher; Super+Space switches the keyboard layout. Optional local `acous_audio` and `acous_audio_16` effects are not managed and are not required.

Umbriel starts Noctalia. The managed Noctalia config enables the built-in templates for Umbriel, GTK, Qt, and other consumers. Let Noctalia generate `umbriel/noctalia.toml` and the other theme outputs after deployment; do not add them to Chezmoi. The Umbriel include is optional, so the base configuration works before generation. Existing Noctalia GUI overrides can affect generation and are not reproduced by this repository.
