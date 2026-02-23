//
//  ViewController.swift
//  ScreenshotTask
//
//  Created by Shreyas Mandhare on 23/02/26.
//

import UIKit

class ViewController: UIViewController {
    private let protectionManager = ScreenshotProtectionManager()

    override func viewDidLoad() {
        super.viewDidLoad()
        
        
        
        
    }

    override func viewWillAppear(_ animated: Bool) {
        super.viewWillAppear(animated)
        if let window = view.window {
            protectionManager.enableProtection(for: window)
        }
    }

    override func viewDidAppear(_ animated: Bool) {
        super.viewDidAppear(animated)
        if let window = view.window {
            protectionManager.enableProtection(for: window)
        }
    }

    override func viewWillDisappear(_ animated: Bool) {
        super.viewWillDisappear(animated)
        protectionManager.disableProtection()
    }


}

