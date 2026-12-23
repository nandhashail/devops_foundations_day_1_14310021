#!/usr/bin/env bash
# A script to install all the app's production dependencies

set -eo pipefail

# Install mise
curl -fsSL https://mise.run | sh

# Add mise to PATH
export PATH="$HOME/.local/bin:$HOME/.local/share/mise/shims:$PATH"

# Navigate to application directory
cd "$HOME/app"

# Trust mise configuration
mise trust .mise.toml

# Install Node.js and NPM
mise install node
mise use node

# Verify installation
node --version
npm --version

# Install application dependencies
npm ci --omit=dev

echo "Application dependencies installed successfully!"
