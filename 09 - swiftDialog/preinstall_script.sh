#!/bin/sh

if [ ! -d "/Library/Application Support/Dialog/" ]; then
	/bin/mkdir "/Library/Application Support/Dialog/"
fi

/usr/bin/sips --resampleHeightWidthMax 1024 --padToHeightWidth 1024 1024 \
	"/Library/Acme/logos/Brand-lightmode.png" \
	--out "/Library/Application Support/Dialog/Dialog.png"
