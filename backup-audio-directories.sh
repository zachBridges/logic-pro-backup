#!/bin/bash
set -eou pipefail

copy_with_progress() {
    if [[ $# -ne 2 ]]; then
        echo "💥 Error: copy_with_progress requires exactly 2 arguments." >&2
        echo "Usage: copy_with_progress <source> <destination>" >&2
        exit 1
    fi

    if ! rsync --info=progress2 --version >/dev/null 2>&1; then
        echo "Error: Your version of rsync does not support --info=progress2." >&2
        echo "Install rsync 3.x or newer (e.g., via Homebrew)." >&2
        exit 1
    fi

    local source="$1"
    local destination="$2"

    rsync -ah --info=progress2 "$source" "$destination"
}

SECONDS=0
EXTERNAL_HARD_DRIVE_NAME="breezy"
DESTINATION_PARENT_FOLDER_NAME="m4-macbook-backups"

DEBUG_MODE=0
if [ $DEBUG_MODE -gt 0 ]; then
    TODAYS_DATE="2006-06-01"
else
    TODAYS_DATE=$(date +"%Y-%m-%d")
fi
DESTINATION_FOLDER_NAME="/Volumes/$EXTERNAL_HARD_DRIVE_NAME/$DESTINATION_PARENT_FOLDER_NAME/$TODAYS_DATE-temp"

# Jidoka steps
# Check the destination drive is available: /Volumes/breezy/
if [ ! -d "/Volumes/$EXTERNAL_HARD_DRIVE_NAME" ]; then
    echo "💥 External disc, $EXTERNAL_HARD_DRIVE_NAME, not found"
    exit 1
fi

# Check the target directory exists: /Volumes/breezy/m1-macbook-backups/
if [ ! -d "/Volumes/$EXTERNAL_HARD_DRIVE_NAME/$DESTINATION_PARENT_FOLDER_NAME" ]; then
    echo "💥 Parent directory for backups not found, $DESTINATION_PARENT_FOLDER_NAME, not found"
    exit 1
fi

command -v pgrep >/dev/null

# If Logic Pro X already running, throw error. E.g., don't try and read/write files are in-use.
# If pgrep exits 0, one or more processes were found.
# We use pgrep -x for a specific process name match. Logic runs LogicProThumbnailExtension
# which gets picked up unless we use -x
if [ -n "$(pgrep -x Logic)" ]; then
    echo "💥 Logic Pro is currently running. Files will not be backed up."
    exit 1
fi

# make a new folder with today's date formatted 2024-08-30
mkdir "$DESTINATION_FOLDER_NAME"
echo "New backup folder created"
echo "Files will be written to $DESTINATION_FOLDER_NAME"
echo "Copying all known critical Logic Pro configuration files"
copy_with_progress "$HOME/Music/Audio Music Apps/" "$DESTINATION_FOLDER_NAME/Audio Music Apps"
echo "Finished backing up configuration"
Echo "Copying the entire ~/Music/Logic/ directory - which includes all Logic Pro projects"
copy_with_progress "$HOME/Music/Logic" "$DESTINATION_FOLDER_NAME"
echo "Finished backing up projects"
echo
echo "✨ Backup complete 💪🏽 "
printf 'Completed in %02d:%02d:%02d (HH:MM:SS)\n' \
    $((SECONDS/3600)) \
    $(((SECONDS%3600)/60)) \
    $((SECONDS%60))

