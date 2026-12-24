# Smart Recycler

A native iOS application that users can scan any household waste item to recycle or dispose of it in the most environmentally friendly way.

## Demo
https://github.com/Min-Pyae/SmartRecycler/assets/86566662/b8061edf-2bc6-4470-91ee-0ffdd338e8fb

## Table of Contents

- [Overview](#overview)
- [Features](#features)
- [Screenshots](#screenshots)
  - [Light Mode](#light-mode)
  - [Dark Mode](#dark-mode)
- [Technologies Used](#technologies-used)
- [Getting Started](#getting-started)

## Overview

This repository contains a native iOS application built with Swift, SwiftUI, WebKit and CoreML as a demonstration of iOS app development skills.

## Features

- **Scan Household Items:** Users can scan household items to learn about recyclable materials and disposal methods.
- **Watch Recycling Tutorial Videos:** Users can watch DIY tutorials on recycling those scanned materials.
- **Read News Related to the Environment:** Users can read the latest news articles related to the environment, recycling and eco-friendly practices.
- **Dark Mode:** The app is fully dark mode compliant.

## Screenshots

### Light Mode

![Light-Mode](https://github.com/Min-Pyae/SmartRecycler/assets/86566662/34b9ef07-a982-4c7e-a9e4-04467fb0d34a)

### Dark Mode

![Dark-Mode](https://github.com/Min-Pyae/SmartRecycler/assets/86566662/232fe4f4-bde3-4c68-96e5-2bedfd080710)

## Technologies Used

- **SwiftUI:** Modern declarative UI framework for building the user interface.
- **CoreML (Core Machine Learning):** Apple's framework designed to integrate machine learning models into iOS, macOS, watchOS, and tvOS apps with pre-trained machine learning model, including natural language processing, image recognition, and more.

## Getting Started

1. Clone the repository: `https://github.com/Min-Pyae/SmartRecycler.git`
2. Add `SmartRecycler/Secrets.swift` (gitignored) with your API keys:

```swift
enum Secrets {
    static let guardianAPIKey = "YOUR_GUARDIAN_API_KEY"
    static let youtubeAPIKey = "YOUR_YOUTUBE_API_KEY"
}
```
3. Open the project in Xcode.
4. Build and run the app on your iOS simulator or physical device (recommended for better result).

## Contributing
Contributions to the 'Smart Recycler' Application are welcome! If you have any ideas for new features, bug fixes, or improvements, please open an issue or submit a pull request with your changes.

## License
The Smart Recycler App is released under the MIT License, which means you're free to modify and distribute the app's source code for personal or commercial use. However, please attribute the original work to the project repository.
