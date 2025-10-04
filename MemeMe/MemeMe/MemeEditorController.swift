//
//  MemeEditorController.swift
//  MemeMe
//
//  Created by kai on 26/5/24.
//

import UIKit

class MemeEditorController: UIViewController, UIImagePickerControllerDelegate, UINavigationControllerDelegate, UITextFieldDelegate {

    @IBOutlet weak var imagePickerview: UIImageView!
    @IBOutlet weak var fromAlbum: UIBarButtonItem!
    @IBOutlet weak var fromCamera: UIBarButtonItem!
    @IBOutlet weak var shareButton: UIBarButtonItem!
    @IBOutlet weak var cancelButton: UIBarButtonItem!
    @IBOutlet weak var bottomTextField: UITextField!
    @IBOutlet weak var topTextField: UITextField!
    @IBOutlet weak var bottomToolbar: UIToolbar!
    @IBOutlet weak var topToolbar: UIToolbar!
    var memed = [MemeModel]()
    
    enum ButtonType {
        case album, camera
    }
    
    override func viewDidLoad() {
        super.viewDidLoad()
        initializeTextField(topTextField, "TOP")
        initializeTextField(bottomTextField, "BOTTOM")
        initializeImagePickerView(imagePickerview)
        shareButton.isEnabled = false
        cancelButton.isEnabled = true
    }
    
    override func viewWillAppear(_ animated: Bool) {
        super.viewWillAppear(animated)
        #if targetEnvironment(simulator)
            fromCamera.isEnabled =  false
        #else
            fromCamera.isEnabled = UIImagePickerController.isSourceTypeAvailable(.camera)
        #endif
        subscribeToKeyboardNotifications()
    }
    
    override func viewWillDisappear(_ animated: Bool) {
        super.viewWillDisappear(animated)
        unsubscribeFromKeyboardNotifications()
    }
    
    @IBAction func pickAnImageFromAlbum(_ sender: Any) {
        configurePickImage(.album)
    }
    
    @IBAction func pickAnImageFromCamera(_ sender: Any) {
        configurePickImage(.camera)
    }
    
    @IBAction func shareMeme(_ sender: Any) {
        let memedImage = generateMemedImage()
        let activityViewController = UIActivityViewController(activityItems: [memedImage], applicationActivities: nil)
        
        activityViewController.completionWithItemsHandler = { (type, completed, items, error) in
            if completed {
                self.save()
                self.dismissMemeEditor()
            }
        }
        activityViewController.popoverPresentationController?.sourceView = self.view
        present(activityViewController, animated: true, completion: nil )
    }
    
    @IBAction func cancelMeme(_ sender: Any) {
        initializeTextField(topTextField, "TOP")
        initializeTextField(bottomTextField, "BOTTOM")
        initializeImagePickerView(imagePickerview)
        dismissMemeEditor()
    }
    
    // MARK: Setting ImagePicker type
    func configurePickImage(_ type: ButtonType) {
        let imagePicker = UIImagePickerController()
        imagePicker.sourceType = switch type {
        case .album:
            UIImagePickerController.SourceType.photoLibrary
        case .camera:
            UIImagePickerController.SourceType.camera
        }
        imagePicker.delegate = self
        present(imagePicker, animated: true, completion: nil)
    }
    
    func imagePickerController(_ picker: UIImagePickerController, didFinishPickingMediaWithInfo info: [UIImagePickerController.InfoKey : Any]) {
        // Presenting the image to Image PickerView
        let image = info[UIImagePickerController.InfoKey.originalImage] as? UIImage
        imagePickerview.image = image
        // Enable share button when image was presented
        shareButton.isEnabled = true
        dismiss(animated: true, completion: nil)
    }
    
    func imagePickerControllerDidCancel(_ picker: UIImagePickerController) {
        dismiss(animated: true, completion: nil)
    }
    
    // MARK: Setting default ImagePickerView Attributes
    func initializeImagePickerView(_ imagePickerView: UIImageView) {
        imagePickerView.image = nil
        imagePickerview.backgroundColor = UIColor.black
    }
    
    // MARK: Setting default TextField Attributes
    func initializeTextField(_ uiTextField: UITextField, _ content: String) {
        let memeTextAttributes: [NSAttributedString.Key: Any] = [
            NSAttributedString.Key.strokeColor: UIColor.black,
            NSAttributedString.Key.foregroundColor: UIColor.white,
            NSAttributedString.Key.font: UIFont(name: "HelveticaNeue-CondensedBlack", size: 40)!,
            NSAttributedString.Key.strokeWidth:  -1
        ]
        uiTextField.defaultTextAttributes = memeTextAttributes
        uiTextField.textAlignment = .center
        uiTextField.autocapitalizationType = .allCharacters
        uiTextField.adjustsFontSizeToFitWidth = true
        uiTextField.minimumFontSize = 20.0
        uiTextField.text = content
        uiTextField.delegate = self
        
    }
    
    func textFieldDidBeginEditing(_ textField: UITextField) {
        // Setting topTextField is 1, bottomTextField is 2
        switch textField.tag {
        case 1:
            topTextField.text = ""
        case 2:
            bottomTextField.text = ""
        default:
            NSLog("No case statement for %@", [textField .description])
        }
    }
    
    func textFieldShouldReturn(_ textField: UITextField) -> Bool {
        textField.resignFirstResponder()
        return true
    }
    
    func subscribeToKeyboardNotifications() {
        
        NotificationCenter.default.addObserver(self, selector: #selector(keyboardWillShow(_:)), name: UIResponder.keyboardWillShowNotification, object: nil)
        NotificationCenter.default.addObserver(self, selector: #selector(keyboardWillHide(_:)), name: UIResponder.keyboardWillHideNotification, object: nil)
    }

    func unsubscribeFromKeyboardNotifications() {
        
        NotificationCenter.default.removeObserver(self, name: UIResponder.keyboardWillShowNotification, object: nil)
        NotificationCenter.default.removeObserver(self, name: UIResponder.keyboardWillHideNotification, object: nil)
    }
    
    // MARK: modify showing keyboard frame
    @objc func keyboardWillShow(_ notification:Notification) {
        
        guard let userInfo = notification.userInfo,
              let keyboardSize = userInfo[UIResponder.keyboardFrameEndUserInfoKey] as? NSValue, // of CGRect
              let currentTextField = UIResponder.currentFirst() as? UITextField else {return}
        
        let keyboardTopY = keyboardSize.cgRectValue.origin.y
        let convertedTextFieldFrame = view.convert(currentTextField.frame, from: currentTextField.superview)
        let textFieldBottomY = convertedTextFieldFrame.origin.y + convertedTextFieldFrame.size.height

        // If textField bottom is below keyboard bottom - bump the frame up
        if textFieldBottomY > keyboardTopY {
            let textBoxY = convertedTextFieldFrame.origin.y
                let newFrameY = (textBoxY - keyboardTopY / 2) * -1
                view.frame.origin.y = newFrameY
        }
    }
    
    @objc func keyboardWillHide(_ notification:Notification) {
        
        view.frame.origin.y = 0
    }
    
    func save() {
        let meme = MemeModel(topTextField: topTextField.text ?? "", bottomTextField: bottomTextField.text ?? "", originalImg: imagePickerview.image!, memedImg: generateMemedImage())
        let appDelegate = UIApplication.shared.delegate as! AppDelegate
        appDelegate.memes.append(meme)
    }
    
    // MARK: Genenate MemedImage functions
    func generateMemedImage() -> UIImage {
        setShowingBothToolbar(false)
        // Render view to an image
        UIGraphicsBeginImageContext(self.view.frame.size)
        view.drawHierarchy(in: self.view.frame, afterScreenUpdates: true)
        let memedImage:UIImage = UIGraphicsGetImageFromCurrentImageContext()!
        UIGraphicsEndImageContext()
        setShowingBothToolbar(true)
        return memedImage
    }
    
    func setShowingBothToolbar(_ isShowingBothToolbar: Bool) {
        topToolbar.isHidden = !isShowingBothToolbar
        bottomToolbar.isHidden = !isShowingBothToolbar
    }
    
    // MARK: Dismiss memeEditor
    func dismissMemeEditor() {
        navigationController?.popViewController(animated: true)
        dismiss(animated: true, completion: nil)
    }
}

