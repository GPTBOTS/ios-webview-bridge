//
//  WebViewController.swift
//  WebViewApp
//
//  WebView page controller, corresponds to Android's WebViewActivity
//

import UIKit
import WebKit
import AVFoundation
import Photos
import MobileCoreServices

#if canImport(UniformTypeIdentifiers)
import UniformTypeIdentifiers
#endif

class WebViewController: UIViewController {
    
    // MARK: - Properties
    private var webView: WKWebView!
    private var webViewBridge: WebViewBridge!
    var urlString: String = ""
    
    // File selection related
    private var fileUploadCallback: ((URL?) -> Void)?
    
    // MARK: - Lifecycle
    override func viewDidLoad() {
        super.viewDidLoad()
        setupUI()
        setupWebView()
        setupWebViewBridge()
        loadURL()
    }
    
    override func viewWillAppear(_ animated: Bool) {
        super.viewWillAppear(animated)
        // Request permissions
        requestPermissions()
    }
    
    // MARK: - UI Setup
    private func setupUI() {
        title = "WebView"
        view.backgroundColor = .white
        
        // Add back button
        navigationItem.leftBarButtonItem = UIBarButtonItem(
            title: "Back",
            style: .plain,
            target: self,
            action: #selector(backButtonTapped)
        )
        
        print("WebView UI setup completed")
    }
    
    // MARK: - WebView Setup
    private func setupWebView() {
        // Create WebView configuration
        let configuration = WKWebViewConfiguration()
        
        // Allow media playback
        configuration.allowsInlineMediaPlayback = true
        configuration.mediaTypesRequiringUserActionForPlayback = []
        
        // Set user agent
        configuration.applicationNameForUserAgent = "WebViewApp/1.0"
        
        // Create WebView
        webView = WKWebView(frame: view.bounds, configuration: configuration)
        webView.autoresizingMask = [.flexibleWidth, .flexibleHeight]
        webView.navigationDelegate = self
        webView.uiDelegate = self
        
        // Add to view
        view.addSubview(webView)
        
        print("WebView setup completed")
    }
    
    // MARK: - WebView Bridge Setup
    private func setupWebViewBridge() {
        webViewBridge = WebViewBridge(webView: webView, viewController: self)
        webViewBridge.delegate = self
        webViewBridge.registerJSInterface()
        
        print("WebView bridge setup completed")
    }
    
    // MARK: - Load URL
    private func loadURL() {
        guard !urlString.isEmpty else {
            showAlert(title: "Error", message: "Invalid URL")
            return
        }
        
        guard let url = URL(string: urlString) else {
            showAlert(title: "Error", message: "URL format error")
            return
        }
        
        print("Starting to load URL: \(urlString)")
        
        let request = URLRequest(url: url)
        webView.load(request)
    }
    
    // MARK: - Permission Requests
    private func requestPermissions() {
        // Request microphone permission
        requestMicrophonePermission()
        
        // Request photo library permission
        requestPhotoLibraryPermission()
    }
    
    private func requestMicrophonePermission() {
        switch AVAudioSession.sharedInstance().recordPermission {
        case .undetermined:
            AVAudioSession.sharedInstance().requestRecordPermission { granted in
                DispatchQueue.main.async {
                    if granted {
                        print("Microphone permission granted")
                    } else {
                        print("Microphone permission denied")
                    }
                }
            }
        case .granted:
            print("Microphone permission granted")
        case .denied:
            print("Microphone permission denied")
        @unknown default:
            print("Unknown microphone permission status")
        }
    }
    
    private func requestPhotoLibraryPermission() {
        let status = PHPhotoLibrary.authorizationStatus()
        switch status {
        case .notDetermined:
            PHPhotoLibrary.requestAuthorization { status in
                DispatchQueue.main.async {
                    if status == .authorized {
                        print("Photo library permission granted")
                    } else if #available(iOS 14, *), status == .limited {
                        print("Photo library permission granted (limited)")
                    } else {
                        print("Photo library permission denied")
                    }
                }
            }
        case .authorized:
            print("Photo library permission granted")
        case .denied, .restricted:
            print("Photo library permission denied")
        @unknown default:
            if #available(iOS 14, *), status == .limited {
                print("Photo library permission granted (limited)")
            } else {
                print("Unknown photo library permission status")
            }
        }
    }
    
    // MARK: - Button Events
    @objc private func backButtonTapped() {
        if webView.canGoBack {
            webView.goBack()
        } else {
            navigationController?.popViewController(animated: true)
        }
    }
    
    // MARK: - Utility Methods
    private func showAlert(title: String, message: String) {
        let alert = UIAlertController(title: title, message: message, preferredStyle: .alert)
        alert.addAction(UIAlertAction(title: "OK", style: .default))
        present(alert, animated: true)
    }
    
    private func showToast(message: String) {
        let alert = UIAlertController(title: nil, message: message, preferredStyle: .alert)
        present(alert, animated: true)
        
        // Automatically disappear after 2 seconds
        DispatchQueue.main.asyncAfter(deadline: .now() + 2.0) {
            alert.dismiss(animated: true)
        }
    }
}

// MARK: - WKNavigationDelegate
extension WebViewController: WKNavigationDelegate {
    func webView(_ webView: WKWebView, didStartProvisionalNavigation navigation: WKNavigation!) {
        print("Started loading page")
    }
    
    func webView(_ webView: WKWebView, didFinish navigation: WKNavigation!) {
        print("Page loading completed")
    }
    
    func webView(_ webView: WKWebView, didFail navigation: WKNavigation!, withError error: Error) {
        print("Page loading failed: \(error.localizedDescription)")
        showAlert(title: "Loading Failed", message: error.localizedDescription)
    }
}

// MARK: - WKUIDelegate
extension WebViewController: WKUIDelegate {
    // Handle file upload - iOS 18.4+
    @available(iOS 18.4, *)
    func webView(_ webView: WKWebView, runOpenPanelWith parameters: WKOpenPanelParameters, 
                 initiatedByFrame frame: WKFrameInfo, completionHandler: @escaping ([URL]?) -> Void) {
        
        print("Received file selection request")
        
        let alert = UIAlertController(title: "Select File", message: nil, preferredStyle: .actionSheet)
        
        // Select from photo library
        alert.addAction(UIAlertAction(title: "Select from Photos", style: .default) { _ in
            self.presentImagePicker(completionHandler: completionHandler)
        })
        
        // Select from files
        alert.addAction(UIAlertAction(title: "Select from Files", style: .default) { _ in
            self.presentDocumentPicker(completionHandler: completionHandler)
        })
        
        alert.addAction(UIAlertAction(title: "Cancel", style: .cancel) { _ in
            completionHandler(nil)
        })
        
        // iPad adaptation
        if let popover = alert.popoverPresentationController {
            popover.sourceView = webView
            popover.sourceRect = CGRect(x: webView.bounds.midX, y: webView.bounds.midY, width: 0, height: 0)
            popover.permittedArrowDirections = []
        }
        
        present(alert, animated: true)
    }
    
    // JavaScript permission request - iOS 15.0+
    @available(iOS 15.0, *)
    func webView(_ webView: WKWebView, requestMediaCapturePermissionFor origin: WKSecurityOrigin, 
                 initiatedByFrame frame: WKFrameInfo, type: WKMediaCaptureType, 
                 decisionHandler: @escaping (WKPermissionDecision) -> Void) {
        
        print("Received media permission request, type: \(type)")
        
        switch type {
        case .microphone:
            // Check microphone permission
            switch AVAudioSession.sharedInstance().recordPermission {
            case .granted:
                print("Granting WebView microphone permission")
                decisionHandler(.grant)
            case .denied:
                print("Denying WebView microphone permission")
                decisionHandler(.deny)
                showToast(message: "Microphone permission denied, recording function unavailable")
            case .undetermined:
                AVAudioSession.sharedInstance().requestRecordPermission { granted in
                    DispatchQueue.main.async {
                        if granted {
                            print("Granting WebView microphone permission")
                            decisionHandler(.grant)
                        } else {
                            print("Denying WebView microphone permission")
                            decisionHandler(.deny)
                            self.showToast(message: "Microphone permission denied, recording function unavailable")
                        }
                    }
                }
            @unknown default:
                decisionHandler(.deny)
            }
        case .camera:
            // Camera permission handling (if needed)
            decisionHandler(.grant)
        case .cameraAndMicrophone:
            // Camera and microphone permission handling
            decisionHandler(.grant)
        @unknown default:
            decisionHandler(.deny)
        }
    }
}

// MARK: - File Selection Related
extension WebViewController {
    private func presentImagePicker(completionHandler: @escaping ([URL]?) -> Void) {
        let picker = UIImagePickerController()
        picker.delegate = self
        picker.sourceType = .photoLibrary
        picker.mediaTypes = ["public.image", "public.movie"]
        
        fileUploadCallback = { url in
            if let url = url {
                completionHandler([url])
            } else {
                completionHandler(nil)
            }
        }
        
        present(picker, animated: true)
    }
    
    private func presentDocumentPicker(completionHandler: @escaping ([URL]?) -> Void) {
        let picker: UIDocumentPickerViewController
        
        if #available(iOS 14.0, *) {
            // iOS 14+ using new API
            picker = UIDocumentPickerViewController(forOpeningContentTypes: [.data, .text, .image, .movie, .audio])
        } else {
            // iOS 13 using old API
            picker = UIDocumentPickerViewController(documentTypes: [
                "public.data",
                "public.text", 
                "public.image",
                "public.movie",
                "public.audio"
            ], in: .import)
        }
        
        picker.delegate = self
        picker.allowsMultipleSelection = false
        
        fileUploadCallback = { url in
            if let url = url {
                completionHandler([url])
            } else {
                completionHandler(nil)
            }
        }
        
        present(picker, animated: true)
    }
}

// MARK: - UIImagePickerControllerDelegate, UINavigationControllerDelegate
extension WebViewController: UIImagePickerControllerDelegate, UINavigationControllerDelegate {
    func imagePickerController(_ picker: UIImagePickerController, didFinishPickingMediaWithInfo info: [UIImagePickerController.InfoKey : Any]) {
        picker.dismiss(animated: true)
        
        if let imageUrl = info[.imageURL] as? URL {
            fileUploadCallback?(imageUrl)
        } else if let videoUrl = info[.mediaURL] as? URL {
            fileUploadCallback?(videoUrl)
        } else {
            fileUploadCallback?(nil)
        }
        
        fileUploadCallback = nil
    }
    
    func imagePickerControllerDidCancel(_ picker: UIImagePickerController) {
        picker.dismiss(animated: true)
        fileUploadCallback?(nil)
        fileUploadCallback = nil
    }
}

// MARK: - UIDocumentPickerDelegate
extension WebViewController: UIDocumentPickerDelegate {
    func documentPicker(_ controller: UIDocumentPickerViewController, didPickDocumentsAt urls: [URL]) {
        controller.dismiss(animated: true)
        
        if let url = urls.first {
            fileUploadCallback?(url)
        } else {
            fileUploadCallback?(nil)
        }
        
        fileUploadCallback = nil
    }
    
    func documentPickerWasCancelled(_ controller: UIDocumentPickerViewController) {
        controller.dismiss(animated: true)
        fileUploadCallback?(nil)
        fileUploadCallback = nil
    }
}

// MARK: - WebViewBridgeDelegate
extension WebViewController: WebViewBridgeDelegate {
    func onClickEvent(data: [String: Any]) {
        print("H5 requested click event, data: \(data)")
        
        if let value = data["value"] as? String, value == "close" {
            closeWeb(data: data)
        }
    }
    
    func onMessageEvent(data: [String: Any]) {
        print("H5 requested message event, data: \(data)")
    }
    
    func onUnhandledEvent(eventType: String, data: [String: Any]) {
        print("Unhandled event type: \(eventType), data: \(data)")
        DispatchQueue.main.async {
            self.showToast(message: "Unsupported feature: \(eventType)")
        }
    }
    
    private func closeWeb(data: [String: Any]) {
        DispatchQueue.main.async {
            // Notify H5 that it's about to close
            var willCloseData: [String: Any] = [:]
            willCloseData["value"] = data["value"]
            willCloseData["reason"] = "user_request"
            willCloseData["delay"] = 1000
            willCloseData["timestamp"] = Int(Date().timeIntervalSince1970 * 1000)
            
            self.webViewBridge.callH5(eventType: "click", data: willCloseData)
            
            // Delay closing the page
            DispatchQueue.main.asyncAfter(deadline: .now() + 1.0) {
                self.navigationController?.popViewController(animated: true)
            }
        }
    }
}

