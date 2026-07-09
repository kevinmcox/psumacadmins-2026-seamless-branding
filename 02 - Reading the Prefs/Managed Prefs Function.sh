#!/bin/sh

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

# Detect Global Brand; fall back to Acme if unset
Brand="$(get_managed_pref 'com.example.brand' 'Brand')"
if [ -z "${Brand}" ]; then
	Brand="Acme"
	echo "Brand not detected, defaulting to Acme"
else
	echo "Brand found: ${Brand}"
fi

# Detect Global Team; no fallback, Team is optional
Team="$(get_managed_pref 'com.example.team' 'Team')"
if [ -z "${Team}" ]; then
	echo "Team not detected"
else
	echo "Team found: ${Team}"
fi
