#!/bin/bash

# Managed Preference function
get_managed_pref() {
	# $1: domain, $2: key — returns value on stdout (or empty)
	value="$(/usr/bin/osascript -l JavaScript 2>/dev/null <<EndOfScript
ObjC.import('Foundation');
var v = $.NSUserDefaults.alloc.initWithSuiteName('$1').objectForKey('$2');
v = ObjC.unwrap(v);
(v !== null && v !== undefined) ? String(v) : '';
EndOfScript
	)"
	[ -z "${value}" ] && value="$(/usr/bin/defaults read "/Library/Managed Preferences/$1.plist" "$2" 2>/dev/null)"
	printf '%s' "${value}"
}

# Detect Global Brand; if none is set there's nothing correct to reset to —
# a missing Brand profile is a different problem than wrong branding. Bail
# out before touching anything on disk.
Brand="$(get_managed_pref 'com.example.brand' 'Brand')"
if [ -z "${Brand}" ]; then
	echo "No Brand detected; nothing to reset. Contact IT if this Mac is missing its Brand profile."
	exit 1
fi
echo "Brand found: ${Brand}"

# Reset Corp global branding
/bin/rm -f "/Library/Acme/logos/Brand-darkmode.png"
/bin/rm -f "/Library/Acme/logos/Brand-lightmode.png"
/bin/rm -f "/Library/Application Support/SupportApp/Icon.png"
/bin/rm -f "/Library/Application Support/SupportApp/Logo-darkmode.png"
/bin/rm -f "/Library/Application Support/SupportApp/Logo-lightmode.png"

# Create the generic logos
DIR="/Library/Acme/logos"
/bin/ln -sf "$DIR/${Brand}-darkmode.png" "$DIR/Brand-darkmode.png"
/bin/ln -sf "$DIR/${Brand}-lightmode.png" "$DIR/Brand-lightmode.png"

## SupportApp images

# Create the directory if needed
SA_DIR="/Library/Application Support/SupportApp"
/bin/mkdir -p "$SA_DIR"

# Resize and copy logos
/usr/bin/sips --resampleHeight 96 "$DIR/Brand-darkmode.png" --out "$SA_DIR/Logo-darkmode.png" &>/dev/null
/usr/bin/sips --resampleHeight 96 "$DIR/Brand-lightmode.png" --out "$SA_DIR/Logo-lightmode.png" &>/dev/null

# Symlink the Icon
/bin/ln -sf "$DIR/Brand-lightmode.png" "$SA_DIR/Icon.png"

# Kill SupportApp so it will relaunch and display the new branding right away
/usr/bin/pkill -x Support 2>/dev/null
