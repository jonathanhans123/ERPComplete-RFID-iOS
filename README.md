# ERPComplete RFID (iOS)

Native **Swift + SwiftUI** companion for Zebra UHF RFID handhelds, paired with [ERPComplete](https://github.com/jonathanhans123/ERPComplete) (Laravel API).

## Stack

- Swift 5.9+, SwiftUI, iOS 16+
- URLSession + async/await for `/api/v1`
- Zebra RFID iOS SDK (integrate when building on Mac with reader hardware)

## Default API

Production: `https://srv1804550.hstgr.cloud/api/v1`

Override in app **Settings** or `Config/APIConfig.swift`.

## Setup (Mac required for device builds)

1. Install [Xcode](https://developer.apple.com/xcode/) 15+
2. Install [XcodeGen](https://github.com/yonaskolb/XcodeGen): `brew install xcodegen`
3. Clone vendor Zebra iOS RFID SDK into `Vendor/ZebraRFID/` (from Zebra support portal)
4. Generate Xcode project:

```bash
cd ERPComplete-RFID-iOS
xcodegen generate
open ERPCompleteRFID.xcodeproj
```

5. Select team, run on iPhone + paired RFD90/RFD40

## Windows / CI

Edit Swift sources here; build and TestFlight on Mac or GitHub Actions macOS runner.

## Related repos

| Repo | Platform |
|------|----------|
| [ERPComplete](https://github.com/jonathanhans123/ERPComplete) | Laravel backend |
| [ERPComplete-RFID](https://github.com/jonathanhans123/ERPComplete-RFID) | Android RFID |
| **ERPComplete-RFID-iOS** | iOS RFID (this repo) |
| [ERPComplete-Messenger](https://github.com/jonathanhans123/ERPComplete-Messenger) | Flutter chat + video |

## Phase 1 scope

- [x] Login (Passport bearer token)
- [x] Workspace selection shell
- [ ] Zebra reader discovery + connect
- [ ] Tag resolve / encode / sessions (mirror Android API)
