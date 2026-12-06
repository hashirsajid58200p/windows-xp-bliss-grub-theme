#!/usr/bin/env bash
set -euo pipefail

THEME_NAME="WindowsxpBliss"
THEME_DISPLAY="Windows XP Bliss"
SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"

GRUB_ETC_FILE="${GRUB_ETC_FILE:-/etc/default/grub}"
GRUB_DIR_OVERRIDE="${GRUB_DIR_OVERRIDE:-}"
GRUB_SKIP_ROOT="${GRUB_SKIP_ROOT:-0}"
MARKER_CONSOLE_DISABLED="# disabled by grub-theme-installer"
LAST_BACKUP_FILE=""

usage() {
    cat <<EOF
Usage: sudo $0 [OPTIONS]

Install, uninstall, or restore GRUB config for the ${THEME_DISPLAY} GRUB theme.

Options:
  -r, --resolution <RES>   Set resolution non-interactively (1080p, 2k, 4k, auto)
  -u, --uninstall          Uninstall ${THEME_DISPLAY} and clean GRUB config
      --restore [FILE]     Restore GRUB config from FILE (or latest backup)
  -h, --help               Show this help message and exit
EOF
}

require_root() {
    if [[ "$GRUB_SKIP_ROOT" != "1" && "$(id -u)" -ne 0 ]]; then
        echo "Error: Please run as root (e.g. sudo $0)." >&2
        exit 1
    fi
}

detect_grub_dir() {
    if [[ -n "$GRUB_DIR_OVERRIDE" ]]; then
        if [[ ! -d "$GRUB_DIR_OVERRIDE" ]]; then
            echo "Error: GRUB directory not found: $GRUB_DIR_OVERRIDE" >&2
            exit 1
        fi
        echo "$GRUB_DIR_OVERRIDE"
        return
    fi

    if [[ -d /boot/grub2 ]] && command -v grub2-mkconfig >/dev/null 2>&1; then
        echo "/boot/grub2"
    elif [[ -d /boot/grub ]]; then
        echo "/boot/grub"
    elif [[ -d /boot/grub2 ]]; then
        echo "/boot/grub2"
    else
        echo "Error: Neither /boot/grub nor /boot/grub2 was found." >&2
        exit 1
    fi
}

update_grub_config() {
    local grub_dir="$1"
    local efi_cfg

    if command -v update-grub >/dev/null 2>&1; then
        echo "Updating GRUB config via update-grub..."
        update-grub
    elif command -v grub-mkconfig >/dev/null 2>&1; then
        echo "Updating GRUB config via grub-mkconfig..."
        grub-mkconfig -o "${grub_dir}/grub.cfg"
    elif command -v grub2-mkconfig >/dev/null 2>&1; then
        echo "Updating GRUB2 config via grub2-mkconfig..."
        if [[ -z "$GRUB_DIR_OVERRIDE" ]] && [[ -f /etc/fedora-release || -f /etc/redhat-release ]]; then
            for efi_cfg in /boot/efi/EFI/{fedora,redhat,centos,rocky,almalinux}/grub.cfg; do
                if [[ -f "$efi_cfg" ]] && ! grep -q "configfile" "$efi_cfg" 2>/dev/null; then
                    grub2-mkconfig -o "$efi_cfg"
                    return
                fi
            done
            grub2-mkconfig -o "/boot/grub2/grub.cfg"
        else
            grub2-mkconfig -o "${grub_dir}/grub.cfg"
        fi
    else
        echo "Warning: No GRUB config generator found (update-grub, grub-mkconfig, grub2-mkconfig)." >&2
        return 1
    fi
}

backup_grub_config() {
    if [[ ! -f "$GRUB_ETC_FILE" ]]; then
        echo "Error: GRUB config file not found: $GRUB_ETC_FILE" >&2
        exit 1
    fi

    local ts base candidate n
    ts="$(date +%Y%m%d-%H%M%S)"
    base="${GRUB_ETC_FILE}.bak.${ts}"
    candidate="$base"
    n=1
    while [[ -e "$candidate" ]]; do
        candidate="${base}.${n}"
        n=$((n + 1))
    done

    cp -p "$GRUB_ETC_FILE" "$candidate"
    LAST_BACKUP_FILE="$candidate"
    echo "Backup created: $candidate"
}

resolve_gfxmode() {
    local raw="${1:-}"
    local choice="${raw,,}"
    case "$choice" in
        ""|"1"|"1080p"|"fhd"|"1920x1080"|"1920x1080x32")
            echo "1920x1080,auto"
            ;;
        "2"|"2k"|"qhd"|"2560x1440"|"2560x1440x32")
            echo "2560x1440,auto"
            ;;
        "3"|"4k"|"uhd"|"3840x2160"|"3840x2160x32")
            echo "3840x2160,auto"
            ;;
        "4"|"auto")
            echo "auto"
            ;;
        *)
            echo "Error: Invalid resolution '$raw'. Choose 1-4 or 1080p, 2k, 4k, auto." >&2
            exit 1
            ;;
    esac
}

validate_theme_assets() {
    local req
    for req in "$SCRIPT_DIR/theme.txt" "$SCRIPT_DIR/assets/background.jpg" "$SCRIPT_DIR/icons"; do
        if [[ ! -e "$req" ]]; then
            echo "Error: Missing required theme asset: $req" >&2
            exit 1
        fi
    done
}

install_theme() {
    local res_arg="${1:-}"
    local gfxmode grub_dir theme_dir res_choice f

    require_root
    validate_theme_assets

    if [[ -n "$res_arg" ]]; then
        gfxmode="$(resolve_gfxmode "$res_arg")"
    else
        echo "Select display resolution for ${THEME_DISPLAY}:"
        echo "  1) Full HD (1920x1080) [default]"
        echo "  2) 2K / QHD (2560x1440)"
        echo "  3) 4K / UHD (3840x2160)"
        echo "  4) Auto (GRUB auto-detect)"
        read -r -p "Enter choice [1-4]: " res_choice || res_choice=""
        gfxmode="$(resolve_gfxmode "$res_choice")"
    fi

    grub_dir="$(detect_grub_dir)"
    theme_dir="${grub_dir}/themes/${THEME_NAME}"

    echo "Installing '${THEME_DISPLAY}' into ${theme_dir} (${gfxmode})..."
    rm -rf "$theme_dir"
    mkdir -p "$theme_dir"

    cp "$SCRIPT_DIR/theme.txt" "$theme_dir/"
    cp -r "$SCRIPT_DIR/assets" "$theme_dir/"
    cp -r "$SCRIPT_DIR/icons" "$theme_dir/"

    shopt -s nullglob
    for f in "$SCRIPT_DIR"/*.pf2 "$SCRIPT_DIR"/select_*.png "$SCRIPT_DIR"/terminal_box_*.png; do
        cp "$f" "$theme_dir/"
    done
    shopt -u nullglob

    backup_grub_config

    sed -i -E '/^[[:space:]]*GRUB_THEME=/d; /^[[:space:]]*GRUB_GFXMODE=/d' "$GRUB_ETC_FILE"
    sed -i -E "s|^([[:space:]]*GRUB_TERMINAL_OUTPUT=[\"']?console[\"']?)[[:space:]]*$|# \1 ${MARKER_CONSOLE_DISABLED}|" "$GRUB_ETC_FILE"

    if [[ -s "$GRUB_ETC_FILE" ]] && [[ -n "$(tail -c 1 "$GRUB_ETC_FILE")" ]]; then
        printf '\n' >> "$GRUB_ETC_FILE"
    fi
    printf 'GRUB_THEME="%s/theme.txt"\n' "$theme_dir" >> "$GRUB_ETC_FILE"
    printf 'GRUB_GFXMODE="%s"\n' "$gfxmode" >> "$GRUB_ETC_FILE"

    update_grub_config "$grub_dir"

    echo ""
    echo "Installation complete!"
    echo "  Theme dir : ${theme_dir}"
    echo "  GFXMODE   : ${gfxmode}"
    echo "  Backup    : ${LAST_BACKUP_FILE}"
    echo "  Uninstall : sudo $0 --uninstall"
}

uninstall_theme() {
    local grub_dir alt_dir="" dir candidate
    local removed_dir=0 updated_cfg=0

    require_root
    grub_dir="$(detect_grub_dir)"

    if [[ -z "$GRUB_DIR_OVERRIDE" ]]; then
        if [[ "$grub_dir" == "/boot/grub2" ]]; then
            alt_dir="/boot/grub"
        elif [[ "$grub_dir" == "/boot/grub" ]]; then
            alt_dir="/boot/grub2"
        fi
    fi

    for dir in "$grub_dir" "$alt_dir"; do
        [[ -n "$dir" ]] || continue
        candidate="${dir}/themes/${THEME_NAME}"
        if [[ -d "$candidate" ]]; then
            rm -rf "$candidate"
            echo "Removed theme directory: $candidate"
            removed_dir=1
        fi
    done

    if [[ -f "$GRUB_ETC_FILE" ]]; then
        if grep -qE "^[[:space:]]*GRUB_THEME=.*themes/${THEME_NAME}/theme\.txt" "$GRUB_ETC_FILE"; then
            backup_grub_config
            sed -i -E "\|^[[:space:]]*GRUB_THEME=.*themes/${THEME_NAME}/theme\.txt|d" "$GRUB_ETC_FILE"
            sed -i -E "s|^#[[:space:]]?(.*)[[:space:]]+${MARKER_CONSOLE_DISABLED}$|\1|" "$GRUB_ETC_FILE"
            updated_cfg=1
            echo "Removed active GRUB_THEME entry from $GRUB_ETC_FILE"
        elif grep -qE "^[[:space:]]*GRUB_THEME=" "$GRUB_ETC_FILE"; then
            echo "Note: $GRUB_ETC_FILE points to a different GRUB theme; leaving it unchanged."
        fi
    fi

    if [[ "$removed_dir" -eq 0 && "$updated_cfg" -eq 0 ]]; then
        echo "Theme '${THEME_DISPLAY}' is not installed (nothing to remove)."
        exit 0
    fi

    update_grub_config "$grub_dir"

    echo ""
    echo "Uninstall complete for '${THEME_DISPLAY}'."
    echo "Tip: To restore an earlier GRUB config snapshot, run: sudo $0 --restore"
}

restore_grub_config() {
    local backup_file="${1:-}"
    local grub_dir

    require_root

    if [[ -z "$backup_file" ]]; then
        shopt -s nullglob
        local backups=("${GRUB_ETC_FILE}.bak."*)
        shopt -u nullglob
        if [[ "${#backups[@]}" -eq 0 ]]; then
            echo "Error: No backup files found matching ${GRUB_ETC_FILE}.bak.*" >&2
            exit 1
        fi
        local sorted_backups
        mapfile -t sorted_backups < <(ls -1t -- "${backups[@]}")
        backup_file="${sorted_backups[0]}"
    fi

    if [[ ! -f "$backup_file" || ! -r "$backup_file" ]]; then
        echo "Error: Backup file not found or unreadable: $backup_file" >&2
        exit 1
    fi

    grub_dir="$(detect_grub_dir)"
    cp -p "$backup_file" "$GRUB_ETC_FILE"
    echo "Restored $GRUB_ETC_FILE from $backup_file"
    update_grub_config "$grub_dir"
}

main() {
    local action=""
    local resolution_arg=""
    local restore_arg=""

    while [[ $# -gt 0 ]]; do
        case "$1" in
            -r|--resolution)
                if [[ $# -lt 2 || -z "${2:-}" || "$2" == -* ]]; then
                    echo "Error: $1 requires a resolution value (1080p, 2k, 4k, auto)." >&2
                    exit 1
                fi
                resolution_arg="$2"
                shift 2
                ;;
            --resolution=*)
                resolution_arg="${1#*=}"
                if [[ -z "$resolution_arg" ]]; then
                    echo "Error: --resolution requires a value (1080p, 2k, 4k, auto)." >&2
                    exit 1
                fi
                shift
                ;;
            -u|--uninstall)
                if [[ -n "$action" && "$action" != "uninstall" ]]; then
                    echo "Error: Conflicting action flags." >&2
                    exit 1
                fi
                action="uninstall"
                shift
                ;;
            --restore)
                if [[ -n "$action" && "$action" != "restore" ]]; then
                    echo "Error: Conflicting action flags." >&2
                    exit 1
                fi
                action="restore"
                if [[ $# -ge 2 && -n "${2:-}" && "$2" != -* ]]; then
                    restore_arg="$2"
                    shift 2
                else
                    shift
                fi
                ;;
            --restore=*)
                if [[ -n "$action" && "$action" != "restore" ]]; then
                    echo "Error: Conflicting action flags." >&2
                    exit 1
                fi
                action="restore"
                restore_arg="${1#*=}"
                shift
                ;;
            -h|--help)
                usage
                exit 0
                ;;
            *)
                echo "Error: Unknown option '$1'." >&2
                usage >&2
                exit 1
                ;;
        esac
    done

    if [[ -n "$resolution_arg" && -n "$action" ]]; then
        echo "Error: --resolution cannot be combined with --${action}." >&2
        exit 1
    fi

    case "${action:-install}" in
        install)
            install_theme "$resolution_arg"
            ;;
        uninstall)
            uninstall_theme
            ;;
        restore)
            restore_grub_config "$restore_arg"
            ;;
    esac
}

main "$@"
