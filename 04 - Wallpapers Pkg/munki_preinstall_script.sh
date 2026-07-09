#!/bin/bash

## Make sure a user is logged in, if not try again later

## Get current user
currentUser=$( echo "show State:/Users/ConsoleUser" | /usr/sbin/scutil | /usr/bin/awk '/Name :/ { print $3 }' )
if [[ -z "$currentUser" || "$currentUser" = "loginwindow" ]]; then
	# Exit with an error so Munki will try again with the user logged in.
	echo "No user logged in, cannot confgure wallpaper folders."
	exit 1
fi
