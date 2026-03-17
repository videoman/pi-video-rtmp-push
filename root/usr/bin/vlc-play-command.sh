#!/bin/bash

# Default values
name=""
app="live"
verbose=false
delay=0

# change to headphones to output on headphone jack. 
audio_output="hdmi"
#audio_output="headphones"

audio_device="sysdefault:CARD=vc4hdmi0"
headphone_device="sysdefault:CARD=Headphones"

#display="HDMI-A-2" is port 2 on the RPI 4
display="HDMI-A-1"

rtmp_server="rtmp://127.0.0.1:1935"
fullscreen=true
no_title=true

# Function to display usage information
usage() {
    echo "Usage: $0 [options]"
    echo "Options:"
    echo "  -n, --name NAME            Specify stream name (required)"
    echo "  -a, --app APP              Specify RTMP app name (default: live)"
    echo "  -v, --verbose              Enable verbose output"
    echo "  -d, --delay SECONDS        Delay before starting stream (default: 0)"
    echo "  --audio OUTPUT             Select audio output: 'hdmi', 'headphones', or 'custom' (default: hdmi)"
    echo "  --audio-device DEVICE      Specify custom ALSA audio device (when using --audio custom)"
    echo "  --display DISPLAY          Specify DRM display (default: HDMI-A-1, options: HDMI-A-1, HDMI-A-2)"
    echo "  -s, --server URL           RTMP server URL (default: rtmp://127.0.0.1:1935)"
    echo "  --no-fullscreen            Disable fullscreen mode"
    echo "  --show-title               Show video title"
    echo "  -h, --help                 Display this help message"
    exit 1
}

# Parse command line arguments
while [[ $# -gt 0 ]]; do
    case $1 in
        -n|--name)
            name="$2"
            shift 2
            ;;
        -a|--app)
            app="$2"
            shift 2
            ;;
        -v|--verbose)
            verbose=true
            shift
            ;;
        -d|--delay)
            delay="$2"
            shift 2
            ;;
        --audio)
            audio_output="$2"
            shift 2
            ;;
        --audio-device)
            audio_device="$2"
            shift 2
            ;;
        --display)
            display="$2"
            shift 2
            ;;
        -s|--server)
            rtmp_server="$2"
            shift 2
            ;;
        --no-fullscreen)
            fullscreen=false
            shift
            ;;
        --show-title)
            no_title=false
            shift
            ;;
        -h|--help)
            usage
            ;;
        *)
            echo "Error: Unknown option $1"
            usage
            ;;
    esac
done

# Check if name is provided
if [ -z "$name" ]; then
    echo "Error: Stream name is required. Use -n or --name to specify a name."
    usage
fi

# Set the appropriate audio device based on selection
case "$audio_output" in
    hdmi)
        # Adjust HDMI audio device based on selected display
        if [ "$display" = "HDMI-A-2" ]; then
            audio_device="sysdefault:CARD=vc4hdmi1"
        else
            audio_device="sysdefault:CARD=vc4hdmi0"
        fi
        ;;
    headphones)
        audio_device="$headphone_device"
        ;;
    custom)
        # Use the audio_device provided via --audio-device
        ;;
    *)
        echo "Error: Invalid audio output selection. Use 'hdmi', 'headphones', or 'custom'."
        usage
        ;;
esac

# Build fullscreen and title flags
fs_flag=""
title_flag=""

if [ "$fullscreen" = true ]; then
    fs_flag="--fullscreen"
fi

if [ "$no_title" = true ]; then
    title_flag="--no-video-title-show"
fi

# Build the full RTMP URL with app and stream name
rtmp_url="$rtmp_server/$app/$name"

# Display information if verbose
if [ "$verbose" = true ]; then
    echo "Starting stream for: $name"
    echo "Using app: $app"
    echo "Full RTMP URL: $rtmp_url"
    echo "Using display: $display"
    echo "Using audio output: $audio_output"
    echo "Using audio device: $audio_device"
    echo "Waiting $delay seconds before starting..."
else
    echo "Starting stream for: $name (waiting ${delay}s)"
fi

# Execute the delay directly (not in a subshell)
sleep "$delay"

# Execute the command directly (not using eval or subshells)
cvlc --play-and-exit -A alsa --alsa-audio-device="$audio_device" --drm-vout-display "$display" $title_flag $fs_flag "$rtmp_url"

# The exit status of this script will now be the exit status of the cvlc command
exit_status=$?

# Report completion and status if verbose
if [ "$verbose" = true ]; then
    echo "Stream completed for: $name with exit status: $exit_status"
fi

# Exit with the same status as the cvlc command
exit $exit_status
