# Dotfiles project instructions

- This repository is the authoritative source for personal workstation configuration (desktop, shell and CLI, applications, scripts, and systemd user units). System configuration, packaging, overlays, infrastructure, and independently maintained projects stay outside its scope.
- Chezmoi owns deployment; on this workstation its active source is `~/myGit-repositories/dotfiles`. Check the active source, Git state, and deployed files before editing. Give each managed target one authoritative source and preserve unrelated user changes.
- Track declarative configuration only. Keep generated files, runtime state, caches, logs, backups, histories, and plaintext secrets out of Git. Noctalia exclusively owns its generated themes; Chezmoi manages the inputs and consumer configuration, not the outputs.
- Preview the relevant targets with native `chezmoi diff` or a targeted dry run before deployment. Use native application validation where available; for Umbriel, run `umbriel config validate --json -c <config.toml>` against the supported version. Do not apply unrelated changes or deploy a target that already matches.
- Work as a regular user without elevation. The owner controls privileged operations, commits, and pushes.
