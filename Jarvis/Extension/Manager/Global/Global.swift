//
//  Global.swift
//  Hailup
//
//  Created by Dharmani Apps on 17/01/24.
//

import UIKit
import Foundation
import SVProgressHUD
import MobileCoreServices

class Global {
    
    static var shared = Global()
    
    func svprogressHudShow(view:UIViewController) -> Void{
        SVProgressHUD.setBackgroundColor(#colorLiteral(red: 0, green: 0, blue: 0, alpha: 0))
        SVProgressHUD.show()
        SVProgressHUD.setDefaultAnimationType(SVProgressHUDAnimationType.native)
        //        SVProgressHUD.setForegroundColor(colorsApp.appColor.bordercolor)
        SVProgressHUD.setDefaultMaskType(SVProgressHUDMaskType.clear)
        SVProgressHUD.setRingThickness(4)
        //
        DispatchQueue.main.async {
            view.view.isUserInteractionEnabled = false;
        }
    }
    
    func svprogressHudDismiss(view:UIViewController) -> Void{
        SVProgressHUD.dismiss();
        view.view.isUserInteractionEnabled = true;
    }
    
    func openCamera(view:UIViewController, picker: UIImagePickerController){
        //            alert.dismiss(animated: true, completion: nil)
        if(UIImagePickerController .isSourceTypeAvailable(.camera)){
            picker.sourceType = .camera
            picker.allowsEditing = true
            view.navigationController?.present(picker, animated: true)
        } else {
            let alertController: UIAlertController = {
                let controller = UIAlertController(title: "Warning", message: "You don't have camera", preferredStyle: .alert)
                let action = UIAlertAction(title: "OK", style: .default)
                controller.addAction(action)
                return controller
            }()
            view.navigationController?.present(picker, animated: true)
        }
    }
    func openGallery(view:UIViewController, picker: UIImagePickerController){
        //            alert.dismiss(animated: true, completion: nil)
        picker.sourceType = .photoLibrary
        picker.allowsEditing = true
        //            self.viewController!.present(picker, animated: true, completion: nil)
        view.navigationController?.present(picker, animated: true)
    }
    
    
    func openVideoCamera(view:UIViewController, picker: UIImagePickerController){
        //            alert.dismiss(animated: true, completion: nil)
        if(UIImagePickerController .isSourceTypeAvailable(.camera)){
            picker.sourceType = .camera
            picker.allowsEditing = false
            picker.mediaTypes = [kUTTypeMovie as String]
            view.navigationController?.present(picker, animated: true)
        } else {
            let alertController: UIAlertController = {
                let controller = UIAlertController(title: "Warning", message: "You don't have camera", preferredStyle: .alert)
                let action = UIAlertAction(title: "OK", style: .default)
                controller.addAction(action)
                return controller
            }()
            view.navigationController?.present(picker, animated: true)
        }
    }
    
    func openVideoGallery(view:UIViewController, picker: UIImagePickerController){
        //            alert.dismiss(animated: true, completion: nil)
        picker.sourceType = .photoLibrary
        picker.allowsEditing = true
        picker.mediaTypes = [kUTTypeMovie as String]
        //            self.viewController!.present(picker, animated: true, completion: nil)
        view.navigationController?.present(picker, animated: true)
    }
    
}



