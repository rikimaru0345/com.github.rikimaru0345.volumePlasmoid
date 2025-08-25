# Volume Plasmoid

A simple KDE Plasma desktop widget that displays the current system volume percentage in a box on your desktop.

## Features

- Shows current system volume percentage
- Updates every 2 seconds
- Can be placed anywhere on the desktop
- Compatible with KDE 6.4
- Uses PulseAudio for volume detection

## Requirements

- KDE Plasma 6.4+
- PulseAudio and `pactl` command
- `kpackagetool6` (or `kpackagetool5` for older systems)

## Installation

1. Clone or download this repository
2. Run the installation script:
   ```bash
   ./install.sh
   ```

## Adding to Desktop

After installation:
1. Right-click on your desktop
2. Select "Add Widgets..."
3. Search for "Volume Display"
4. Drag the widget to your desired location on the desktop

## Scripts

- `install.sh` - Install the plasmoid
- `remove.sh` - Remove the plasmoid
- `test.sh` - Test dependencies and debug information

## Removal

To remove the plasmoid:
```bash
./remove.sh
```

## Troubleshooting

### Volume not showing
- Ensure PulseAudio is running: `pulseaudio --check`
- Test volume command manually: `pactl get-sink-volume @DEFAULT_SINK@`
- Check if `pactl` is installed: `which pactl`

### Widget not appearing
- Check if installation was successful: `./test.sh`
- Look for errors in plasma logs: `journalctl -f | grep plasma`
- Try restarting plasma: `systemctl --user restart plasma-plasmashell`

### Installation issues
- Make sure you have KDE development tools installed
- On Arch Linux: `sudo pacman -S plasma-framework`
- On Ubuntu/Debian: `sudo apt install plasma-framework-dev`

## Development

The plasmoid consists of:
- `metadata.json` - Plasmoid configuration and metadata
- `contents/ui/main.qml` - Main QML interface file

To modify the update interval, edit the `interval` property in `main.qml` (currently set to 2000ms).

## License

GPL-2.0+