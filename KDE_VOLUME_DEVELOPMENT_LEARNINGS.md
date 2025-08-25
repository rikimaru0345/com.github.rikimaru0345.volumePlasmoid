# KDE Volume Plasmoid Development Learnings

## Plasma 6 Metadata Format

**What we tried**: Using Plasma 5 metadata.json format with `X-Plasma-API`, `X-Plasma-MainScript`, `X-KDE-ServiceTypes`.

**Why it failed**: Plasma 6 changed metadata requirements and deprecated old fields.

**Solution**: Use minimal Plasma 6 format:
```json
{
    "KPlugin": { ... },
    "KPackageStructure": "Plasma/Applet",
    "X-Plasma-API-Minimum-Version": "6.0"
}
```

## Volume Data Access via Shell Commands

**What we tried**: Using `Plasma5Support.DataSource` with `pactl get-sink-volume` shell commands.

**Why it failed**: Slow polling (2s intervals), shell command overhead, no real-time updates.

**Solution**: Use native PulseAudio API:
```qml
import org.kde.plasma.private.volume 0.1
SinkModel { id: sinkModel }
```

## QML Syntax Checking Tools

**What we tried**: Using `qmlscene` for QML validation.

**Why it failed**: `qmlscene` is deprecated in Qt 6.

**Solution**: Use modern Qt 6 tools:
- `qmllint` for syntax checking and anti-pattern detection
- `qml` tool for runtime testing (replaces qmlscene)

## SinkModel Data Access

**What we tried**: Direct `sinkModel.data(index, role)` calls with role constants.

**Why it failed**: Returned sink names instead of property values, causing `NaN` calculations.

**Solution**: Use Instantiator to create proper QML objects:
```qml
Instantiator {
    model: sinkModel
    delegate: QtObject {
        required property var model
        readonly property int sinkVolume: model.Volume || 0
        readonly property bool sinkMuted: model.Muted || false
    }
}
```

## PreferredSink Availability

**What we tried**: Relying on `sinkModel.preferredSink` for default audio device.

**Why it failed**: `preferredSink` can be null even when sinks exist.

**Solution**: Implement fallback logic:
1. Try `sinkModel.preferredSink`
2. Find sink with `model.Default === true`
3. Use first available sink

## Finding Example Code

**Resource**: https://invent.kde.org/plasma/plasma-pa/-/tree/master/applet

Contains official volume control implementations showing proper usage of:
- `SinkModel`, `SourceModel` 
- Volume calculation: `volume / PulseAudio.NormalVolume * 100`
- Real-time updates via model signals

## Volume Constants

**Available via** `org.kde.plasma.private.volume`:
- `PulseAudio.MinimalVolume`: 0
- `PulseAudio.NormalVolume`: 65536 (100%)
- `PulseAudio.MaximalVolume`: 98304 (150%)

## Debug Text in Plasmoids

**What we tried**: Using `PlasmaComponents3.Label` for debug output.

**Why it failed**: Text not selectable/copyable.

**Solution**: Use `PlasmaComponents3.TextArea` with:
```qml
selectByMouse: true
readOnly: true
background: null
```

## kpackagetool6 Usage

**What we tried**: `kpackagetool6 -t Plasma/Applet -s` (empty argument).

**Why it failed**: `-s` flag requires package name argument.

**Solution**: `kpackagetool6 -t Plasma/Applet -s "package-name"` for existence check.

## Real-time Updates

**Key**: Connect to model signals for immediate volume changes:
```qml
onDataChanged: updateVolume()
onRowsInserted: updateVolume()  
onRowsRemoved: updateVolume()
```

No polling timers needed with proper PulseAudio integration.