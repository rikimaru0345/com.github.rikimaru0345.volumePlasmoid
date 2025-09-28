# Volume Plasmoid

This is a KDE Plasma desktop widget.

It shows a volume slider for each audio stream / application.

## Features

### Core Functionality
- **Multi-stream volume control** - Individual volume sliders for each active audio application
- **Interactive volume adjustment** - Can use scrollwheel or click on each bar to change volume
- **Application filtering** - Hide unwanted applications with simple banlist (also supports regex)
- **Audio latency display** - Shows real-time latency for each audio stream
- **Customizable appearance** - Can change all colors, spacing, border radius, alignment, font config, ...

#### Application Filtering Examples
```
# Exact match
firefox

# Case-insensitive regex for Chrome variants
/chrom.*/i

# Match any browser
/(firefox|chrome|chromium)/i
```

## Requirements
- KDE Plasma 6.4+
- PipeWire or PulseAudio (automatically detected)
- `kpackagetool6` for installation

## Installation

1. Clone or download this repository
2. Run the installation script:
   ```bash
   ./install.sh
   ```

## Adding to Desktop

After installation:
1. Right-click on your desktop or panel
2. Select "Add Widgets..."
3. Search for "Volume Display"
4. Drag the widget to your desired location


## Scripts

- `install.sh` - Install the plasmoid
- `remove.sh` - Remove the plasmoid
- `rundev.sh` - Run development version

## Troubleshooting

### No audio streams showing
- Ensure audio applications are actively playing (not just open)
- Check if PipeWire/PulseAudio is running
- Try toggling "Show Inactive" in configuration if streams are paused

### Widget not appearing after installation
- Restart Plasma: `systemctl --user restart plasma-plasmashell`
- Check installation: `kpackagetool6 --type Plasma/Applet --list | grep volume`
- Look for errors: `journalctl --user -f | grep plasma`

### Volume control not working
- Verify the application isn't muted in system volume control
- Check if the stream supports volume adjustment (some system sounds don't)
- Try clicking at different positions on the volume bar

### Installation issues
**Arch Linux:**
```bash
sudo pacman -S plasma-framework
```

**Ubuntu/Debian:**
```bash
sudo apt install plasma-framework-dev
```

**Fedora:**
```bash
sudo dnf install kf6-plasma-devel
```

## Development

### Testing Changes
```bash
# Run development version without installation
./rundev.sh

# Install development version
./install.sh
```

## License

GPL-2.0+
