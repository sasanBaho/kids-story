#!/bin/bash

CONFIG_PATH="${SRCROOT}/Secrets.xcconfig"

# Overwrite and start with the first key
echo "OPENAI_API_KEY=${OPENAI_API_KEY}" > "$CONFIG_PATH"

# Append the rest
echo "DEEPSEEK_API_KEY=${DEEPSEEK_API_KEY}" >> "$CONFIG_PATH"
echo "REVENUECAT_API_KEY=${REVENUECAT_API_KEY}" >> "$CONFIG_PATH"

echo "✅ Secrets.xcconfig generated at $CONFIG_PATH"
