#!/bin/sh

privatePlist="/private/var/root/Library/Preferences/ManagedInstalls.plist"

# Configure opt-in to the testing manifest/catalog.
# For the it-cpe team this sets the development manifest/catalog instead of testing.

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

team="$(get_managed_pref 'com.example.team' 'Team')"

# it-cpe gets development, everyone else gets testing
if [ "${team}" = "it-cpe" ]; then
	/usr/bin/defaults write "${privatePlist}" ClientIdentifier "development"
else
	/usr/bin/defaults write "${privatePlist}" ClientIdentifier "testing"
fi
