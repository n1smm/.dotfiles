#!/bin/bash

# SOURCE: what you want to back up
SOURCE="/"

# DESTINATION: your USB mount point
DEST="/media/thiew/laptop/last_backup"

# What to exclude (system dirs that shouldn't be copied)
EXCLUDES="
--exclude=/dev/*
--exclude=/proc/*
--exclude=/sys/*
--exclude=/tmp/*
--exclude=/run/*
--exclude=/mnt/*
--exclude=/lost+found
--exclude=/var/cache/*
--exclude=/var/tmp/*
--exclude=/home/thiew/.cache/*
--exclude=/home/thiew/snap/*
--exclude=/home/thiew/npm/*
--exclude=/home/thiew/.android/*
--exclude=/home/thiew/.platformio/*
--exclude=/home/thiew/.var/*
--exclude=/home/thiew/.copilot/*
--exclude=/home/thiew/.steam/*
--exclude=/home/thiew/.wine/*
--exclude=/home/thiew/.gradle/*
--exclude=/home/thiew/.arduino15/*
--exclude=/media/*
"

# Run rsync with progress display
rsync -ah --info=progress2 --delete $EXCLUDES "$SOURCE" "$DEST" 2> /home/thiew/.log/backup-errors.log

