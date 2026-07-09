#!/bin/bash

## Use WallPaperFolderManager to add the wallpaper folders to System Settings

## Get current user
currentUser=$( echo "show State:/Users/ConsoleUser" | /usr/sbin/scutil | /usr/bin/awk '/Name :/ { print $3 }' )
# get the current user's UID
uid=$(id -u "$currentUser")

# runAsUser function
runAsUser() {
	/bin/launchctl asuser "$uid" sudo -u "$currentUser" "$@"
}

## Add Wallpaper folders to System Settings

WFM="/usr/local/bin/wallpaper-folder"

if [ ! -x ${WFM} ]; then
	exit
else
	runAsUser ${WFM} add "/Library/Desktop Pictures/Acme" --no-restart >/dev/null 2>&1
	runAsUser ${WFM} add "/Library/Desktop Pictures/Initech" --no-restart >/dev/null 2>&1
	runAsUser ${WFM} add "/Library/Desktop Pictures/Globex" >/dev/null 2>&1
fi

# Always exit 0 even if WFM errors because the folders were already configured
exit 0
