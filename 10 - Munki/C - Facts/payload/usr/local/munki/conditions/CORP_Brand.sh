#!/bin/bash

# Detect the currently set Corp brand and set the fact "CORP_Brand" to that value. If no brand is set, default to "Acme".

script_dir=$( cd -- "$( /usr/bin/dirname -- "${BASH_SOURCE[0]}" )" &> /dev/null && pwd )
source "$script_dir/lib/util.sh"

brand=$( get_mgd_pref com.example.brand Brand )

# No brand profile delivered yet → treat as Acme.
if [ -z "$brand" ]; then
    brand="Acme"
fi

set_fact CORP_Brand string "$brand"
