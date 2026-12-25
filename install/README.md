# Automated Installer

## Quick Install (Recommended for Qubes Dedicated Qube)

Inside your target AppVM, run:

```bash
curl -fsSL https://raw.githubusercontent.com/zero-tech-dev/rapid-ops-language/main/install/setup_rapid_ops_language.sh -o setup.sh
chmod +x setup.sh
./setup.sh
```

Or clone first and run locally:

```bash
git clone https://github.com/zero-tech-dev/rapid-ops-language.git
cd rapid-ops-language/install
chmod +x setup_rapid_ops_language.sh
./setup_rapid_ops_language.sh
```

## What the installer does

- Installs git, python3, and attempts to install Anki
- Clones or updates the full repository to `~/rapid-ops-language`
- Copies Anki-ready `.tsv` decks to `~/AnkiDecks/RapidOpsLanguage/`
- Creates a `rapid-ops` command in `~/.local/bin`
- Configures PATH if needed

## After install

1. Run `rapid-ops` for quick access
2. Open Anki → File → Import the `.tsv` files
3. Follow `ANKI_AND_AUDIO_GUIDE.md`
4. Start with the top-200 lists + modules

## Qubes OS Notes

- Run this **inside** the dedicated AppVM (not the template).
- All data is stored under `/home` and will persist across restarts.
- If Anki is not in the template repos, install it via Flatpak or the official package inside the AppVM.
- For maximum isolation, base the AppVM on a minimal template and only install what this script needs.

The materials are now ready for high-tempo use.
