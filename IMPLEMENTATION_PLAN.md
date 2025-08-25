# Volume Plasmoid Redesign Implementation Plan

## Overview
Transform the current traditional slider-based volume control into a modern "slider block" design where application info and controls are overlaid on top of volume-filled rectangular blocks.

## Current vs Target Design

### Current Design
- Traditional horizontal sliders with separate components
- Layout: `[Icon] [Label] [----●----] [100%]`
- Standard KDE/Plasma styling with separate UI elements
- Uses `PlasmaComponents3.Slider` component

### Target Design
- Custom slider blocks with overlaid content
- Each item is a colored rectangular block
- Icon and app name positioned INSIDE the slider on the left
- Volume percentage positioned INSIDE the slider on the right
- Volume level represented by colored fill width
- Compact, modern design similar to mobile interfaces

## Implementation Requirements

### 1. Custom Slider Component Structure
- Replace `PlasmaComponents3.Slider` with custom Rectangle-based component
- Fixed height: 64px per item
- Each item is a single interactive component, not separate elements

### 2. Component Architecture
We'll use **layered components** (easier than absolute positioning) with:

```
Item (container)
├── Rectangle (background - gray/secondary color)
├── Rectangle (volume fill - colored, width based on volume %)
├── Rectangle (hover overlay - optional color change on hover)
└── RowLayout (content overlay)
    ├── Left side: Icon + Text
    └── Right side: Volume percentage
```

### 3. Styling Specifications

#### Colors (centralized for easy modification)
```qml
// Color constants - easy to change later
property color backgroundColor: "#4a5568"      // Gray background
property color volumeFillColor: "#667eea"      // Blue/purple volume fill
property color hoverColor: "#5a6fd8"          // Slightly darker on hover
property color textColor: "#ffffff"           // White text
```

#### Component Properties
- Border radius: 8px (`radius: 8`)
- No shadows or drop shadows needed
- Text color: white/light for visibility on colored background
- Background color change (not opacity) for hover effects

### 4. Interaction Model
- Single `MouseArea` covering entire component
- Click/drag anywhere on the component updates volume based on X position
- No traditional slider handle - the fill edge acts as the visual indicator
- Mouse wheel support for fine volume adjustment

### 5. Layout Implementation
- Use `RowLayout` with `anchors.fill: parent` for content overlay
- Left side: `RowLayout` with icon and app name
- Right side: Volume percentage text
- `Layout.fillWidth: true` to push content to edges

## Implementation Steps

### Phase 1: Create Custom Slider Component
1. Create new QML component file: `CustomVolumeSlider.qml`
2. Implement layered Rectangle structure
3. Add MouseArea for interaction
4. Implement volume-to-width conversion logic

### Phase 2: Replace Existing Sliders
1. Replace `PlasmaComponents3.Slider` usage in `main.qml`
2. Update property bindings to work with new component
3. Maintain existing volume control logic

### Phase 3: Styling and Polish
1. Apply color scheme
2. Add hover effects (background color changes)
3. Implement smooth transitions
4. Test with various volume levels

## Technical Details

### Volume Fill Width Calculation
```qml
// Convert volume percentage to pixel width
width: (stream.volume / PulseAudio.NormalVolume) * parent.width
```

### Mouse Interaction Logic
```qml
onPressed: {
    var clickX = mouse.x
    var newVolume = (clickX / width) * PulseAudio.NormalVolume
    newVolume = Math.max(PulseAudio.MinimalVolume, 
                Math.min(PulseAudio.NormalVolume, newVolume))
    // Apply to stream model
}
```

### Text Positioning
- Use anchors instead of absolute positioning
- Left content: `anchors.left: parent.left; anchors.leftMargin: 12`
- Right content: `anchors.right: parent.right; anchors.rightMargin: 12`
- Vertical center: `anchors.verticalCenter: parent.verticalCenter`

## File Structure
```
contents/ui/
├── main.qml (updated to use custom component)
├── CustomVolumeSlider.qml (new component)
└── DebugPanel.qml (existing)
```

## Benefits of This Approach
1. **Simpler Layout**: No absolute positioning complexity
2. **Maintainable**: Clear component separation
3. **Responsive**: Works with different window sizes
4. **Accessible**: Maintains keyboard and mouse wheel support
5. **Themeable**: Centralized color definitions for easy customization

## Notes
- No Plasma theme integration needed - custom colors only
- No shadow effects required
- Background color changes preferred over opacity changes for visual feedback
- Component should be self-contained and reusable