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

echo "[1/7] Installing system dependencies..."
$INSTALL_CMD git python3 python3-pip curl wget || true

# Anki installation (best-effort)
echo "[2/7] Installing Anki (if available)..."
if [[ "$PKG_MGR" == "dnf" ]]; then
    sudo dnf install -y anki || echo "Anki package not found in repos. Install Flatpak version or download from apps.ankiweb.net"
elif [[ "$PKG_MGR" == "apt" ]]; then
    sudo apt install -y anki || echo "Anki package not found. Install Flatpak or official package."
fi

echo "[3/7] Cloning or updating repository..."
if [[ -d "$INSTALL_DIR" ]]; then
    echo "Directory exists. Pulling latest..."
    cd "$INSTALL_DIR"
    git pull --ff-only || echo "Pull failed — continuing with existing copy"
else
    git clone "$REPO_URL" "$INSTALL_DIR"
fi

cd "$INSTALL_DIR"

echo "[4/7] Installing Python UI dependencies..."
python3 -m pip install --user -r requirements.txt || echo "Pip install had issues — you can run it manually later"

echo "[5/7] Preparing Anki deck directory..."
mkdir -p "$ANKI_DECKS_DIR"
cp -v languages/arabic/anki/*.tsv "$ANKI_DECKS_DIR/" 2>/dev/null || true
cp -v languages/farsi/anki/*.tsv "$ANKI_DECKS_DIR/" 2>/dev/null || true

echo "[6/7] Creating convenience launchers..."
mkdir -p "$HOME/.local/bin"

# Materials launcher
cat > "$HOME/.local/bin/rapid-ops" << 'EOF'
#!/usr/bin/env bash
INSTALL_DIR="$HOME/rapid-ops-language"
cd "$INSTALL_DIR" || exit 1
echo "Rapid Ops Language"
echo "==================="
echo "Materials: $INSTALL_DIR"
echo "Anki decks: $HOME/AnkiDecks/RapidOpsLanguage"
echo
echo "Launch UI:          rapid-ops-ui"
echo "Open README:        xdg-open README.md 2>/dev/null || cat README.md"
echo "Arabic top list:    xdg-open languages/arabic/top-200.md 2>/dev/null || less languages/arabic/top-200.md"
EOF
chmod +x "$HOME/.local/bin/rapid-ops"

# UI launcher
cat > "$HOME/.local/bin/rapid-ops-ui" << 'EOF'
#!/usr/bin/env bash
INSTALL_DIR="$HOME/rapid-ops-language"
cd "$INSTALL_DIR" || exit 1
echo "Starting Rapid Ops Language UI..."
echo "Open http://localhost:8501 in your browser"
python3 -m streamlit run app.py --server.headless true --server.port 8501
EOF
chmod +x "$HOME/.local/bin/rapid-ops-ui"

# Ensure ~/.local/bin is in PATH
if [[ ":$PATH:" != *":$HOME/.local/bin:"* ]]; then
    echo 'export PATH="$HOME/.local/bin:$PATH"' >> "$HOME/.bashrc"
    export PATH="$HOME/.local/bin:$PATH"
fi

echo "[7/7] Installation complete."
echo
echo "============================================"
echo "Rapid Ops Language is ready."
echo "============================================"
echo "Install location : $INSTALL_DIR"
echo "Anki decks      : $ANKI_DECKS_DIR"
echo "Materials cmd   : rapid-ops"
echo "UI command      : rapid-ops-ui"
echo
echo "Next steps inside this Qube:"
echo "  1. Run: rapid-ops-ui    (opens local minimalist interface)"
echo "  2. Import Anki decks from $ANKI_DECKS_DIR"
echo "  3. Start speaking practice immediately"
echo
echo "For Qubes: All data is in persistent /home storage."
