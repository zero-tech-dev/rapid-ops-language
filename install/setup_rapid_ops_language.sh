#!/usr/bin/env bash
# Rapid Ops Language — Automated Installer
# Optimized for a dedicated Qubes OS AppVM (Fedora or Debian template)
# Also works on standard Fedora, Debian, Ubuntu, and most Linux systems.
#
# Single command setup: materials + UI + local AI tutor.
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
MODEL_NAME="llama3.2:3b"

echo "=== Rapid Ops Language Installer ==="
echo "Target: Dedicated Qube / Linux environment"
echo "Install directory: $INSTALL_DIR"
echo "Local AI model: $MODEL_NAME (fully offline after download)"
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

echo "[1/8] Installing system dependencies..."
$INSTALL_CMD git python3 python3-pip curl wget || true

# Anki installation (best-effort)
echo "[2/8] Installing Anki (if available)..."
if [[ "$PKG_MGR" == "dnf" ]]; then
    sudo dnf install -y anki || echo "Anki package not found in repos. Install Flatpak version or download from apps.ankiweb.net"
elif [[ "$PKG_MGR" == "apt" ]]; then
    sudo apt install -y anki || echo "Anki package not found. Install Flatpak or official package."
fi

echo "[3/8] Installing Ollama (local AI runtime)..."
if ! command -v ollama &>/dev/null; then
    curl -fsSL https://ollama.com/install.sh | sh
else
    echo "Ollama already installed."
fi

# Start Ollama service in background if not running
if ! pgrep -x "ollama" > /dev/null; then
    echo "Starting Ollama service..."
    ollama serve > /dev/null 2>&1 &
    sleep 3
fi

echo "[4/8] Pulling small dedicated language model ($MODEL_NAME)..."
echo "This is a one-time download. After this the AI is fully local."
ollama pull "$MODEL_NAME" || echo "Model pull failed — you can run 'ollama pull $MODEL_NAME' later."

echo "[5/8] Cloning or updating repository..."
if [[ -d "$INSTALL_DIR" ]]; then
    echo "Directory exists. Pulling latest..."
    cd "$INSTALL_DIR"
    git pull --ff-only || echo "Pull failed — continuing with existing copy"
else
    git clone "$REPO_URL" "$INSTALL_DIR"
fi

cd "$INSTALL_DIR"

echo "[6/8] Installing Python dependencies (UI + local AI client)..."
python3 -m pip install --user -r requirements.txt || echo "Pip install had issues — you can run it manually later"

echo "[7/8] Preparing Anki deck directory..."
mkdir -p "$ANKI_DECKS_DIR"
cp -v languages/arabic/anki/*.tsv "$ANKI_DECKS_DIR/" 2>/dev/null || true
cp -v languages/farsi/anki/*.tsv "$ANKI_DECKS_DIR/" 2>/dev/null || true

echo "[8/8] Creating convenience launchers..."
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
echo "Local AI: Ollama + llama3.2:3b"
echo
echo "Launch UI:          rapid-ops-ui"
echo "Open README:        xdg-open README.md 2>/dev/null || cat README.md"
EOF
chmod +x "$HOME/.local/bin/rapid-ops"

# UI launcher
cat > "$HOME/.local/bin/rapid-ops-ui" << 'EOF'
#!/usr/bin/env bash
INSTALL_DIR="$HOME/rapid-ops-language"
cd "$INSTALL_DIR" || exit 1
# Ensure Ollama is running
if ! pgrep -x "ollama" > /dev/null; then
    ollama serve > /dev/null 2>&1 &
    sleep 2
fi
echo "Starting Rapid Ops Language UI (with local AI)..."
echo "Open http://localhost:8501 in your browser"
python3 -m streamlit run app.py --server.headless true --server.port 8501
EOF
chmod +x "$HOME/.local/bin/rapid-ops-ui"

# Ensure ~/.local/bin is in PATH
if [[ ":$PATH:" != *":$HOME/.local/bin:"* ]]; then
    echo 'export PATH="$HOME/.local/bin:$PATH"' >> "$HOME/.bashrc"
    export PATH="$HOME/.local/bin:$PATH"
fi

echo
echo "============================================"
echo "Rapid Ops Language is fully ready."
echo "============================================"
echo "Install location : $INSTALL_DIR"
echo "Anki decks      : $ANKI_DECKS_DIR"
echo "Local AI model  : $MODEL_NAME (offline)"
echo "Materials cmd   : rapid-ops"
echo "UI + AI command : rapid-ops-ui"
echo
echo "Next steps inside this Qube:"
echo "  1. Run: rapid-ops-ui"
echo "  2. Open http://localhost:8501"
echo "  3. Go to 'AI Practice' and start speaking"
echo "  4. Import Anki decks from $ANKI_DECKS_DIR"
echo
echo "Everything is local. No data leaves this machine after the one-time model download."
echo "For Qubes: All data persists in /home."
