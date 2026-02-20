#!/bin/bash
#
# CacheSense - macOS Cache Cleaner
# https://github.com/yourname/cachesense
#
# Usage:
#   cachesense scan          - Scan all caches
#   cachesense scan --dev    - Scan developer caches only
#   cachesense clean --safe  - Clean SAFE level caches
#   cachesense clean --deep  - Clean SAFE + MODERATE caches
#   cachesense clean --dry   - Dry run (show what would be deleted)
#

set -euo pipefail

VERSION="0.1.0"
SCRIPT_NAME="cachesense"

# Colors
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[0;33m'
BLUE='\033[0;34m'
CYAN='\033[0;36m'
BOLD='\033[1m'
NC='\033[0m' # No Color

# Safety levels
LEVEL_SAFE="SAFE"
LEVEL_MODERATE="MODERATE"
LEVEL_CAUTION="CAUTION"

# Cache definitions: "LEVEL:ID:PATH:DESCRIPTION"
CACHE_TARGETS=(
    # SAFE - Always safe to delete
    "${LEVEL_SAFE}:xcode:${HOME}/Library/Developer/Xcode/DerivedData:Xcode Build Cache"
    "${LEVEL_SAFE}:xcode_archives:${HOME}/Library/Developer/Xcode/Archives:Xcode Archives"
    "${LEVEL_SAFE}:npm:${HOME}/.npm:npm Package Cache"
    "${LEVEL_SAFE}:pnpm:${HOME}/Library/pnpm:pnpm Package Cache"
    "${LEVEL_SAFE}:yarn:${HOME}/Library/Caches/Yarn:Yarn Package Cache"
    "${LEVEL_SAFE}:homebrew:${HOME}/Library/Caches/Homebrew:Homebrew Download Cache"
    "${LEVEL_SAFE}:cocoapods:${HOME}/Library/Caches/CocoaPods:CocoaPods Cache"
    "${LEVEL_SAFE}:gradle:${HOME}/.gradle/caches:Gradle Build Cache"
    "${LEVEL_SAFE}:pip:${HOME}/Library/Caches/pip:pip Package Cache"
    "${LEVEL_SAFE}:cargo:${HOME}/.cargo/registry/cache:Cargo Registry Cache"
    "${LEVEL_SAFE}:go:${HOME}/Library/Caches/go-build:Go Build Cache"
    "${LEVEL_SAFE}:adobe:${HOME}/Library/Caches/Adobe:Adobe Cache"
    "${LEVEL_SAFE}:shipit:${HOME}/Library/Caches/*.ShipIt:Electron Update Cache"

    # MODERATE - Safe but may require app restart
    "${LEVEL_MODERATE}:vscode:${HOME}/Library/Application Support/Code/Cache:VS Code Cache"
    "${LEVEL_MODERATE}:vscode_cacheddata:${HOME}/Library/Application Support/Code/CachedData:VS Code Cached Data"
    "${LEVEL_MODERATE}:chrome:${HOME}/Library/Caches/Google/Chrome:Chrome Browser Cache"
    "${LEVEL_MODERATE}:safari:${HOME}/Library/Caches/com.apple.Safari:Safari Browser Cache"
    "${LEVEL_MODERATE}:firefox:${HOME}/Library/Caches/Firefox:Firefox Browser Cache"
    "${LEVEL_MODERATE}:spotify:${HOME}/Library/Caches/com.spotify.client:Spotify Cache"
    "${LEVEL_MODERATE}:slack:${HOME}/Library/Caches/com.tinyspeck.slackmacgap:Slack Cache"
    "${LEVEL_MODERATE}:discord:${HOME}/Library/Caches/com.hnc.Discord:Discord Cache"
    "${LEVEL_MODERATE}:logs:${HOME}/Library/Logs:Application Logs"

    # CAUTION - May affect functionality
    "${LEVEL_CAUTION}:ios_simulator:${HOME}/Library/Developer/CoreSimulator/Caches:iOS Simulator Cache"
    "${LEVEL_CAUTION}:cloudkit:${HOME}/Library/Caches/CloudKit:iCloud Sync Cache"
)

# Developer-only cache IDs
DEV_CACHES="xcode xcode_archives npm pnpm yarn homebrew cocoapods gradle pip cargo go vscode vscode_cacheddata ios_simulator"

# ============================================================
# Utility Functions
# ============================================================

print_header() {
    echo ""
    echo -e "${BOLD}${CYAN}╔═══════════════════════════════════════════════════════════╗${NC}"
    echo -e "${BOLD}${CYAN}║${NC}  ${BOLD}CacheSense${NC} v${VERSION} - macOS Cache Cleaner               ${BOLD}${CYAN}║${NC}"
    echo -e "${BOLD}${CYAN}╚═══════════════════════════════════════════════════════════╝${NC}"
    echo ""
}

print_usage() {
    echo -e "${BOLD}Usage:${NC}"
    echo "  $SCRIPT_NAME scan [--dev]           Scan caches and show sizes"
    echo "  $SCRIPT_NAME clean [OPTIONS]        Clean caches"
    echo "  $SCRIPT_NAME list                   List all cache targets"
    echo "  $SCRIPT_NAME version                Show version"
    echo ""
    echo -e "${BOLD}Clean Options:${NC}"
    echo "  --safe       Only clean SAFE level caches (default)"
    echo "  --deep       Clean SAFE + MODERATE caches"
    echo "  --dev        Only developer-related caches"
    echo "  --dry        Dry run - show what would be deleted"
    echo "  --yes, -y    Skip confirmation prompt"
    echo ""
    echo -e "${BOLD}Examples:${NC}"
    echo "  $SCRIPT_NAME scan"
    echo "  $SCRIPT_NAME scan --dev"
    echo "  $SCRIPT_NAME clean --safe --dry"
    echo "  $SCRIPT_NAME clean --deep -y"
}

format_size() {
    local bytes=$1
    if [[ $bytes -ge 1073741824 ]]; then
        echo "$(echo "scale=2; $bytes / 1073741824" | bc) GB"
    elif [[ $bytes -ge 1048576 ]]; then
        echo "$(echo "scale=1; $bytes / 1048576" | bc) MB"
    elif [[ $bytes -ge 1024 ]]; then
        echo "$(echo "scale=0; $bytes / 1024" | bc) KB"
    else
        echo "$bytes B"
    fi
}

get_dir_size() {
    local path="$1"
    local expanded_path

    # Handle glob patterns
    if [[ "$path" == *"*"* ]]; then
        local total=0
        for dir in $path; do
            if [[ -d "$dir" ]]; then
                local size
                size=$(du -sk "$dir" 2>/dev/null | cut -f1 || echo "0")
                total=$((total + size * 1024))
            fi
        done
        echo $total
    elif [[ -d "$path" ]]; then
        local size
        size=$(du -sk "$path" 2>/dev/null | cut -f1 || echo "0")
        echo $((size * 1024))
    else
        echo "0"
    fi
}

get_level_color() {
    local level=$1
    case $level in
        "$LEVEL_SAFE") echo "${GREEN}" ;;
        "$LEVEL_MODERATE") echo "${YELLOW}" ;;
        "$LEVEL_CAUTION") echo "${RED}" ;;
        *) echo "${NC}" ;;
    esac
}

is_dev_cache() {
    local id=$1
    [[ " $DEV_CACHES " == *" $id "* ]]
}

# ============================================================
# Commands
# ============================================================

cmd_scan() {
    local dev_only=false

    for arg in "$@"; do
        case $arg in
            --dev) dev_only=true ;;
        esac
    done

    print_header

    if $dev_only; then
        echo -e "${BOLD}Scanning developer caches...${NC}"
    else
        echo -e "${BOLD}Scanning all caches...${NC}"
    fi
    echo ""

    local total_size=0
    local safe_size=0
    local moderate_size=0
    local caution_size=0

    printf "${BOLD}%-12s %-35s %12s${NC}\n" "LEVEL" "CACHE" "SIZE"
    printf "%-12s %-35s %12s\n" "------------" "-----------------------------------" "------------"

    for target in "${CACHE_TARGETS[@]}"; do
        IFS=':' read -r level id path desc <<< "$target"

        # Skip non-dev caches if --dev flag is set
        if $dev_only && ! is_dev_cache "$id"; then
            continue
        fi

        local size
        size=$(get_dir_size "$path")

        if [[ $size -gt 0 ]]; then
            local color
            color=$(get_level_color "$level")
            local formatted_size
            formatted_size=$(format_size "$size")

            printf "${color}%-12s${NC} %-35s %12s\n" "[$level]" "$desc" "$formatted_size"

            total_size=$((total_size + size))
            case $level in
                "$LEVEL_SAFE") safe_size=$((safe_size + size)) ;;
                "$LEVEL_MODERATE") moderate_size=$((moderate_size + size)) ;;
                "$LEVEL_CAUTION") caution_size=$((caution_size + size)) ;;
            esac
        fi
    done

    echo ""
    printf "%-12s %-35s %12s\n" "------------" "-----------------------------------" "------------"
    echo ""
    echo -e "${BOLD}Summary:${NC}"
    echo -e "  ${GREEN}SAFE${NC}     : $(format_size $safe_size)"
    echo -e "  ${YELLOW}MODERATE${NC} : $(format_size $moderate_size)"
    echo -e "  ${RED}CAUTION${NC}  : $(format_size $caution_size)"
    echo ""
    echo -e "  ${BOLD}TOTAL${NC}    : $(format_size $total_size)"
    echo ""

    echo -e "${CYAN}Tip:${NC} Run '${SCRIPT_NAME} clean --safe --dry' to preview safe cleanup"
}

cmd_clean() {
    local level_filter="$LEVEL_SAFE"
    local dev_only=false
    local dry_run=false
    local skip_confirm=false

    for arg in "$@"; do
        case $arg in
            --safe) level_filter="$LEVEL_SAFE" ;;
            --deep) level_filter="$LEVEL_MODERATE" ;;
            --dev) dev_only=true ;;
            --dry) dry_run=true ;;
            --yes|-y) skip_confirm=true ;;
        esac
    done

    print_header

    if $dry_run; then
        echo -e "${YELLOW}[DRY RUN]${NC} No files will be deleted"
        echo ""
    fi

    # Collect targets to clean
    local targets_to_clean=()
    local total_size=0

    for target in "${CACHE_TARGETS[@]}"; do
        IFS=':' read -r level id path desc <<< "$target"

        # Filter by level
        if [[ "$level_filter" == "$LEVEL_SAFE" && "$level" != "$LEVEL_SAFE" ]]; then
            continue
        fi
        if [[ "$level_filter" == "$LEVEL_MODERATE" && "$level" == "$LEVEL_CAUTION" ]]; then
            continue
        fi

        # Filter by dev
        if $dev_only && ! is_dev_cache "$id"; then
            continue
        fi

        local size
        size=$(get_dir_size "$path")

        if [[ $size -gt 0 ]]; then
            targets_to_clean+=("$target")
            total_size=$((total_size + size))
        fi
    done

    if [[ ${#targets_to_clean[@]} -eq 0 ]]; then
        echo "No caches found to clean."
        exit 0
    fi

    # Show what will be cleaned
    echo -e "${BOLD}The following caches will be cleaned:${NC}"
    echo ""

    for target in "${targets_to_clean[@]}"; do
        IFS=':' read -r level id path desc <<< "$target"
        local size
        size=$(get_dir_size "$path")
        local color
        color=$(get_level_color "$level")
        local formatted_size
        formatted_size=$(format_size "$size")

        echo -e "  ${color}[$level]${NC} $desc (${formatted_size})"
    done

    echo ""
    echo -e "${BOLD}Total space to free: $(format_size $total_size)${NC}"
    echo ""

    # Confirm
    if ! $skip_confirm && ! $dry_run; then
        read -p "Proceed with cleanup? [y/N] " -n 1 -r
        echo
        if [[ ! $REPLY =~ ^[Yy]$ ]]; then
            echo "Cancelled."
            exit 0
        fi
    fi

    if $dry_run; then
        echo -e "${GREEN}Dry run complete.${NC} Run without --dry to actually clean."
        exit 0
    fi

    # Perform cleanup
    echo ""
    echo -e "${BOLD}Cleaning...${NC}"

    local cleaned_size=0

    for target in "${targets_to_clean[@]}"; do
        IFS=':' read -r level id path desc <<< "$target"
        local size
        size=$(get_dir_size "$path")

        echo -n "  Cleaning $desc... "

        # Handle glob patterns
        if [[ "$path" == *"*"* ]]; then
            for dir in $path; do
                if [[ -d "$dir" ]]; then
                    rm -rf "$dir" 2>/dev/null || true
                fi
            done
        elif [[ -d "$path" ]]; then
            rm -rf "$path" 2>/dev/null || true
        fi

        echo -e "${GREEN}done${NC} ($(format_size $size))"
        cleaned_size=$((cleaned_size + size))
    done

    echo ""
    echo -e "${GREEN}${BOLD}Cleanup complete!${NC} Freed $(format_size $cleaned_size)"
}

cmd_list() {
    print_header
    echo -e "${BOLD}Available cache targets:${NC}"
    echo ""

    printf "${BOLD}%-12s %-15s %-40s${NC}\n" "LEVEL" "ID" "DESCRIPTION"
    printf "%-12s %-15s %-40s\n" "------------" "---------------" "----------------------------------------"

    for target in "${CACHE_TARGETS[@]}"; do
        IFS=':' read -r level id path desc <<< "$target"
        local color
        color=$(get_level_color "$level")
        printf "${color}%-12s${NC} %-15s %-40s\n" "[$level]" "$id" "$desc"
    done

    echo ""
    echo -e "${BOLD}Safety Levels:${NC}"
    echo -e "  ${GREEN}SAFE${NC}     - Always safe to delete, regenerated automatically"
    echo -e "  ${YELLOW}MODERATE${NC} - Safe, but may require app restart"
    echo -e "  ${RED}CAUTION${NC}  - May affect functionality, use with care"
}

cmd_version() {
    echo "CacheSense v${VERSION}"
}

# ============================================================
# Main
# ============================================================

main() {
    local cmd="${1:-}"
    shift || true

    case "$cmd" in
        scan)
            cmd_scan "$@"
            ;;
        clean)
            cmd_clean "$@"
            ;;
        list)
            cmd_list
            ;;
        version|--version|-v)
            cmd_version
            ;;
        help|--help|-h|"")
            print_header
            print_usage
            ;;
        *)
            echo "Unknown command: $cmd"
            echo "Run '$SCRIPT_NAME help' for usage"
            exit 1
            ;;
    esac
}

main "$@"
