# Countdown

A tiny 8-bit counter for cutting down. Tap **+** each time you hit your vape (or take a pouch, hit a weed pen, rip a bong) and watch the number. A Home Screen widget lets you count without opening the app.

- Pixel sprite along the top, today's count in chunky pixel digits, **+** in the bottom-right corner
- Tap the sprite to switch between **Vape → Pouches → Weed pen → Bong**. Each keeps its own count
- Undo for mistaps
- Starts over at midnight. Yesterday's count and this week's bars show whether you're cutting down
- Color themes (LCD Green, Pocket Gray, Berry, Cherry, Ocean, Amber) or your own screen and pixel colors
- Widgets: small, medium, large (iPad: extra large), Lock Screen, and a Control Center / Action button control that adds one
- Everything stays on your phone. No account, no network

Requires iOS 18.

## Put it on your iPhone (with a Mac)

1. Install **Xcode** from the Mac App Store, and XcodeGen:
   ```bash
   brew install xcodegen
   ```
2. In `project.yml`, change `BUNDLE_PREFIX: com.example` to something unique, such as `com.yourname`.
3. Generate the project and open it:
   ```bash
   xcodegen generate
   ```
   ```bash
   open Countdown.xcodeproj
   ```
4. In Xcode, select the **Countdown** target, go to **Signing & Capabilities**, and choose your team (sign in with your Apple ID under Xcode → Settings → Accounts). Do the same for **CountdownWidget**.
5. Plug in your iPhone, choose it as the run destination, and press **Run**. On the phone, turn on **Settings → Privacy & Security → Developer Mode** if asked, and trust your developer certificate under **Settings → General → VPN & Device Management**.
6. Add the widget: hold the Home Screen → **Edit** → **Add Widget** → **Countdown**.

With a free Apple ID the app stops opening after 7 days; press Run again to renew it. A paid Apple Developer account ($99/year) removes that limit and lets you use TestFlight or the App Store.

## Without a Mac

Every push builds the app on GitHub Actions and attaches an unsigned `Countdown-unsigned.ipa` to the run (Actions tab → latest run → Artifacts). A sideloading tool such as Sideloadly or AltStore (on Windows or Mac) can sign it with your Apple ID and install it. The same 7-day limit applies with a free Apple ID.

## Project layout

- `App/`: the app (counter screen, color picker)
- `Widget/`: the WidgetKit extension (Home Screen, Lock Screen, Control Center)
- `Shared/`: data store, pixel drawing, layouts and the tap actions, used by both
- `project.yml`: the XcodeGen project definition
