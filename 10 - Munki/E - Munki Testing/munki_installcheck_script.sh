#!/bin/sh

privatePlist="/private/var/root/Library/Preferences/ManagedInstalls.plist"

# MunkiTesting advances a Mac to its team's pre-release catalog: testing or development
# The Mac counts as "installed" once it is on ANY pre-release catalog.

checkClientIdentifier="$(/usr/bin/defaults read "${privatePlist}" ClientIdentifier 2>/dev/null)"
case "${checkClientIdentifier}" in
	testing | development )
		# Already on a pre-release catalog
		exit 1
		;;
	* )
		# production / blank / legacy -> apply the team's default
		exit 0
		;;
esac
	