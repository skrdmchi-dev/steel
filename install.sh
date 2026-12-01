#!/usr/bin/env sh
# Steel Programming Language installer for Linux and macOS.
# Usage:
#   curl -fsSL https://raw.githubusercontent.com/skrdmchi-dev/steel/main/install.sh | sh
#   curl -fsSL https://raw.githubusercontent.com/skrdmchi-dev/steel/main/install.sh | sh -s -- --uninstall

set -eu

REPO="skrdmchi-dev/steel"
INSTALL_DIR="${STEEL_INSTALL_DIR:-$HOME/.local/bin}"

if [ "${1:-}" = "--uninstall" ]; then
  if [ -f "$INSTALL_DIR/steel" ]; then
    rm -f "$INSTALL_DIR/steel"
    echo "Removed $INSTALL_DIR/steel"
  else
    echo "steel not found in $INSTALL_DIR"
  fi
  exit 0
fi

OS="$(uname -s | tr '[:upper:]' '[:lower:]')"
ARCH="$(uname -m)"

case "$OS" in
  linux)  PLATFORM="linux" ;;
  darwin) PLATFORM="macos" ;;
  *)
    echo "Unsupported OS: $OS" >&2
    exit 1
    ;;
esac

case "$ARCH" in
  x86_64|amd64) ARCH_NAME="x86_64" ;;
  arm64|aarch64) ARCH_NAME="arm64" ;;
  *)
    echo "Unsupported architecture: $ARCH" >&2
    exit 1
    ;;
esac

ASSET="steel-${PLATFORM}-${ARCH_NAME}.tar.gz"
VERSION="${STEEL_VERSION:-latest}"

if [ "$VERSION" = "latest" ]; then
  URL="https://github.com/${REPO}/releases/latest/download/${ASSET}"
else
  URL="https://github.com/${REPO}/releases/download/${VERSION}/${ASSET}"
fi

TMP_DIR="$(mktemp -d)"
trap 'rm -rf "$TMP_DIR"' EXIT

echo "Downloading Steel (${PLATFORM}/${ARCH_NAME}) from:"
echo "  $URL"

if command -v curl >/dev/null 2>&1; then
  curl -fL --progress-bar "$URL" -o "$TMP_DIR/$ASSET"
elif command -v wget >/dev/null 2>&1; then
  wget -qO "$TMP_DIR/$ASSET" "$URL"
else
  echo "Error: curl or wget is required to download Steel." >&2
  exit 1
fi

tar -xzf "$TMP_DIR/$ASSET" -C "$TMP_DIR"
mkdir -p "$INSTALL_DIR"

if [ -f "$TMP_DIR/steel" ]; then
  install -m 755 "$TMP_DIR/steel" "$INSTALL_DIR/steel"
else
  BIN_FOUND="$(find "$TMP_DIR" -maxdepth 2 -type f -name steel | head -n 1)"
  if [ -z "$BIN_FOUND" ]; then
    echo "Error: steel binary not found in archive." >&2
    exit 1
  fi
  install -m 755 "$BIN_FOUND" "$INSTALL_DIR/steel"
fi

echo ""
echo "Installed Steel to: $INSTALL_DIR/steel"
case ":$PATH:" in
  *":$INSTALL_DIR:"*) ;;
  *)
    echo "Add Steel to your PATH by adding this line to ~/.bashrc or ~/.zshrc:"
    echo "  export PATH=\"$INSTALL_DIR:\$PATH\""
    ;;
esac

"$INSTALL_DIR/steel" --version || true
