#!/bin/bash
# Agent Zero Model Switch - Installer
# Adds instant /model command support to Agent Zero

set -e

A0_DIR="${1:-/a0}"
EXT_DIR="$A0_DIR/python/extensions/message_loop_start"
EXT_PY="$A0_DIR/python/helpers/extension.py"

echo "🚀 Installing Agent Zero Model Switch..."
echo "   Agent Zero directory: $A0_DIR"

# Check Agent Zero directory exists
if [ ! -d "$A0_DIR" ]; then
    echo "❌ Agent Zero directory not found: $A0_DIR"
    echo "   Usage: ./install.sh /path/to/agent-zero"
    exit 1
fi

# Check extension directory exists
if [ ! -d "$EXT_DIR" ]; then
    echo "❌ Extensions directory not found: $EXT_DIR"
    echo "   Make sure Agent Zero is properly installed."
    exit 1
fi

# Step 1: Copy the extension
echo "📦 Installing extension..."
cp "$(dirname "$0")/extension/_20_live_model_switch.py" "$EXT_DIR/"
echo "   ✅ Extension copied to $EXT_DIR"

# Step 2: Patch extension.py to disable caching (enables hot-reload)
echo "🔧 Patching extension cache..."
if grep -q 'if False and folder in _cache' "$EXT_PY"; then
    echo "   ✅ Cache patch already applied, skipping."
elif grep -q 'if folder in _cache:' "$EXT_PY"; then
    sed -i 's/    if folder in _cache:/    if False and folder in _cache:  # disabled for hot-reload/' "$EXT_PY"
    echo "   ✅ Cache patch applied to $EXT_PY"
else
    echo "   ⚠️  Could not find cache line in extension.py - please apply patch manually."
    echo "   See patch/disable_extension_cache.patch for instructions."
fi

echo ""
echo "✅ Installation complete!"
echo ""
echo "📋 Next steps:"
echo "   1. Restart Agent Zero once to load the extension"
echo "   2. Use /model commands in chat:"
echo "      /model haiku   - Switch to Haiku 4.5 (fast)"
echo "      /model sonnet  - Switch to Sonnet 4.6 (balanced)"
echo "      /model opus    - Switch to Opus 4.6 (maximum)"
echo ""
echo "🎉 Enjoy instant model switching!"
