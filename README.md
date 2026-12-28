# Smart Recycler

A native iOS app that helps you scan household items and learn how to recycle or dispose of them responsibly.

**[Download on the App Store](https://apps.apple.com/us/app/smartrecycler/id6502869124)** — available for iPhone and iPad.

![Banner](https://github.com/user-attachments/assets/d04da5bd-f007-4abe-a863-600823c65e16)

## Table of Contents

- [Overview](#overview)
- [Features](#features)
- [Screenshots](#screenshots)
  - [Light Mode](#light-mode)
  - [Dark Mode](#dark-mode)
- [Technologies Used](#technologies-used)
- [Getting Started](#getting-started)
- [Contributing](#contributing)
- [License](#license)

## Overview

Smart Recycler is built with Swift and SwiftUI. Scan items on device with CoreML, browse material guides on Home, take quizzes to earn Eco Points, and read environment news and recycling videos from trusted sources (Wikipedia, Recycle Now, The Guardian, YouTube) — mostly in-app via WebKit.

## Features

- **Scan household items:** On-device photo recognition with guides, articles, and videos for the detected item.
- **Explore materials:** Browse common materials on Home and open disposal guidance.
- **Materials quiz:** Ten levels, Eco Points, and unlock harder questions as you improve.
- **Environment news:** Latest Guardian articles in the Articles tab.
- **Appearance:** Light, dark, or match your iPhone’s system setting.

## Screenshots

### Light Mode

![Light Mode](https://github.com/user-attachments/assets/03890821-7c48-4f64-9996-7d35e7866499)

### Dark Mode

![Dark Mode](https://github.com/user-attachments/assets/1a661621-0ca0-4390-b6b2-371d2e426431)

## Technologies Used

- **SwiftUI:** Declarative UI for the app’s interface
- **CoreML:** On-device image classification for scan recognition
- **WebKit:** In-app browsing for articles and recycling resources
- **Guardian & YouTube APIs:** Environment news and matched recycling videos (API keys required)

## Getting Started

1. Clone the repository: `https://github.com/Min-Pyae/SmartRecycler.git`
2. Add `SmartRecycler/Secrets.plist` (gitignored) with keys `guardianAPIKey` and `youtubeAPIKey`, and ensure it is included in the app target
3. Open the project in Xcode
4. Build and run the app on your iOS simulator or physical device (recommended for better results)

## Contributing

Contributions to the Smart Recycler application are welcome. If you have ideas for new features, bug fixes, or improvements, please open an issue or submit a pull request with your changes.

## License

The Smart Recycler app is released under the MIT License, which means you are free to modify and distribute the app’s source code for personal or commercial use. Please attribute the original work to this project repository.
