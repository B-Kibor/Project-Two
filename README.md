# Emergency Ready 🚨

A panic-friendly emergency preparedness app designed for offline use and accessibility.

## Features

### 🏠 Home Screen
- Clean, calm interface with large disaster buttons
- Works instantly - no login or loading
- Offline-first design

### 🚨 Disaster Guides
- **Before/During/After** tabs for each emergency type
- Short, actionable bullet points
- Visual danger indicators (❌ red highlights)
- Text-to-speech support

### 🧰 Emergency Toolkit
- **Flashlight**: Screen + camera flash
- **SOS Alarm**: Loud repeating sound/vibration
- **Emergency Call**: Direct 911 access
- **Share Location**: SMS with GPS coordinates

### ♿ Accessibility Features
- Large text mode
- High contrast mode
- Text-to-speech (read aloud)
- Low light mode
- Floating accessibility button on every screen

## Supported Disasters

- 🌊 Flood
- 🔥 Fire  
- 🌍 Earthquake
- ⛈️ Storm
- ⚡ Power Outage
- 🩺 Medical Emergency

## Setup

```bash
npm install
npm start
```

## Design Principles

- **Panic-friendly**: Large buttons, simple navigation
- **Offline-first**: All content stored locally
- **Accessible**: WCAG compliant, multiple accessibility modes
- **Privacy-first**: No data collection, no tracking
- **One-tap actions**: No confirmation dialogs for emergency tools

## Technical Stack

- React Native with Expo
- Offline data storage
- Camera API (flashlight)
- Audio API (SOS alarm)
- Location API (emergency sharing)
- Text-to-Speech API
- Haptic feedback

## User Flow

```
Open App → Home → Select Disaster → Read Steps → Use Emergency Tool
```

No dead ends. No internet dependency. No distractions.