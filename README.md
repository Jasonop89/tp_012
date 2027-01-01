# Telecommunication & Network Engineering Portfolio (`tp_012`)

An interactive **Flutter Web CV & Engineering Portfolio** featuring:

- **Lab Dark / Blueprint Light** animated theme switcher
- **Interactive Signal Lab Oscilloscope** (RF AM Carrier, FM Sweep, Quantized ADC, Harmonic modes) responding to pointer hover/drag
- **Live Animated Project Architecture Diagrams** built with `CustomPainter`:
  - ESPHome IR Climate Controller (`Home Assistant OS` ⇄ `Mosquitto MQTT` ⇄ `ESP32-C6` → 38 kHz `TSAL6100` IR bursts)
  - FastAPI Persistent Service on Linux VM (`Windows` → `VirtualBox` → `systemd` → `FastAPI :8000`)
  - Systems Programming in C (Memory Layout + live `my_strlen` pointer walk with `ASan`/`UBSan`)
  - NeuroDAQ / BCI Architecture (4-channel EEG waveforms → `ADS1299` / `ESP32-S3` pipeline)
  - **Interactive Modular MATLAB ADC Simulator** (adjustable **2–6 bit** quantization slider!)
  - Flutter CV Site & "Lost at Sea" 2D/2.5D ocean/sonar game concept preview
- **Filterable Skills Matrix + Animated 5-Axis Radar Chart**
- **Interactive Education Coursework Switcher** (`Y4 S1` vs `Y3`) + animated GPA target arc gauge
- **Independent Work & Labs** mini-animations (Payhip Sheets Calculator, Nmap/HTB terminal scan, Tampermonkey/AHK crosshair)
- **Languages Proficiency Rings** (Khmer, English 6.5, French DELF A2)

## Customize Your Personal Info

Edit a single file: **`lib/data/cv_data.dart`**

Update the placeholder fields inside `ProfileData`:
- `name` / `initials`
- `links` (`Email`, `Phone`, `GitHub (CV Site)`, `LinkedIn`)

## Local Development

```bash
flutter pub get
flutter run -d chrome
```

## Checks & Web Build

```bash
dart format lib test
flutter analyze
flutter test
flutter build web --release --base-href "/<repo-name>/"
```
