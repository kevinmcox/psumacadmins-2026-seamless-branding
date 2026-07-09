#!/bin/bash

# Detect the currently set Corp team and set the fact "CORP_Team" to that value. If no team is set, set to an empty string.

script_dir=$( cd -- "$( /usr/bin/dirname -- "${BASH_SOURCE[0]}" )" &> /dev/null && pwd )
source "$script_dir/lib/util.sh"

team=$( get_mgd_pref com.example.team Team )
set_fact CORP_Team string "$team"
