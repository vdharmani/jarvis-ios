//
//  EditDeleteView.swift
//  Jarvis
//
//  Created by Deepanshi Verma on 12/08/25.
//
import UIKit
class EditDeleteView: UIView {
    
    private let editButton = UIButton(type: .system)
    private let deleteButton = UIButton(type: .system)
    private let mainView = UIView()
    private let lineView = UIView()
    private var position: CGPoint
    var callClosure : ((Int)->())?
    
    init(position: CGPoint) {
        self.position = position
        super.init(frame: .zero)
        setupView()
    }
    
    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }
    
     func setupView() {
        mainView.backgroundColor = UIColor(named: "edit_DelView")
        mainView.layer.cornerRadius = 10
        lineView.backgroundColor = UIColor(named: "sepaRator")
        lineView.frame = CGRect(origin: .zero, size: CGSize(width: 200, height: 1))
        editButton.setTitle("Edit", for: .normal)
        editButton.setTitleColor(.black, for: .normal)
        editButton.backgroundColor = .clear
        editButton.addTarget(self, action: #selector(editTapped), for: .touchUpInside)
        
        editButton.setImage(UIImage(named: "editProfile"), for: .normal)
        editButton.tintColor = .black
        editButton.contentHorizontalAlignment = .leading
        editButton.imageEdgeInsets = UIEdgeInsets(top: 0, left: 16, bottom: 0, right: 8)
        editButton.titleEdgeInsets = UIEdgeInsets(top: 0, left: 24, bottom: 0, right: 0)

        deleteButton.setTitle("Delete", for: .normal)
        deleteButton.setTitleColor(.red, for: .normal)
        deleteButton.backgroundColor = .clear
        deleteButton.addTarget(self, action: #selector(deleteTapped), for: .touchUpInside)
        
        deleteButton.setImage(UIImage(named: "trash"), for: .normal)
        deleteButton.tintColor = .red
        deleteButton.contentHorizontalAlignment = .leading
        deleteButton.imageEdgeInsets = UIEdgeInsets(top: 0, left: 16, bottom: 0, right: 8)
        deleteButton.titleEdgeInsets = UIEdgeInsets(top: 0, left: 24, bottom: 0, right: 0)
        addSubview(mainView)
        mainView.addSubview(editButton)
        mainView.addSubview(lineView)
        mainView.addSubview(deleteButton)
        self.frame.origin = position
        editButton.translatesAutoresizingMaskIntoConstraints = false
        deleteButton.translatesAutoresizingMaskIntoConstraints = false
        lineView.translatesAutoresizingMaskIntoConstraints = false
        mainView.translatesAutoresizingMaskIntoConstraints = false
        
        NSLayoutConstraint.activate([
            mainView.topAnchor.constraint(equalTo: topAnchor, constant: 5),
            mainView.leadingAnchor.constraint(equalTo: leadingAnchor, constant: 5),
            mainView.widthAnchor.constraint(equalToConstant: 200),
            mainView.heightAnchor.constraint(equalToConstant: 101),
            
            editButton.topAnchor.constraint(equalTo: mainView.topAnchor),
            editButton.leadingAnchor.constraint(equalTo: mainView.leadingAnchor),
            editButton.widthAnchor.constraint(equalTo: mainView.widthAnchor),
            editButton.heightAnchor.constraint(equalToConstant: 50),
            
            lineView.topAnchor.constraint(equalTo: editButton.bottomAnchor),
            lineView.leadingAnchor.constraint(equalTo: mainView.leadingAnchor),
            lineView.widthAnchor.constraint(equalTo: mainView.widthAnchor),
            lineView.heightAnchor.constraint(equalToConstant: 1),
            
            deleteButton.topAnchor.constraint(equalTo: lineView.bottomAnchor),
            deleteButton.leadingAnchor.constraint(equalTo: mainView.leadingAnchor),
            deleteButton.widthAnchor.constraint(equalTo: mainView.widthAnchor),
            deleteButton.heightAnchor.constraint(equalToConstant: 50)
        ])
    }
    
    @objc private func editTapped() {
        print("Edit button tapped")
        callClosure?(0)
        self.removeFromSuperview()
//        let vc = AddTaskVC()
//        self.editButton.window?.rootViewController?.present(vc, animated: true)
    }
    
    @objc private func deleteTapped() {
        print("Delete button tapped")
        callClosure?(1)
        self.removeFromSuperview()
//        let vc = Alert_DeleteVC()
//        self.deleteButton.window?.rootViewController?.present(vc, animated: true)
    }
    
    // Update position dynamically if needed
    func updatePosition(_ newPosition: CGPoint) {
        self.position = newPosition
        self.frame.origin = position
    }
}
