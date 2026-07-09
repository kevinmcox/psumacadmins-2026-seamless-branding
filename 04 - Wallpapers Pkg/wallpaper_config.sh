#!/bin/bash

desktoppr="/usr/local/bin/desktoppr"

# Managed Prefernce function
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

detect_brand () {
	# Detect Global Brand; fall back to Acme if unset
	Brand="$(get_managed_pref 'com.example.brand' 'Brand')"
	if [ -z "$Brand" ]; then
		Brand="Acme"
		echo "Brand not detected, defaulting to Acme"
	else
		echo "Brand found: ${Brand}"
	fi
}

# Configure the Wallpaper
if [ -x "${desktoppr}" ]; then
	detect_brand
	echo "Desktoppr exists and is executable, changing the wallpaper."
	# Set all brands to populate System Settings, with the detected brand last
	for b in "Acme" "Globex" "Initech"; do
		[ "${b}" != "${Brand}" ] && "${desktoppr}" "/Library/Desktop Pictures/${b}"
	done
	"${desktoppr}" "/Library/Desktop Pictures/${Brand}"
else
	echo "Desktoppr doesn't exist or isn't executable."
fi
