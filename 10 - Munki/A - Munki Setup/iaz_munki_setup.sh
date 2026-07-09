#!/bin/sh

privatePlist="/private/var/root/Library/Preferences/ManagedInstalls.plist"

# Create the Managed Installs Logs directory and an empty log file
/bin/mkdir -p "/Library/Managed Installs/Logs"
/usr/bin/touch "/Library/Managed Installs/Logs/ManagedSoftwareUpdate.log"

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

# Detect Team
TEAM="$(get_managed_pref 'com.example.team' 'Team')"

# Only teams that need a non-production catalog get a ClientIdentifier; everyone
# else is left unset and falls to default manifest resolution (site_default).
# Brand doesn't affect the ClientIdentifier here — brand/team-based manifest
# routing happens via the Munki Facts predicates instead.
case "${TEAM}" in
	it-cpe )
		/usr/bin/defaults write "${privatePlist}" ClientIdentifier "development"
		;;
	it | security )
		/usr/bin/defaults write "${privatePlist}" ClientIdentifier "testing"
		;;
	* )
		# No ClientIdentifier → default manifest resolution → site_default
		;;
esac
