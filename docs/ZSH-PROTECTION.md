# Protection of User Zsh Configuration

Northling Arch treats the following files as personal user configuration:

- ~/.zshrc
- ~/.p10k.zsh
- ~/.p10k.northling.zsh
- ~/.zshrc.local

The installer manages only the repository templates dotfiles/zsh/zshrc and dotfiles/zsh/p10k.zsh. They use the seed policy: files are created during the first installation, but if a user edits an installed file, later installations and updates leave it unchanged.

The repository does not deploy .p10k.northling.zsh or .zshrc.local.

The Zsh template loads ~/.p10k.northling.zsh first and falls back to ~/.p10k.zsh when the preferred file is missing. Additional user commands are loaded from ~/.zshrc.local.

Before northling update runs, it creates an archive containing a snapshot of project configuration and every existing personal Zsh file listed above. Home-directory files are stored under home/; XDG Config files are stored under config/ inside the archive in ~/.local/share/northling/backups/.

## Verify the snapshot

    bash tests/test-zsh-snapshot.sh

The archive is a safety backup only. The updater does not restore files from it or overwrite user configuration.
