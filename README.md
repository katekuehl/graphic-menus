# Graphic Menus

An iPhone app idea: point your camera at a restaurant menu and see a photo of every dish.

<img src="docs/screenshot.png" width="230" alt="The home screen, with a Scan a Menu button">

## Status

Early prototype, started in April 2026.

| Step | State |
|---|---|
| Home screen, live camera preview and photo capture | In the current app |
| Read the menu text (Apple's Vision framework) | Drafted, not in the current app |
| Pick out the dish names | Drafted, not in the current app |
| Find a photo of each dish (Google image search) | Drafted, not in the current app |

The drafted steps were removed when the project moved to its current Xcode structure. They are still in the Git history, in commit [`14d7a6d`](https://github.com/katekuehl/graphic-menus/tree/14d7a6d/GraphicMenus).

## Run it

You need a Mac with a version of Xcode that supports iOS 26.2, the app's minimum version.

1. Open `GraphicMenus/GraphicMenus.xcodeproj`.
2. Choose your own team under **Signing & Capabilities**.
3. Run it on an iPhone. The Simulator has no camera, so it shows "Camera unavailable".

## Check the code style

```bash
xcrun swift-format lint --strict --recursive GraphicMenus
```

To fix most problems automatically, run `xcrun swift-format format --in-place --recursive GraphicMenus`.

## Code

Built with SwiftUI and AVFoundation, with no third-party packages.

- `ContentView.swift`: home screen
- `CameraPlaceholderView.swift`: camera preview, permission handling and photo capture

## Next steps

1. Bring the text recognition and dish parsing back into the current project.
2. Send the captured photo through them and list the dishes found.
3. Add the photo search. It needs a Google API key, which should stay out of the repo.

## License

[MIT](LICENSE)
