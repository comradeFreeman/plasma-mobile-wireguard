#!/bin/bash
# Capture the dialog language before setting the locale for command output.
FULL_LOCALE=${LC_ALL:-${LC_MESSAGES:-${LANG:-C}}}
FULL_LOCALE=${FULL_LOCALE%%[.@]*}
[[ $FULL_LOCALE =~ ^[a-zA-Z0-9_]+$ ]] || FULL_LOCALE=en
SHORT_LOCALE=${FULL_LOCALE%%_*}

export LANG=C.UTF-8
export LC_ALL=C.UTF-8
export QT_SCALE_FACTOR=1.25

SCRIPT_DIR=$(dirname "$(readlink -f "$0")")
TRANSLATIONS="$(dirname "$SCRIPT_DIR")/translations"
source "$TRANSLATIONS/en.sh"
if [[ -f "$TRANSLATIONS/${FULL_LOCALE}.sh" ]]; then
    source "$TRANSLATIONS/${FULL_LOCALE}.sh"
elif [[ -f "$TRANSLATIONS/${SHORT_LOCALE}.sh" ]]; then
    source "$TRANSLATIONS/${SHORT_LOCALE}.sh"
fi

active_wg=($(nmcli -t -f NAME,TYPE connection show --active | grep ':wireguard$' | cut -d: -f1))

if [[ ${#active_wg[@]} -gt 0 ]]; then
  for profile in "${active_wg[@]}"; do
    nmcli connection down "$profile"
  done
  sleep 3 && kdialog --passivepopup "$M_DEACTIVATED" 5
  exit 0
fi

wg_profiles=($(nmcli -t -f NAME,TYPE connection show | grep ':wireguard$' | cut -d: -f1))
if [[ ${#wg_profiles[@]} -eq 1 ]]; then
  VPN_ID="${wg_profiles[0]}"
elif [[ ${#wg_profiles[@]} -gt 1 ]]; then
  menu=()
  for profile in "${wg_profiles[@]}"; do
    menu+=("$profile" "$profile")
  done
  VPN_ID=$(kdialog --menu "$M_SELECT_ACTIVATE" "${menu[@]}")
  [[ -z "$VPN_ID" ]] && exit 0
fi

if [[ -n "$VPN_ID" ]]; then
  nmcli connection up "$VPN_ID"
  exit 0
fi


FILE=$(kdialog --getopenfilename "$HOME" "*.conf" --title "$M_CHOOSE_IMPORT")

if [[ -n "$FILE" && -f "$FILE" ]]; then
    new_name="/tmp/$(basename "$FILE" | tr ' -' '__')"
    cp "$FILE" "$new_name"
    if result=$(nmcli connection import type wireguard file "$new_name" 2>&1); then
        PROFILE_NAME=$(basename "$new_name" .conf)
        nmcli connection modify "$PROFILE_NAME" \
            ipv4.gateway "" \
            ipv6.addresses "" \
            ipv6.method disabled \
            wireguard.fwmark 51820 \
            ipv4.dns-priority -50

        nmcli connection down "$PROFILE_NAME" 2>/dev/null
        nmcli connection up "$PROFILE_NAME"
        printf -v POPUP_MSG "$M_IMPORTED" "$(basename "$FILE")"
        sleep 3 && kdialog --passivepopup "$POPUP_MSG" 5
    else
        printf -v ERR_MSG "$M_IMPORT_FAIL" "$result"
        kdialog --error "$ERR_MSG"
    fi
else
  if kdialog --yesno "$M_NO_PROFILES_TEXT" --yes-label "$M_BTN_OPEN_NET" --no-label "$M_BTN_EXIT" --title "$M_NO_PROFILES_TITLE"; then
    kcmshell6 networkmanagement
  fi
fi
