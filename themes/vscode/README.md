# Northling Midnight for Visual Studio Code

## Installation

**Linux:** run install.sh. The extension is copied to ~/.vscode/extensions.

**Windows:** run install-windows.ps1 (the code command must be available). Alternatively, install the VSIX manually:

    code --install-extension dist/northling-midnight-<version>.vsix

Then open the Color Theme picker with Ctrl+K, Ctrl+T and select **Northling Midnight**.

## Rebuild the VSIX

After changing the theme, rebuild the package with:

    python3 scripts/dev/build-vsix.py
