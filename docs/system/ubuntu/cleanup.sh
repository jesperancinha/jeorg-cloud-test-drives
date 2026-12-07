#!/usr/bin/env bash

set -uo pipefail

# Ubuntu Disk Cleanup Manager
# No sudo required.
# Only predefined directories inside the user's home are considered.

HOME_DIR="${HOME%/}"

declare -a NAMES=()
declare -a PATHS=()
declare -a SIZES=()
declare -a BYTES=()
declare -a SELECTED=()


# Informational scan only. These paths are NEVER cleanup candidates.

show_large_applications() {
    echo
    echo "=========================================================="
    echo "       INFORMATION: APPLICATION DISK USAGE"
    echo "=========================================================="
    echo "The following locations are informational only."
    echo "They will NOT be included in the deletion menu."
    echo

    local -a APP_NAMES=(
        "JetBrains Toolbox / IDE installations"
        "JetBrains application data"
        "Visual Studio Code"
        "Android Studio"
        "Android SDK"
        "Docker user data"
        "Google Chrome"
        "Chromium"
        "Firefox"
        "Kdenlive / KDE application data"
        "Snap applications"
        "Flatpak applications"
    )

    local -a APP_PATHS=(
        "$HOME_DIR/.local/share/JetBrains/Toolbox"
        "$HOME_DIR/.local/share/JetBrains"
        "$HOME_DIR/.vscode"
        "$HOME_DIR/.local/share/Google/AndroidStudio"
        "$HOME_DIR/Android"
        "$HOME_DIR/.local/share/docker"
        "$HOME_DIR/.config/google-chrome"
        "$HOME_DIR/.config/chromium"
        "$HOME_DIR/.mozilla/firefox"
        "$HOME_DIR/.local/share/kdenlive"
        "/var/lib/snapd/snaps"
        "/var/lib/flatpak"
    )

    printf "%-40s %-10s %s\n" "Application" "Size" "Path"
    echo "--------------------------------------------------------------------------------"

    for i in "${!APP_PATHS[@]}"; do
        local path="${APP_PATHS[$i]}"

        if [[ -d "$path" ]]; then
            local size
            size=$(du -sh -- "$path" 2>/dev/null | awk '{print $1}')
            printf "%-40s %-10s %s\n" \
                "${APP_NAMES[$i]}" "${size:-unknown}" "$path"
        fi
    done

    echo
    echo "NOTE: This section is informational only."
    echo "Manage application installations using their respective tools."
    echo "=========================================================="
    echo
}

add_candidate() {
    local name="$1"
    local path="$2"

    # Only existing, real directories inside HOME are accepted.
    [[ -d "$path" && ! -L "$path" ]] || return 0

    case "$path" in
        "$HOME_DIR"/*) ;;
        *)
            echo "Skipping unsafe path: $path" >&2
            return 0
            ;;
    esac

    local size bytes

    size=$(du -sh -- "$path" 2>/dev/null | awk '{print $1}')
    bytes=$(du -sB1 -- "$path" 2>/dev/null | awk '{print $1}')

    [[ "$bytes" =~ ^[0-9]+$ ]] || return 0

    NAMES+=("$name")
    PATHS+=("$path")
    SIZES+=("${size:-unknown}")
    BYTES+=("$bytes")
    SELECTED+=(0)
}

discover_directories() {
    echo "Discovering cleanup candidates..."

    add_candidate "General application caches" \
        "$HOME_DIR/.cache"

    add_candidate "Maven repository" \
        "$HOME_DIR/.m2/repository"

    add_candidate "Gradle caches" \
        "$HOME_DIR/.gradle/caches"

    add_candidate "NPM cache" \
        "$HOME_DIR/.npm/_cacache"

    add_candidate "Yarn cache" \
        "$HOME_DIR/.yarn/cache"

    add_candidate "PNPM store (legacy location)" \
        "$HOME_DIR/.pnpm-store"

    add_candidate "PNPM store (local share)" \
        "$HOME_DIR/.local/share/pnpm/store"

    add_candidate "Cargo registry cache" \
        "$HOME_DIR/.cargo/registry/cache"

    add_candidate "Ivy dependency cache" \
        "$HOME_DIR/.ivy2/cache"

    add_candidate "SBT boot cache" \
        "$HOME_DIR/.sbt/boot"

    add_candidate "User trash files" \
        "$HOME_DIR/.local/share/Trash/files"

    add_candidate "Temporary trash files" \
        "/tmp"

    add_candidate "Kdenlive cache" \
        "$HOME_DIR/.cache/kdenlive"

    add_candidate "Kdenlive thumbnails" \
        "$HOME_DIR/.cache/thumbnails"

    add_candidate "Kdenlive application cache" \
        "$HOME_DIR/.local/share/kdenlive/cache"

    # Python
    add_candidate "Python pip cache" \
        "$HOME_DIR/.cache/pip"

    add_candidate "Python UV cache" \
        "$HOME_DIR/.cache/uv"

    add_candidate "Python Poetry cache" \
        "$HOME_DIR/.cache/pypoetry"

    # Conda
    add_candidate "Conda package cache" \
        "$HOME_DIR/.conda/pkgs"

    # Go
    add_candidate "Go module cache" \
        "$HOME_DIR/go/pkg/mod"

    # Kotlin
    add_candidate "Kotlin compiler cache" \
        "$HOME_DIR/.kotlin"

    # Multimedia
    add_candidate "MLT cache" \
        "$HOME_DIR/.cache/mlt"

    add_candidate "GStreamer cache" \
        "$HOME_DIR/.cache/gstreamer-1.0"

    add_candidate "Fontconfig cache" \
        "$HOME_DIR/.cache/fontconfig"

    # Browser caches (cache only, not profiles)
    add_candidate "Firefox cache" \
        "$HOME_DIR/.cache/mozilla/firefox"

    add_candidate "Chrome cache" \
        "$HOME_DIR/.cache/google-chrome"

    add_candidate "Chromium cache" \
        "$HOME_DIR/.cache/chromium"

    add_candidate "Local CLion2026" \
    "$HOME_DIR/.local/share/JetBrains/CLion2026.3"

    add_candidate "Local DataGrip2026.2" \
    "$HOME_DIR/.local/share/JetBrains/DataGrip2026.2"

    add_candidate "Local DataGrip2026.3" \
    "$HOME_DIR/.local/share/JetBrains/DataGrip2026.3"

    add_candidate "Local GoLand2026.3" \
    "$HOME_DIR/.local/share/JetBrains/GoLand2026.3"

    add_candidate "Local IntelliJIdea2026.3" \
    "$HOME_DIR/.local/share/JetBrains/IntelliJIdea2026.3"

    add_candidate "Local PhpStorm2026.3" \
    "$HOME_DIR/.local/share/JetBrains/PhpStorm2026.3"

    add_candidate "Local PyCharm2026.3" \
    "$HOME_DIR/.local/share/JetBrains/PyCharm2026.3"

    add_candidate "Local Rider2026.3" \
    "$HOME_DIR/.local/share/JetBrains/Rider2026.3"

    add_candidate "Local RubyMine2026.3" \
    "$HOME_DIR/.local/share/JetBrains/RubyMine2026.3"

    add_candidate "Local RustRover2026.3" \
    "$HOME_DIR/.local/share/JetBrains/RustRover2026.3"

    add_candidate "Local WebStorm2026.3" \
    "$HOME_DIR/.local/share/JetBrains/WebStorm2026.3"

  # ------------------------------------------
    # JetBrains IDE caches (one entry per IDE)
    # ------------------------------------------

    for path in "$HOME_DIR"/.cache/JetBrains/*; do
        [[ -d "$path" && ! -L "$path" ]] || continue

        add_candidate "JetBrains: $(basename "$path")" "$path"
    done

    # ------------------------------------------
    # Yarn
    # ------------------------------------------

    add_candidate "Yarn v6 dependency cache" \
        "$HOME_DIR/.cache/yarn/v6"

    # ------------------------------------------
    # Android Studio caches (one per version)
    # ------------------------------------------

    for path in "$HOME_DIR"/.cache/Google/AndroidStudio*; do
        [[ -d "$path" && ! -L "$path" ]] || continue

        add_candidate "Android Studio: $(basename "$path")" "$path"
    done

    # ------------------------------------------
    # Google Chrome
    # ------------------------------------------

    add_candidate "Google Chrome cache" \
        "$HOME_DIR/.cache/google-chrome"

    # ------------------------------------------
    # Cypress (one entry per version)
    # ------------------------------------------

    for path in "$HOME_DIR"/.cache/Cypress/*; do
        [[ -d "$path" && ! -L "$path" ]] || continue

        add_candidate "Cypress: $(basename "$path")" "$path"
    done

    # ------------------------------------------
    # Thumbnails
    # ------------------------------------------

    add_candidate "Desktop thumbnails" \
        "$HOME_DIR/.cache/thumbnails"
}

print_menu() {
    echo "=========================================="
    echo "       UBUNTU DISK CLEANUP MANAGER"
    echo "=========================================="
    echo

    printf "%-4s %-4s %-29s %-10s %s\n" \
        "No." "Sel." "Folder name" "Size" "Path"

    echo "--------------------------------------------------------------------------------"

    for i in "${!PATHS[@]}"; do
        local_mark=" "
        [[ "${SELECTED[$i]}" == "1" ]] && local_mark="X"

        printf "%-4s %-4s %-29s %-10s %s\n" \
            "$((i + 1))" \
            "[$local_mark]" \
            "${NAMES[$i]}" \
            "${SIZES[$i]}" \
            "${PATHS[$i]}"
    done

    echo
    echo "--------------------------------------------------------------------------------"
    echo "Enter folder numbers to toggle selection (e.g. 1 3 5)."
    echo "You can also use comma-separated numbers: 1,3,5"
    echo
    echo "D = Review selected folders"
    echo "Q = Quit without deleting anything"
    echo
}

review_selection() {
    local total_bytes=0
    local count=0

    echo
    echo "=========================================="
    echo "           DELETION SUMMARY"
    echo "=========================================="

    for i in "${!PATHS[@]}"; do
        if [[ "${SELECTED[$i]}" == "1" ]]; then
            ((count += 1))
            total_bytes=$((total_bytes + BYTES[$i]))

            echo
            echo "Folder: ${NAMES[$i]}"
            echo "Path:   ${PATHS[$i]}"
            echo "Size:   ${SIZES[$i]}"
        fi
    done

    echo
    echo "=========================================="
    echo "Selected folders: $count"
    echo "Total space: $(numfmt --to=iec-i --suffix=B "$total_bytes")"
    echo "=========================================="
    echo

    if [[ "$count" -eq 0 ]]; then
        echo "Nothing selected. Exiting."
        exit 0
    fi

    echo "WARNING: The selected directories will be permanently deleted."
    echo
    read -r -p 'Type exactly "Yes" to confirm deletion: ' approval

    if [[ "$approval" != "Yes" ]]; then
        echo
        echo "Deletion cancelled. Nothing was deleted."
        exit 0
    fi

    echo
    echo "Starting cleanup..."
    echo

    local deleted_bytes=0
    local deleted_count=0
    local failed_count=0

    for i in "${!PATHS[@]}"; do
        [[ "${SELECTED[$i]}" == "1" ]] || continue

        local path="${PATHS[$i]}"

        # Revalidate the path immediately before deletion.
        if [[ ! -d "$path" || -L "$path" ]] ||
           [[ "$path" != "$HOME_DIR/"* ]]; then
            echo "SKIPPED: $path (path validation failed)"
            ((failed_count += 1))
            continue
        fi

        echo "Deleting: ${NAMES[$i]} (${SIZES[$i]})"

        if rm -rf -- "$path"; then
            ((deleted_count += 1))
            deleted_bytes=$((deleted_bytes + BYTES[$i]))
            echo "  Successfully deleted."
        else
            ((failed_count += 1))
            echo "  ERROR: Could not completely delete directory."
        fi
    done

    echo
    echo "=========================================="
    echo "             CLEANUP REPORT"
    echo "=========================================="
    echo "Successfully deleted: $deleted_count folders"
    echo "Failed/skipped:       $failed_count folders"
    echo "Space accounted for:  $(numfmt --to=iec-i --suffix=B "$deleted_bytes")"
    echo "=========================================="
    echo
    echo "Cleanup completed."
}

main() {
    discover_directories

    show_large_applications

    if [[ "${#PATHS[@]}" -eq 0 ]]; then
        echo "No cleanup candidates found."
        exit 0
    fi

    while true; do
        print_menu

        read -r -p "Your selection: " input || exit 0

        # Empty selection means exit.
        [[ -n "$input" ]] || exit 0

        case "${input,,}" in
            q)
                echo "Exiting. Nothing was deleted."
                exit 0
                ;;
            d)
                review_selection
                exit 0
                ;;
        esac

        # Accept both comma-separated and space-separated numbers.
        input="${input//,/ }"

        read -r -a choices <<< "$input"

        valid_input=true

        for choice in "${choices[@]}"; do
            if [[ ! "$choice" =~ ^[0-9]+$ ]] ||
               (( choice < 1 || choice > ${#PATHS[@]} )); then
                echo "Invalid option: $choice"
                valid_input=false
                break
            fi
        done

        if [[ "$valid_input" == false ]]; then
            read -r -p "Press Enter to continue..."
            continue
        fi

        # Toggle selections.
        for choice in "${choices[@]}"; do
            index=$((choice - 1))

            if [[ "${SELECTED[$index]}" == "1" ]]; then
                SELECTED[$index]=0
            else
                SELECTED[$index]=1
            fi
        done
    done
}

main "$@"

