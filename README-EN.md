# WebView App

## Overview

WebView App is an iOS application that provides a native wrapper for web content, specifically designed to interact with workspace web pages. It offers a seamless integration between native iOS functionality and web content, supporting features such as camera access, microphone recording, file uploads, and more.

## Features

- **Custom URL Loading**: Load web content with custom AiToken and BaseURL parameters
- **JavaScript Bridge**: Bidirectional communication between native code and JavaScript
- **Media Permissions**: Support for camera and microphone access within web content
- **File Upload**: Support for selecting and uploading files from the device
- **Responsive UI**: Adaptive interface that works across different iOS devices

## Requirements

- iOS 13.0+
- Xcode 12.0+
- Swift 5.0+

## Installation

### Option 1: Clone the Repository

```bash
git clone https://your-repository-url/ios-webview.git
cd ios-webview
```

### Option 2: Download the Source Code

Download the source code as a ZIP file and extract it to your preferred location.

## Project Structure

```
WebViewApp/
├── AppDelegate.swift          # Application delegate
├── SceneDelegate.swift        # Scene management
├── ViewController.swift       # Main screen controller
├── WebViewController.swift    # WebView controller
├── WebViewBridge.swift        # JavaScript bridge
├── Base.lproj/               
│   ├── Main.storyboard        # Main UI layout
│   └── LaunchScreen.storyboard # Launch screen
├── Assets.xcassets/           # App assets
└── Info.plist                 # App configuration
```

## Configuration

### Permissions

The application requires several permissions to function properly:

- **Camera**: Used for taking photos within the web content
- **Microphone**: Used for audio recording within the web content
- **Photo Library**: Used for selecting images and videos
- **Documents**: Used for file selection and upload

All permission descriptions are configured in the `Info.plist` file.

### Network Security

To allow loading content from specific domains, the app includes App Transport Security configurations in the `Info.plist` file.

## Usage

### Basic Usage

1. Launch the app
2. (Optional) Enter a custom BaseURL or use the default
3. (Optional) Enter an AiToken or use the default
4. Tap "Enter" to load the web content

### URL Format

The URL is constructed as follows:
```
{BaseURL}?AiToken={AiToken}
```

Where:
- `BaseURL`: The base URL of the web content (default: https://gptbots-auto.qa.jpushoa.com/space/h5/home)
- `AiToken`: Authentication token for accessing the web content

## JavaScript Bridge

The app provides a JavaScript bridge for communication between native code and web content:

### Native to JavaScript

```swift
webViewBridge.callH5(eventType: "click", data: ["key": "value"])
```

### JavaScript to Native

JavaScript can call native functions using:

```javascript
window.webkit.messageHandlers.agentWebBridge.postMessage(JSON.stringify({
  eventType: "click",
  data: { key: "value" }
}));
```


## Troubleshooting

### Common Issues

1. **WebView not loading content**
   - Check network connectivity
   - Verify the URL format
   - Ensure proper App Transport Security settings

2. **Permission denied errors**
   - Verify that all required permission descriptions are in Info.plist
   - Check if the user has denied permissions in device settings

3. **JavaScript bridge not working**
   - Ensure the bridge is properly registered
   - Check for JavaScript errors in the web content
   - Verify the message format

## Advanced Customization

### Custom User Agent

Modify the user agent in `WebViewController.swift`:

```swift
configuration.applicationNameForUserAgent = "CustomUserAgent/1.0"
```

### Custom JavaScript Injection

Add custom JavaScript to the web content:

```swift
let script = WKUserScript(source: "/* Your JavaScript */", injectionTime: .atDocumentEnd, forMainFrameOnly: true)
webView.configuration.userContentController.addUserScript(script)
```

## Contributing

Contributions are welcome! Please feel free to submit a Pull Request.

## License

This project is licensed under the MIT License - see the LICENSE file for details.

## Acknowledgements

- WebKit framework for providing the web view functionality
- Swift and iOS development community for resources and support
