//
//  WebViewBridge.swift
//  WebViewApp
//
//  Communication bridge class between WebView and H5 page, corresponds to Android's WebViewBridge
//

import Foundation
import WebKit

// MARK: - Protocol Definition
protocol WebViewBridgeDelegate: AnyObject {
    func onClickEvent(data: [String: Any])
    func onMessageEvent(data: [String: Any])
    func onUnhandledEvent(eventType: String, data: [String: Any])
}

class WebViewBridge: NSObject {
    
    // MARK: - Constants
    static let EVENT_CLICK = "click"
    static let EVENT_MESSAGE = "message"
    
    // MARK: - Properties
    private weak var webView: WKWebView?
    private weak var viewController: UIViewController?
    weak var delegate: WebViewBridgeDelegate?
    
    // MARK: - Initialization
    init(webView: WKWebView, viewController: UIViewController) {
        self.webView = webView
        self.viewController = viewController
        super.init()
    }
    
    // MARK: - Register JavaScript Interface
    func registerJSInterface() {
        guard let webView = webView else {
            print("WebView does not exist, cannot register JavaScript interface")
            return
        }
        
        // Register JavaScript message handler
        webView.configuration.userContentController.add(self, name: "agentWebBridge")
        
        print("JavaScript interface registered: agentWebBridge")
    }
    
    // MARK: - Native Calls to H5 Methods
    func callH5(eventType: String, data: [String: Any]) {
        guard let webView = webView else {
            print("WebView does not exist, cannot call H5 method")
            return
        }
        
        do {
            let message: [String: Any] = [
                "eventType": eventType,
                "data": data
            ]
            
            let jsonData = try JSONSerialization.data(withJSONObject: message, options: [])
            guard let jsonString = String(data: jsonData, encoding: .utf8) else {
                print("Cannot convert to JSON string")
                return
            }
            
            // Escape JSON string
            let escapedJson = jsonString
                .replacingOccurrences(of: "\\", with: "\\\\")
                .replacingOccurrences(of: "'", with: "\\'")
                .replacingOccurrences(of: "\"", with: "\\\"")
            
            let jsCode = "window.onCallH5Message('\(escapedJson)')"
            
            print("Calling H5 method: \(eventType), data: \(jsonString)")
            
            DispatchQueue.main.async {
                webView.evaluateJavaScript(jsCode) { result, error in
                    if let error = error {
                        print("H5 call error: \(error.localizedDescription)")
                    } else {
                        print("H5 return result: \(String(describing: result))")
                    }
                }
            }
        } catch {
            print("Failed to construct H5 call message: \(error.localizedDescription)")
        }
    }
    
    // MARK: - Clean up resources
    func cleanup() {
        webView?.configuration.userContentController.removeScriptMessageHandler(forName: "agentWebBridge")
        print("WebViewBridge resources cleaned up")
    }
    
    deinit {
        cleanup()
    }
}

// MARK: - WKScriptMessageHandler
extension WebViewBridge: WKScriptMessageHandler {
    func userContentController(_ userContentController: WKUserContentController, didReceive message: WKScriptMessage) {
        guard message.name == "agentWebBridge",
              let messageBody = message.body as? String else {
            print("Received invalid JavaScript message")
            return
        }
        
        print("H5 calling native: \(messageBody)")
        
        do {
            guard let data = messageBody.data(using: .utf8),
                  let jsonObject = try JSONSerialization.jsonObject(with: data, options: []) as? [String: Any],
                  let eventType = jsonObject["eventType"] as? String else {
                print("Cannot parse H5 message")
                return
            }
            
            let eventData = jsonObject["data"] as? [String: Any] ?? [:]
            
            // Dispatch handling based on event type
            DispatchQueue.main.async { [weak self] in
                guard let self = self else { return }
                
                switch eventType {
                case WebViewBridge.EVENT_CLICK:
                    self.delegate?.onClickEvent(data: eventData)
                    
                case WebViewBridge.EVENT_MESSAGE:
                    self.delegate?.onMessageEvent(data: eventData)
                    
                default:
                    print("Unhandled event type: \(eventType)")
                    self.delegate?.onUnhandledEvent(eventType: eventType, data: eventData)
                }
            }
            
        } catch {
            print("Error parsing H5 message: \(error.localizedDescription)")
        }
    }
}

