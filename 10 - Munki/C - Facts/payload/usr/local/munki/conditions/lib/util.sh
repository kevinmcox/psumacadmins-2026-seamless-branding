# Munki facts helper library.
#
# SOURCE: https://github.com/MagerValp/bash-facts/blob/master/conditions/lib/util.sh


get_mgd_pref() {
    local domain="$1"
    local key="$2"

    /usr/bin/osascript -l JavaScript -e "ObjC.import('Foundation'); ObjC.unwrap($.NSUserDefaults.alloc.initWithSuiteName('$domain').objectForKey('$key'))"
}


get_munki_dir() {
    local munki_dir=$( get_mgd_pref ManagedInstalls ManagedInstallDir )
    if [[ -z "$munki_dir" ]]; then
        echo "/Library/Managed Installs"
    else
        echo "$munki_dir"
    fi
}


plistbuddy_write() {
    local plist="$1"
    local key="$2"
    local type="$3"
    local value="$4"

    if [[ "$type" == "string" ]]; then
        value="\"$value\""
    fi
    /usr/libexec/PlistBuddy -c "Delete :$key" "$plist" 2>/dev/null
    /usr/libexec/PlistBuddy -c "Add :$key $type $value" "$plist"
}


plistbuddy_write_array() {
    local plist="$1"
    local key="$2"
    local item_type="$3"

    /usr/libexec/PlistBuddy -c "Delete :$key" "$plist" 2>/dev/null
    /usr/libexec/PlistBuddy -c "Add :$key array" "$plist"
    shift 3
    local values=("$@")
    for (( i=0; i < $#; i++ )); do
        if [[ "$item_type" == "string" ]]; then
            value="\"${values[$i]}\""
        else
            value="${values[$i]}"
        fi
        /usr/libexec/PlistBuddy -c "Add :${key}:$i $item_type $value" "$plist"
    done
}


set_fact() {
    # Usage:
    # set_fact KEY (string|integer|real|bool) VALUE
    # set_fact KEY array (string|integer|real|bool) VALUE VALUE ...
    local key="$1"
    local value_or_type="$2"

    local ci_plist="$( get_munki_dir )/ConditionalItems.plist"
    # For testing:
    #local script_dir=$( cd -- "$( dirname -- "${BASH_SOURCE[0]}" )" &> /dev/null && pwd )
    #local ci_plist="$script_dir/../../ConditionalItems.plist"
    #echo "👹 Writing to $( realpath "$ci_plist" )"

    case "$value_or_type" in
    string|integer|real|bool)
        local type="$value_or_type"
        local value="$3"
        plistbuddy_write "$ci_plist" "$key" "$type" "$value"
        ;;
    array)
        local type="array"
        local item_type="$3"
        shift 3
        plistbuddy_write_array "$ci_plist" "$key" "$item_type" "$@"
        ;;
    dict|date|data)
        echo "🛑 $value_or_type is unsupported"
        ;;
    *)
        local type="string"
        local value="$value_or_type"
        if [[ -n "$3" ]]; then
            echo "⚠️ Superfluous string argument"
        fi
        plistbuddy_write "$ci_plist" "$key" "$type" "$value"
        ;;
    esac
}


is_virtual() {
    if [[ $( macos_major ) -ge 11 ]]; then
        if [[ $( /usr/sbin/sysctl -n kern.hv_vmm_present ) -eq 0 ]]; then
            return 1
        else
            return 0
        fi
    else
        if /usr/sbin/sysctl -n machdep.cpu.features | /usr/bin/grep -q '\bVMM\b'; then
            return 1
        else
            return 0
        fi
    fi
}


ioreg_platform() {
    /usr/sbin/ioreg -rd1 -c IOPlatformExpertDevice | /usr/bin/grep "\"$1\"" | /usr/bin/cut -d\" -f4
}


mac_model() {
    ioreg_platform "model"
}


board_id() {
    ioreg_platform "board-id"
}


hw_target() {
    /usr/sbin/sysctl -n hw.target
}


macos_major() {
    /usr/bin/sw_vers -productVersion | /usr/bin/cut -d. -f1
}


get_mgd_pref_keys() {
    # Returns the top-level keys present in a managed-preferences domain, one per line.
    # Goes through NSUserDefaults (cfprefsd) — same API path as get_mgd_pref — by taking
    # the suite's dictionaryRepresentation and subtracting standardUserDefaults' keys to
    # isolate the suite-specific entries. Empty output if the domain isn't managed.
    #
    # Includes PayloadUUID (auto-injected by macOS); callers should filter as needed.
    #
    # Edge case: a managed-pref key that happens to share a name with an Apple
    # standard-defaults key (e.g. "Country") would be filtered out by the subtraction.
    # For Corp-namespaced keys (CORP_*, POC names, etc.) the collision risk is nil.
    local domain="$1"

    /usr/bin/osascript -l JavaScript -e "ObjC.import('Foundation'); const s = $.NSUserDefaults.alloc.initWithSuiteName('$domain'); const sk = Object.keys(ObjC.deepUnwrap(s.dictionaryRepresentation) || {}); const stk = new Set(Object.keys(ObjC.deepUnwrap($.NSUserDefaults.standardUserDefaults.dictionaryRepresentation) || {})); sk.filter(k => !stk.has(k)).join('\n')"
}
