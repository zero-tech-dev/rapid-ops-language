#!/usr/bin/env bash
# Rapid Ops Language — Automated Installer
# Optimized for a dedicated Qubes OS AppVM (Fedora or Debian template)
# Also works on standard Fedora, Debian, Ubuntu, and most Linux systems.
#
# Usage:
#   chmod +x setup_rapid_ops_language.sh
#   ./setup_rapid_ops_language.sh
#
# Run this inside the target AppVM. Persistent data lives in /home.

set -euo pipefail

REPO_URL="https://github.com/zero-tech-dev/rapid-ops-language.git"
INSTALL_DIR="$HOME/rapid-ops-language"
ANKI_DECKS_DIR="$HOME/AnkiDecks/RapidOpsLanguage"

echo "=== Rapid Ops Language Installer ==="
echo "Target: Dedicated Qube / Linux environment"
echo "Install directory: $INSTALL_DIR"
echo

# Detect package manager
if command -v dnf &>/dev/null; then
    PKG_MGR="dnf"
    INSTALL_CMD="sudo dnf install -y"
elif command -v apt &>/dev/null; then
    PKG_MGR="apt"
    INSTALL_CMD="sudo apt update && sudo apt install -y"
else
    echo "Unsupported package manager. Install git, python3, and anki manually."
    exit 1
fi

echo "[1/6] Installing system dependencies..."
$INSTALL_CMD git python3 python3-pip curl wget || true

# Anki installation (best-effort)
echo "[2/6] Installing Anki (if available)..."
if [[ "$PKG_MGR" == "dnf" ]]; then
    sudo dnf install -y anki || echo "Anki package not found in repos. Install Flatpak version or download from apps.ankiweb.net"
elif [[ "$PKG_MGR" == "apt" ]]; then
    sudo apt install -y anki || echo "Anki package not found. Install Flatpak or official package."
fi

echo "[3/6] Cloning or updating repository..."
if [[ -d "$INSTALL_DIR" ]]; then
    echo "Directory exists. Pulling latest..."
    cd "$INSTALL_DIR"
    git pull --ff-only || echo "Pull failed — continuing with existing copy"
else
    git clone "$REPO_URL" "$INSTALL_DIR"
fi

cd "$INSTALL_DIR"

echo "[4/6] Preparing Anki deck directory..."
mkdir -p "$ANKI_DECKS_DIR"
cp -v languages/arabic/anki/*.tsv "$ANKI_DECKS_DIR/" 2>/dev/null || true
cp -v languages/farsi/anki/*.tsv "$ANKI_DECKS_DIR/" 2>/dev/null || true

echo "[5/6] Creating convenience launcher..."
LAUNCHER="$HOME/.local/bin/rapid-ops"
mkdir -p "$HOME/.local/bin"
cat > "$LAUNCHER" << 'EOF'
#!/usr/bin/env bash
# Quick launcher for Rapid Ops Language materials
INSTALL_DIR="$HOME/rapid-ops-language"
cd "$INSTALL_DIR" || exit 1
echo "Rapid Ops Language"
echo "==================="
echo "Materials: $INSTALL_DIR"
echo "Anki decks: $HOME/AnkiDecks/RapidOpsLanguage"
echo
echo "Open README:        xdg-open README.md 2>/dev/null || cat README.md"
echo "Open Anki guide:    xdg-open ANKI_AND_AUDIO_GUIDE.md 2>/dev/null || cat ANKI_AND_AUDIO_GUIDE.md"
echo "Arabic top list:    xdg-open languages/arabic/top-200.md 2>/dev/null || less languages/arabic/top-200.md"
echo "Farsi top list:     xdg-open languages/farsi/top-200.md 2>/dev/null || less languages/farsi/top-200.md"
echo
echo "To import Anki decks: Open Anki → File → Import → select files from $HOME/AnkiDecks/RapidOpsLanguage"
EOF
chmod +x "$LAUNCHER"

# Ensure ~/.local/bin is in PATH for this session and future
if [[ ":$PATH:" != *":$HOME/.local/bin:"* ]]; then
    echo 'export PATH="$HOME/.local/bin:$PATH"' >> "$HOME/.bashrc"
    export PATH="$HOME/.local/bin:$PATH"
fi

echo "[6/6] Installation complete."
echo
echo "============================================"
echo "Rapid Ops Language is ready."
echo "============================================"
echo "Install location : $INSTALL_DIR"
echo "Anki decks      : $ANKI_DECKS_DIR"
echo "Quick command   : rapid-ops"
echo
echo "Next steps inside this Qube:"
echo "  1. Run: rapid-ops"
echo "  2. Open Anki and import the .tsv files from $ANKI_DECKS_DIR"
echo "  3. Follow ANKI_AND_AUDIO_GUIDE.md for audio + reading setup"
echo "  4. Begin with Arabic or Farsi top-200 list"
echo
echo "For Qubes: This AppVM now has the materials in persistent /home storage."
echo "You can shut down and restart the Qube safely."
