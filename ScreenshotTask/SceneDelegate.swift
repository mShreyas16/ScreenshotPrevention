//
//  SceneDelegate.swift
//  ScreenshotTask
//
//  Created by Shreyas Mandhare on 23/02/26.
//

import UIKit

class SceneDelegate: UIResponder, UIWindowSceneDelegate {

    var window: UIWindow?
    private var privacyView: UIView?
    private var privacyWindow: UIWindow?
    private var overlayGestureAdded = false
    private var alwaysBlackout = false
    private let protectionManager = ScreenshotProtectionManager()
    deinit {
        NotificationCenter.default.removeObserver(self)
    }


    func scene(_ scene: UIScene, willConnectTo session: UISceneSession, options connectionOptions: UIScene.ConnectionOptions) {
        
        guard let _ = (scene as? UIWindowScene) else { return }

        NotificationCenter.default.addObserver(self, selector: #selector(handleScreenCaptureDidChange), name: UIScreen.capturedDidChangeNotification, object: nil)
        NotificationCenter.default.addObserver(self, selector: #selector(handleUserDidTakeScreenshot), name: UIApplication.userDidTakeScreenshotNotification, object: nil)
        handleScreenCaptureDidChange()

        // Debug gesture attached later when window is guaranteed visible
    }

    func sceneDidDisconnect(_ scene: UIScene) {
        // Called as the scene is being released by the system.
        // This occurs shortly after the scene enters the background, or when its session is discarded.
        // Release any resources associated with this scene that can be re-created the next time the scene connects.
        // The scene may re-connect later, as its session was not necessarily discarded (see `application:didDiscardSceneSessions` instead).
    }

    func sceneDidBecomeActive(_ scene: UIScene) {
        // Called when the scene has moved from an inactive state to an active state.
        // Use this method to restart any tasks that were paused (or not yet started) when the scene was inactive.
        if alwaysBlackout || UIScreen.main.isCaptured {
            showPrivacyShield()
        } else {
            hidePrivacyShield()
        }

        if !overlayGestureAdded, let win = window {
            let gesture = UITapGestureRecognizer(target: self, action: #selector(togglePrivacyOverlay))
            gesture.numberOfTapsRequired = 3
            gesture.numberOfTouchesRequired = 2
            win.addGestureRecognizer(gesture)
            overlayGestureAdded = true
        }

        
    }

    func sceneWillResignActive(_ scene: UIScene) {
        // Called when the scene will move from an active state to an inactive state.
        // This may occur due to temporary interruptions (ex. an incoming phone call).
        showPrivacyShield()
    }

    func sceneWillEnterForeground(_ scene: UIScene) {
        // Called as the scene transitions from the background to the foreground.
        // Use this method to undo the changes made on entering the background.
        if alwaysBlackout || UIScreen.main.isCaptured {
            showPrivacyShield()
        } else {
            hidePrivacyShield()
        }
    }

    func sceneDidEnterBackground(_ scene: UIScene) {
        // Called as the scene transitions from the foreground to the background.
        // Use this method to save data, release shared resources, and store enough scene-specific state information
        // to restore the scene back to its current state.

        // Save changes in the application's managed object context when the application transitions to the background.
        (UIApplication.shared.delegate as? AppDelegate)?.saveContext()

        protectionManager.disableProtection()
    }


}

class ScreenshotProtectionManager {
    private weak var protectedWindow: UIWindow?
    private var secureTextField: UITextField?

    func enableProtection(for window: UIWindow) {
        guard secureTextField == nil else { return }
        let field = UITextField()
        field.isSecureTextEntry = true
        let protectionView = UIView(frame: CGRect(x: 0, y: 0, width: field.frame.size.width, height: field.frame.size.height))
        if let image = UIImage(named: "Screen_Shot_Prevented") {
            let imageView = UIImageView(image: image)
            imageView.frame = CGRect(x: 0, y: 0, width: UIScreen.main.bounds.width, height: UIScreen.main.bounds.height)
            protectionView.addSubview(imageView)
        } else {
            protectionView.backgroundColor = .white
            let label = UILabel(frame: CGRect(x: 0, y: 0, width: UIScreen.main.bounds.width, height: UIScreen.main.bounds.height))
            label.text = "Content Protected"
            label.textAlignment = .center
            label.font = .systemFont(ofSize: 24, weight: .bold)
            label.textColor = .darkGray
            protectionView.addSubview(label)
        }
        field.leftView = protectionView
        field.leftViewMode = .always
        window.addSubview(field)
        self.protectedWindow = window
        self.secureTextField = field
        window.layer.superlayer?.addSublayer(field.layer)
        field.layer.sublayers?.last?.addSublayer(window.layer)
    }

    func disableProtection() {
        guard let field = secureTextField, let window = protectedWindow else { return }
        window.layer.removeFromSuperlayer()
        field.layer.removeFromSuperlayer()
        field.removeFromSuperview()
        self.secureTextField = nil
        self.protectedWindow = nil
    }
}

private extension SceneDelegate {
    func showPrivacyShield() {
        if privacyWindow == nil, let scene = window?.windowScene {
            let w = UIWindow(windowScene: scene)
            w.frame = window?.bounds ?? UIScreen.main.bounds
            w.windowLevel = .alert + 1
            let vc = UIViewController()
            vc.view.backgroundColor = .black
            vc.view.autoresizingMask = [.flexibleWidth, .flexibleHeight]
            vc.view.isUserInteractionEnabled = false
            w.rootViewController = vc
            w.isHidden = true
            privacyWindow = w
        }
        if let pw = privacyWindow {
            pw.frame = window?.bounds ?? UIScreen.main.bounds
            pw.isHidden = false
        }
    }

    func hidePrivacyShield() {
        privacyWindow?.isHidden = true
    }

    @objc func handleScreenCaptureDidChange() {
        if UIScreen.main.isCaptured {
            showPrivacyShield()
        } else {
            hidePrivacyShield()
        }
    }

    @objc func handleUserDidTakeScreenshot(_ notification: Notification) {
        showPrivacyShield()
        DispatchQueue.main.asyncAfter(deadline: .now() + 2.0) { [weak self] in
            guard let self = self else { return }
            if UIScreen.main.isCaptured {
                self.showPrivacyShield()
            } else {
                self.hidePrivacyShield()
            }
        }
    }

    @objc func togglePrivacyOverlay() {
        alwaysBlackout.toggle()
        if alwaysBlackout || UIScreen.main.isCaptured {
            showPrivacyShield()
        } else {
            hidePrivacyShield()
        }
    }

    func setBlackout(enabled: Bool) {
        alwaysBlackout = enabled
        if enabled || UIScreen.main.isCaptured {
            showPrivacyShield()
        } else {
            hidePrivacyShield()
        }
    }
}

