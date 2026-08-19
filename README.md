# MinimalLock Native Tweak Bundle

This archive contains the native arm64 rootless Debian packages from the MinimalLock Sileo collection for an iPhone 7 running iOS 15.8.5 with Dopamine and ElleKit.

## Manual installation with Sileo or Filza

Copy the required `.deb` file to the iPhone using AirDrop, Files, SSH, or another transfer method. Open it in Filza and tap the package, or use Sileo’s local package installation option if available. Install only one lock-screen clock replacement at a time because multiple SpringBoard clock hooks can conflict. Weather Panel and Bee Notepad can normally be used alongside a clock replacement, but test them separately first.

After installation, respring. If a package causes Safe Mode or SpringBoard instability, remove that package from Sileo or Filza and respring. Keep the original package disabled while testing a replacement.

## Included highlights

The bundle includes the professional Starfield Night Watch, Lava Lamp Clock, Bee Notepad, Tamagotchi Pixel Clock, Weather Panel for WS2 9LB, iOS 26 Big Text Clock, Steamboat Wave Clock, Mouse Hands Clock, Penguin Walk Clock, Aero Glass Clock, Graffiti Marker Clock, and the other native themed clocks in the collection.

All included clocks are native UIKit/Core Animation designs and do not depend on HTML or WebView. Weather Panel uses cached Open-Meteo data and should be installed only when network access is acceptable.

## Repository files

The `repository` directory contains the current APT package indexes. The `source` directory contains the available tweak source files and build metadata for inspection or rebuilding with Theos.
