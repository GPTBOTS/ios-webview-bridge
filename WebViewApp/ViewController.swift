//
//  ViewController.swift
//  WebViewApp
//
//  Main page controller, corresponds to Android's MainActivity
//

import UIKit

class ViewController: UIViewController {
    
    // MARK: - IBOutlets
    @IBOutlet weak var baseURLTextField: UITextField!
    @IBOutlet weak var tokenTextField: UITextField!
    @IBOutlet weak var goButton: UIButton!
    
    // MARK: - Constants
    private let baseURL = "https://gptbots-auto.qa.jpushoa.com/space/h5/home"
    private let defaultAiToken = "YOUR_AI_TOKEN"
    
    // MARK: - Lifecycle
    override func viewDidLoad() {
        super.viewDidLoad()
        setupUI()
        requestPermissions()
    }
    
    // MARK: - UI Setup
    private func setupUI() {
        title = "WebView App"
        
        // Set background color
        view.backgroundColor = UIColor.systemBackground
        
        // Set BaseURL text field style
        baseURLTextField.placeholder = "Enter BaseURL (optional, default URL will be used if empty)"
        baseURLTextField.borderStyle = .roundedRect
        baseURLTextField.font = UIFont.systemFont(ofSize: 14)
        baseURLTextField.textAlignment = .left
        baseURLTextField.clearButtonMode = .whileEditing
        baseURLTextField.returnKeyType = .next
        baseURLTextField.delegate = self
        baseURLTextField.keyboardType = .URL
        baseURLTextField.autocapitalizationType = .none
        baseURLTextField.autocorrectionType = .no
        
        // Set AiToken text field style
        tokenTextField.placeholder = "Enter AiToken (optional)"
        tokenTextField.borderStyle = .roundedRect
        tokenTextField.font = UIFont.systemFont(ofSize: 16)
        tokenTextField.textAlignment = .center
        tokenTextField.clearButtonMode = .whileEditing
        tokenTextField.returnKeyType = .go
        tokenTextField.delegate = self
        
        // Set button style
        goButton.setTitle("Enter", for: .normal)
        goButton.backgroundColor = UIColor.systemBlue
        goButton.setTitleColor(.white, for: .normal)
        goButton.layer.cornerRadius = 12
        goButton.layer.shadowColor = UIColor.systemBlue.cgColor
        goButton.layer.shadowOffset = CGSize(width: 0, height: 2)
        goButton.layer.shadowRadius = 4
        goButton.layer.shadowOpacity = 0.3
        goButton.titleLabel?.font = UIFont.systemFont(ofSize: 18, weight: .medium)
        
        // Add button tap event
        goButton.addTarget(self, action: #selector(goButtonTapped), for: .touchUpInside)
        
        // Add button press effects
        goButton.addTarget(self, action: #selector(buttonTouchDown), for: .touchDown)
        goButton.addTarget(self, action: #selector(buttonTouchUp), for: [.touchUpInside, .touchUpOutside, .touchCancel])
        
        print("UI setup completed")
    }
    
    // MARK: - Button Animation Effects
    @objc private func buttonTouchDown() {
        UIView.animate(withDuration: 0.1) {
            self.goButton.transform = CGAffineTransform(scaleX: 0.95, y: 0.95)
            self.goButton.alpha = 0.8
        }
    }
    
    @objc private func buttonTouchUp() {
        UIView.animate(withDuration: 0.1) {
            self.goButton.transform = CGAffineTransform.identity
            self.goButton.alpha = 1.0
        }
    }
    
    // MARK: - Permission Requests
    private func requestPermissions() {
        // Permission requests in iOS are triggered automatically when needed, here we mainly do preparation work
        print("Preparing permission request handling")
    }
    
    // MARK: - URL Validation
    private func isValidURL(_ urlString: String) -> Bool {
        // Check if empty
        guard !urlString.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty else {
            return false
        }
        
        // Check if it starts with http:// or https://
        let trimmedURL = urlString.trimmingCharacters(in: .whitespacesAndNewlines)
        guard trimmedURL.lowercased().hasPrefix("http://") || trimmedURL.lowercased().hasPrefix("https://") else {
            return false
        }
        
        // Use URL class for further validation
        guard let url = URL(string: trimmedURL), 
              let scheme = url.scheme,
              (scheme == "http" || scheme == "https"),
              let host = url.host,
              !host.isEmpty else {
            return false
        }
        
        return true
    }
    
    private func validateAndGetBaseURL() -> String {
        let inputURL = baseURLTextField.text?.trimmingCharacters(in: .whitespacesAndNewlines) ?? ""
        
        if isValidURL(inputURL) {
            print("Using user-entered BaseURL: \(inputURL)")
            return inputURL
        } else {
            if !inputURL.isEmpty {
                // Content entered but format incorrect, show prompt
                showURLValidationAlert()
            }
            print("Using default BaseURL: \(baseURL)")
            return baseURL
        }
    }
    
    private func showURLValidationAlert() {
        let alert = UIAlertController(
            title: "URL Format Error", 
            message: "Please enter a valid URL address (must start with http:// or https://), or leave blank to use the default address", 
            preferredStyle: .alert
        )
        
        alert.addAction(UIAlertAction(title: "OK", style: .default) { _ in
            // Focus on BaseURL input field
            self.baseURLTextField.becomeFirstResponder()
        })
        
        alert.addAction(UIAlertAction(title: "Use Default", style: .cancel) { _ in
            // Clear input field and use default URL
            self.baseURLTextField.text = ""
            self.proceedWithValidatedURL()
        })
        
        present(alert, animated: true)
    }
    
    private func proceedWithValidatedURL() {
        let validatedBaseURL = validateAndGetBaseURL()
        var aiToken = tokenTextField.text?.trimmingCharacters(in: .whitespacesAndNewlines) ?? ""
        
        // If input is empty, use the default AiToken
        if aiToken.isEmpty {
            aiToken = defaultAiToken
        }
        
        // Build complete URL
        let fullURL = "\(validatedBaseURL)?AiToken=\(aiToken)"
        
        print("Preparing to navigate to WebView page, URL: \(fullURL)")
        
        // Navigate to WebView page
        let storyboard = UIStoryboard(name: "Main", bundle: nil)
        if let webViewController = storyboard.instantiateViewController(withIdentifier: "WebViewController") as? WebViewController {
            webViewController.urlString = fullURL
            navigationController?.pushViewController(webViewController, animated: true)
        } else {
            // If failed to get from Storyboard, create directly
            let webViewController = WebViewController()
            webViewController.urlString = fullURL
            navigationController?.pushViewController(webViewController, animated: true)
        }
    }
    
    // MARK: - Button Events
    @objc private func goButtonTapped() {
        let inputURL = baseURLTextField.text?.trimmingCharacters(in: .whitespacesAndNewlines) ?? ""
        
        // If URL is entered but format is incorrect, show warning and stop
        if !inputURL.isEmpty && !isValidURL(inputURL) {
            showURLValidationAlert()
            return
        }
        
        // URL validation passed, continue execution
        proceedWithValidatedURL()
    }
    
    // MARK: - Text Field Delegate (Optional)
    override func touchesBegan(_ touches: Set<UITouch>, with event: UIEvent?) {
        view.endEditing(true) // Dismiss keyboard when tapping empty space
    }
}

// MARK: - UITextFieldDelegate
extension ViewController: UITextFieldDelegate {
    func textFieldShouldReturn(_ textField: UITextField) -> Bool {
        if textField == baseURLTextField {
            // When pressing enter in BaseURL input field, jump to AiToken input field
            tokenTextField.becomeFirstResponder()
        } else if textField == tokenTextField {
            // When pressing enter in AiToken input field, execute navigation
            textField.resignFirstResponder()
            goButtonTapped()
        }
        return true
    }
    
    func textFieldDidEndEditing(_ textField: UITextField) {
        if textField == baseURLTextField {
            // Real-time validation of BaseURL format
            let inputURL = textField.text?.trimmingCharacters(in: .whitespacesAndNewlines) ?? ""
            if !inputURL.isEmpty && !isValidURL(inputURL) {
                // Set red border to indicate error
                textField.layer.borderColor = UIColor.systemRed.cgColor
                textField.layer.borderWidth = 1.0
            } else {
                // Clear error style
                textField.layer.borderColor = UIColor.clear.cgColor
                textField.layer.borderWidth = 0
            }
        }
    }
    
    func textFieldDidBeginEditing(_ textField: UITextField) {
        // Clear error style when starting to edit
        textField.layer.borderColor = UIColor.clear.cgColor
        textField.layer.borderWidth = 0
    }
}

