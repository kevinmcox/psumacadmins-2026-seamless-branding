#!/bin/sh

## SupportApp images

# Create the directory if needed
LOGOS_DIR="/Library/Acme/logos"
SA_DIR="/Library/Application Support/SupportApp"
/bin/mkdir -p "$SA_DIR"

# Resize and copy logos
/usr/bin/sips --resampleHeight 96 "$LOGOS_DIR/Brand-darkmode.png" --out "$SA_DIR/Logo-darkmode.png"
/usr/bin/sips --resampleHeight 96 "$LOGOS_DIR/Brand-lightmode.png" --out "$SA_DIR/Logo-lightmode.png"

# Symlink the Icon
/bin/ln -sf "$LOGOS_DIR/Brand-lightmode.png" "$SA_DIR/Icon.png"