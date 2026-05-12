#!/bin/bash
# Path to store the timestamp of the last press
LAST_PRESS_FILE="/tmp/hypr_cs2_last_press"

# Get window info
WINDOW_DATA=$(hyprctl activewindow)
CLASS=$(echo "$WINDOW_DATA" | grep "class:" | awk '{print $2}')
FS_STATUS=$(echo "$WINDOW_DATA" | grep "fullscreen:" | awk '{print $2}')

if [ "$CLASS" == "cs2" ]; then
    NOW=$(date +%s%3N) # Current time in milliseconds
    
    # Read last press time, default to 0 if file doesn't exist
    LAST_PRESS=$(cat "$LAST_PRESS_FILE" 2>/dev/null || echo 0)
    DIFF=$((NOW - LAST_PRESS))
    
    # Update the file for the next press
    echo "$NOW" > "$LAST_PRESS_FILE"

    if [ "$DIFF" -lt 1000 ]; then
        # Double-tap detected (under 1000ms): Toggle as normal
        hyprctl dispatch fullscreen 1
    else
        # Single tap: Force fullscreen ONLY if not already there
        if [ "$FS_STATUS" -eq 0 ]; then
            hyprctl dispatch fullscreen 0
        fi
    fi
else
    # Non-CS2 windows: Standard toggle
    hyprctl dispatch fullscreen 1
fi
