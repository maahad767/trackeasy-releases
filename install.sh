#!/bin/sh
set -e

REPO="maahad767/trackeasy-releases"
BINARY_NAME="tracker"
INSTALL_DIR="${HOME}/.local/bin"

# Detect OS
OS="$(uname -s)"
case "$OS" in
    Linux)  OS="unknown-linux-gnu" ;;
    Darwin) OS="apple-darwin" ;;
    *)      echo "Unsupported OS: $OS"; exit 1 ;;
esac

# Detect architecture
ARCH="$(uname -m)"
case "$ARCH" in
    x86_64)  ARCH="x86_64" ;;
    aarch64|arm64) ARCH="aarch64" ;;
    *)       echo "Unsupported architecture: $ARCH"; exit 1 ;;
esac

TARGET="${ARCH}-${OS}"
echo "Detected platform: ${TARGET}"

# Get latest release
LATEST=$(curl -fsSL "https://api.github.com/repos/${REPO}/releases/latest" | grep '"tag_name"' | head -1 | cut -d'"' -f4)
if [ -z "$LATEST" ]; then
    echo "Failed to fetch latest release."
    exit 1
fi
echo "Latest version: ${LATEST}"

# Download binary
DOWNLOAD_URL="https://github.com/${REPO}/releases/download/${LATEST}/tracker-${TARGET}"
echo "Downloading from ${DOWNLOAD_URL}..."
curl -fsSL -o "/tmp/${BINARY_NAME}" "${DOWNLOAD_URL}"
chmod +x "/tmp/${BINARY_NAME}"

# Install
mkdir -p "${INSTALL_DIR}"
mv "/tmp/${BINARY_NAME}" "${INSTALL_DIR}/${BINARY_NAME}"
echo "Installed to ${INSTALL_DIR}/${BINARY_NAME}"

# Create default config
CONFIG_DIR="${HOME}/.config/trackeasy"
if [ ! -f "${CONFIG_DIR}/config.toml" ]; then
    mkdir -p "${CONFIG_DIR}"
    cat > "${CONFIG_DIR}/config.toml" << 'TOML'
[general]
default_project = ""
time_format = "24h"
week_start = "monday"

[export]
default_format = "csv"
output_dir = "~/trackeasy-exports"
TOML
    echo "Created default config at ${CONFIG_DIR}/config.toml"
fi

# Check PATH
case ":$PATH:" in
    *":${INSTALL_DIR}:"*) ;;
    *)
        echo ""
        echo "NOTE: ${INSTALL_DIR} is not in your PATH."
        echo "Add this to your shell profile (~/.bashrc, ~/.zshrc, etc.):"
        echo "  export PATH=\"\$HOME/.local/bin:\$PATH\""
        ;;
esac

echo ""
echo "TrackeEasy installed successfully! Run 'tracker' to get started."
