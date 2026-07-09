#!/bin/bash

# Detect the currently set Corp country and set the fact "CORP_Country" to
# that value (ISO 3166-1 alpha-2, e.g. "US", "GB", "DE"). If no country
# profile has been delivered, set to an empty string.

script_dir=$( cd -- "$( /usr/bin/dirname -- "${BASH_SOURCE[0]}" )" &> /dev/null && pwd )
source "$script_dir/lib/util.sh"

country=$( get_mgd_pref com.example.country Country )
set_fact CORP_Country string "$country"
