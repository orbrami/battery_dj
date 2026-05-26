# Battery DJ OS

**AI Battery-aware Headphone Volume Optimizer**

An intelligent Flutter app that dynamically adjusts your Bluetooth earbuds' volume based on battery level, remaining time, and route distance — helping you never run out of battery mid-journey.

---

## ✨ Features

- Real-time Bluetooth earbud detection
- AI-powered volume ceiling adjustment
- Route-based battery prediction with map
- Manual input mode (for when auto-detection fails)
- Save favorite locations as quick routines
- Clean dark UI with live metrics

---

## Known Issues

- **Map Location**: The map may initially load in Ukraine (fallback location). It should update to your real GPS position shortly after granting location permission.
- **Bluetooth Detection**: Auto-detection doesn't always find earbuds immediately (especially if already connected). Use **Manual Mode** as a reliable workaround.

---

## How to Use

1. Open the app and grant **Location + Bluetooth** permissions
2. Tap **"Try Scanning Again"** if earbuds are not detected
3. If still not detected → Use **Manual Mode** (select model + months owned + battery %)
4. Tap on the map to set destination → See real-time remaining time & battery prediction
5. Press the big button to activate **AI Volume Lock**

---

## Tech Stack

- Flutter + GetX
- flutter_map (OpenStreetMap)
- flutter_blue_plus
- geolocator
- volume_controller

---

## Built With ❤️ by Or Brami

**Project Status**: Working MVP with known Bluetooth quirks.

---

## Contributing

Feel free to open issues or pull requests. Especially welcome:
- Better Bluetooth detection solutions
- Real battery level reading via GATT
- Map search functionality
- Use it freely but please credit me❤️ (orbrami)
---

## License

MIT License

---

**Star the repo if you find it useful!** ⭐
