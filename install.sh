#!/bin/bash
#
# CacheSense Installer
# Usage: curl -fsSL https://raw.githubusercontent.com/akamaty323/cachesense/main/install.sh | bash
#

set -euo pipefail

REPO="akamaty323/cachesense"
INSTALL_DIR="/usr/local/bin"
SCRIPT_NAME="cachesense"

# Colors
GREEN='\033[0;32m'
CYAN='\033[0;36m'
NC='\033[0m'

echo -e "${CYAN}Installing CacheSense...${NC}"

# Check if /usr/local/bin exists and is writable
if [[ ! -d "$INSTALL_DIR" ]]; then
    echo "Creating $INSTALL_DIR..."
    sudo mkdir -p "$INSTALL_DIR"
fi

# Download the shell script
echo "Downloading cachesense.sh..."
curl -fsSL "https://raw.githubusercontent.com/$REPO/main/scripts/cachesense.sh" -o "/tmp/$SCRIPT_NAME"
chmod +x "/tmp/$SCRIPT_NAME"

# Install
if [[ -w "$INSTALL_DIR" ]]; then
    mv "/tmp/$SCRIPT_NAME" "$INSTALL_DIR/$SCRIPT_NAME"
else
    echo "Requires sudo to install to $INSTALL_DIR"
    sudo mv "/tmp/$SCRIPT_NAME" "$INSTALL_DIR/$SCRIPT_NAME"
fi

echo ""
echo -e "${GREEN}CacheSense installed successfully!${NC}"
echo ""
echo "Usage:"
echo "  cachesense scan          # Scan all caches"
echo "  cachesense clean --safe  # Clean safe caches"
echo "  cachesense help          # Show help"
echo ""
echo "Run 'cachesense scan' to get started!"
