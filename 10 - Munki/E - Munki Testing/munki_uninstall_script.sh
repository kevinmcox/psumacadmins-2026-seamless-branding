#!/bin/sh

privatePlist="/private/var/root/Library/Preferences/ManagedInstalls.plist"

# Opt out: drop back to the production catalog.

# Remove the opt-in so default manifest resolution applies (site_default)
/usr/bin/defaults delete "${privatePlist}" ClientIdentifier 2>/dev/null
