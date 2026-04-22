//
//   UIView+ParentVC.swift
//  Jarvis
//
//  Created by Deepanshi Verma on 12/08/25.
//

import Foundation
import UIKit

extension UIView {
    var parentViewController: UIViewController? {
        var parentResponder: UIResponder? = self
        while let responder = parentResponder {
            if let viewController = responder as? UIViewController {
                return viewController
            }
            parentResponder = responder.next
        }
        return nil
    }
}

extension UIViewController {
    func showBackConfirmationPopup(
        message: String,
        onSave: @escaping () -> Void
    ) {

        let alert = UIAlertController(
            title: "Save Changes?",
            message: message,
            preferredStyle: .alert
        )

        let saveAction = UIAlertAction(title: "Save", style: .default) { _ in
            onSave()
        }

        let discardAction = UIAlertAction(title: "Discard", style: .destructive) { [weak self] _ in
            self?.navigationController?.popViewController(animated: true)
        }

        let cancelAction = UIAlertAction(title: "Cancel", style: .cancel)

        alert.addAction(saveAction)
        alert.addAction(discardAction)
        alert.addAction(cancelAction)

        self.present(alert, animated: true)
    }
}
