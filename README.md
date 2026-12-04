# Hancock

Hancock is a macOS app for signing flat installer packages (`.pkg`) and configuration profiles (`.mobileconfig`) with a signing identity from your Keychain. It can also remove a signature from a configuration profile so you can read or edit it.

## Requirements

- macOS 12 or later for the Universal 2 build, which runs on Apple silicon and Intel Macs.
- To sign a file, install a suitable certificate and its private key in your Keychain. Use a Developer ID Installer identity to sign packages for distribution outside the Mac App Store.
- Removing a profile signature requires no signing identity.

## Sign a package or profile

1. Choose a signing certificate from the menu. The trust label shows whether macOS trusts the selected certificate.
2. Drop one file into the window, then click **Sign…**. You can also click **Sign…** with an empty drop area to open the file picker.
3. If macOS asks for access to the private key, click **Allow**.
4. Choose where to save the signed copy.

Dropping a file selects it and displays its name. Signing starts when you click **Sign…**.

## Remove a profile signature

Drop a signed `.mobileconfig` file into the window and click **Unsign…**, or click **Unsign…** first to choose a profile. Select where to save the unsigned copy. Hancock supports signing `.pkg` files and signing or unsigning `.mobileconfig` files.

Hancock remembers the main window position between launches.

## Build a Universal 2 app

With Xcode installed, run this from the repository root:

```sh
xcodebuild \
  -project Hancock.xcodeproj \
  -scheme Hancock \
  -configuration Release \
  -destination 'generic/platform=macOS' \
  -derivedDataPath build/DerivedData \
  ARCHS='arm64 x86_64' \
  ONLY_ACTIVE_ARCH=NO \
  MACOSX_DEPLOYMENT_TARGET=12.0 \
  CODE_SIGN_IDENTITY=- \
  build
```

The app bundle is at `build/DerivedData/Build/Products/Release/Hancock.app`. Verify that its executable contains both architectures:

```sh
lipo -archs build/DerivedData/Build/Products/Release/Hancock.app/Contents/MacOS/Hancock
```

This command builds an ad hoc-signed app for local use.

## Credits

Hancock won the **Biggest Time Saver** award at the 2016 PSU MacAdmins Hackathon and was inspired by Nick McSpadden’s [Profilesigner](https://github.com/nmcspadden/ProfileSigner).

Updated in 2026 by Daniel Shane. See [LICENSE](LICENSE) for licensing terms.
