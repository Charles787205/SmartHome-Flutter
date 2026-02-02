# 🏠 Smart Home Controller

<div align="center">

![Flutter](https://img.shields.io/badge/Flutter-%2302569B.svg?style=for-the-badge&logo=Flutter&logoColor=white)
![Dart](https://img.shields.io/badge/dart-%230175C2.svg?style=for-the-badge&logo=dart&logoColor=white)
![ESP32](https://img.shields.io/badge/ESP32-000000?style=for-the-badge&logo=espressif&logoColor=white)

**A modern Flutter mobile application for remotely controlling GPIO pins on ESP32 devices**

Control your ESP32-based smart switches from your phone with real-time feedback and an intuitive interface. This app connects to ESP32 devices over your local network, allowing you to toggle switches, manage configurations, and monitor device states—all from the palm of your hand.

🔗 **ESP32 Firmware**: [SmartHomeEsp-32](https://github.com/Charles787205/SmartHomeEsp-32.git)

[Features](#-features) • [Architecture](#-architecture) • [Setup](#-setup) • [Usage](#-usage) • [ESP32 API](#-esp32-api-endpoints)

</div>

---

## ✨ Features

### 🎛️ Device Management
- **Automatic Discovery** - Find ESP32 devices on your network via mDNS
- **Multi-Device Support** - Manage multiple ESP32 controllers simultaneously
- **Device Selection** - Easy dropdown to switch between devices

### 💡 Switch Control
- **Real-time Toggle** - Instant feedback with optimistic UI updates
- **Add Switches** - Configure new switches with custom names and pin numbers
- **Edit & Delete** - Rename or remove switches with confirmation dialogs
- **Visual Feedback** - Beautiful lightbulb icons that respond to switch state

### 🔄 State Management
- **Pending Changes Tracking** - Keep count of uncommitted changes
- **Manual Restart Control** - Restart device when you're ready to apply changes
- **Force Restart** - Option to restart device even without pending changes
- **Automatic Sync** - All changes persist on ESP32 device

### 🎨 Modern UI/UX
- **Material Design 3** - Clean, modern interface
- **Responsive Layout** - Works on phones and tablets
- **Theme Support** - Beautiful color schemes
- **Intuitive Navigation** - Drawer menu with clear options

---

## 🏗️ Architecture

This project follows the **MVVM (Model-View-ViewModel)** pattern with clean architecture principles:

```
lib/
├── core/
│   ├── constants/     # App-wide constants (routes, etc.)
│   ├── di/           # Dependency injection setup
│   └── utils/        # Utility functions (mDNS discovery)
├── models/           # Data models (Device, Switch)
├── services/         # Business logic & API calls
├── state/            # ViewModel layer (ChangeNotifier)
├── screens/          # UI screens (View layer)
├── widgets/          # Reusable UI components
└── themes/           # App theming
```

### Key Technologies
- **State Management**: Provider + ChangeNotifier
- **Routing**: GoRouter
- **Dependency Injection**: GetIt
- **HTTP Client**: http package
- **Service Discovery**: mDNS/Bonjour

---

## 🚀 Setup

### Prerequisites
- Flutter SDK (3.0+)
- Dart SDK (3.0+)
- ESP32 device running the compatible firmware
- Both devices on the same local network



### ESP32 Setup

Flash your ESP32 with the provided firmware that includes:
- WiFi Manager for network configuration
- mDNS service advertisement
- REST API endpoints (see [ESP32 API](#-esp32-api-endpoints))

---

## 📱 Usage

### First Time Setup

1. **Discover Devices**
   - Launch the app
   - Wait for ESP32 devices to be discovered
   - Select your device from the dropdown

2. **Add a Switch**
   - Tap the "Add Switch" button
   - Enter switch name and GPIO pin number
   - Tap "Add Switch" to save

3. **Control Switches**
   - Toggle switches on/off with instant feedback
   - Edit switch names via the menu (⋮)
   - Delete switches when no longer needed

4. **Apply Changes**
   - Changes are tracked in the "Device Restart" card
   - Restart the device when ready to apply changes
   - Changes persist across device reboots

---

## 🔌 ESP32 API Endpoints

The app communicates with ESP32 via HTTP REST API:

### Device Discovery
- **Protocol**: mDNS
- **Service**: `_smarthome._tcp`
- **Port**: 80

### Endpoints

#### Get Switches
```http
GET /getSwitches
```
Returns array of all configured switches with their states.

#### Add Switch
```http
POST /addSwitch
Content-Type: application/x-www-form-urlencoded

pin=2&name=Living%20Room%20Light
```

#### Toggle Switch
```http
POST /toggleSwitch
Content-Type: application/x-www-form-urlencoded

pin=2
```

#### Update Switch Name
```http
POST /updateSwitchName
Content-Type: application/x-www-form-urlencoded

pin=2&name=Bedroom%20Light
```

#### Delete Switch
```http
POST /deleteSwitch
Content-Type: application/x-www-form-urlencoded

pin=2
```

#### Update Device Name
```http
POST /updateDeviceName
Content-Type: application/x-www-form-urlencoded

name=Living%20Room%20Controller
```

#### Restart Device
```http
POST /restart
```

---

## 🛠️ Development

### Project Structure

- **Models** - Data classes representing switches and devices
- **Services** - Handle HTTP communication with ESP32
- **State** - Manage app state and notify UI of changes
- **Screens** - Full-page views
- **Widgets** - Reusable components (switch cards, drawer)

### Key Files

| File | Purpose |
|------|---------|
| `lib/main.dart` | App entry point, routing setup |
| `lib/services/switch_service.dart` | Switch CRUD operations |
| `lib/services/device_service.dart` | Device discovery & management |
| `lib/state/switch_state.dart` | Switch state management |
| `lib/state/device_state.dart` | Device state & pending changes |
| `lib/screens/home_page.dart` | Main screen with switch list |
| `lib/widgets/switch_card.dart` | Individual switch UI component |

---

## 🎯 Features Roadmap

- [ ] Switch scheduling/automation
- [ ] Switch grouping
- [ ] Switch history/logs
- [ ] Multi-room organization
- [ ] Dark mode support
- [ ] Backup/restore configuration

---

## 📄 License

This project is licensed under the MIT License - see the LICENSE file for details.

---

## 🤝 Contributing

Contributions are welcome! Please feel free to submit a Pull Request.

---

<div align="center">

**Made with ❤️ and Flutter**

</div>

