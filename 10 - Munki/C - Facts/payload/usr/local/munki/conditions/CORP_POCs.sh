#!/bin/bash

# Detect the currently set Corp POCs and set the fact "CORP_POCs" to an array of those values. If no POCs are set, set to an empty array.

script_dir=$( cd -- "$( /usr/bin/dirname -- "${BASH_SOURCE[0]}" )" &> /dev/null && pwd )
source "$script_dir/lib/util.sh"

pocs=()
while IFS= read -r key; do
    [ -z "$key" ] && continue
    # Filter macOS-injected metadata: PayloadUUID, plus any underscore-prefixed
    # keys (e.g. _manualProfile on manually-installed profiles).
    [ "$key" = "PayloadUUID" ] && continue
    case "$key" in _*) continue ;; esac
    pocs+=("$key")
done < <( get_mgd_pref_keys com.example.pocs )

set_fact CORP_POCs array string "${pocs[@]}"
