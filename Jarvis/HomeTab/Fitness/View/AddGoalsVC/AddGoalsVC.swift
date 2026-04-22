//
//  AddGoalsVC.swift
//  Jarvis
//
//  Created by dharmani on 29/01/26.
//

import UIKit

enum GoalType: Int {
    case step = 1
    case water
    case calories
    case weight
    case sleep
}

struct GoalLimit {
    let min: Int
    let max: Int
}


class AddGoalsVC: UIViewController {
    @IBOutlet weak var stepTxtFld: UITextField!
    @IBOutlet weak var waterTxtFld: UITextField!
    @IBOutlet weak var caloriesTxtFld: UITextField!
    @IBOutlet weak var weightTxtFld: UITextField!
    @IBOutlet weak var sleepTimeTxtFld: UITextField!
    @IBOutlet  var incrementBtn: [UIButton]!
    @IBOutlet  var decrementBtn: [UIButton]!
    
    var fitnessVM:FitnessVM?
    private var longPressTimer: Timer?
    private var currentLongPressButton: UIButton?
    
    override func viewDidLoad() {
        super.viewDidLoad()
        self.stepTxtFld.delegate = self
        self.waterTxtFld.delegate = self
        self.caloriesTxtFld.delegate = self
        self.weightTxtFld.delegate = self
        self.sleepTimeTxtFld.delegate = self
        self.fitnessVM = FitnessVM(delagate: self)
        self.fitnessVM?.getUSerFitnessHomeApi()
        self.incrementBtn.forEach { addLongPress(to: $0) }
        self.decrementBtn.forEach { addLongPress(to: $0) }
    }
    
    private func addLongPress(to button: UIButton) {
        let longPress = UILongPressGestureRecognizer(target: self, action: #selector(handleLongPress(_:)))
        longPress.minimumPressDuration = 0.4
        button.addGestureRecognizer(longPress)
    }
    
    @objc private func handleLongPress(_ gesture: UILongPressGestureRecognizer) {
        
        guard let button = gesture.view as? UIButton else { return }
        
        switch gesture.state {
            
        case .began:
            self.currentLongPressButton = button
            self.startTimer(for: button)
            
        case .ended, .cancelled, .failed:
            self.stopTimer()
            
        default:
            break
        }
    }
    
    private func startTimer(for button: UIButton) {
        self.longPressTimer?.invalidate()
        
        self.longPressTimer = Timer.scheduledTimer(withTimeInterval: 0.1, repeats: true) { [weak self] _ in
            self?.performAction(for: button)
        }
    }
    
    private func stopTimer() {
        self.longPressTimer?.invalidate()
        self.longPressTimer = nil
        self.currentLongPressButton = nil
    }
    
    private func performAction(for button: UIButton) {
        
        guard let type = GoalType(rawValue: button.tag),
              let textField = textField(for: button.tag),
              let value = Int(textField.text ?? "0") else { return }
        
        let range = HealthKitManager.shared.limit(for: type)
        
        if self.incrementBtn.contains(button) {
            if value < range.max {
                textField.text = "\(value + 1)"
            } else {
                self.stopTimer()
            }
        }
        
        if self.decrementBtn.contains(button) {
            if value > range.min {
                textField.text = "\(value - 1)"
            } else {
                self.stopTimer()
            }
        }
        
        //        updateButtonState(for: type)
    }
    
    
    
    
    @IBAction func saveBtnAction(_ sender: UIButton) {
        //        if (Int(self.stepTxtFld.text ?? "0") ?? 0) <= 0{
        //            NotificationAlert.notificationAlert(titles: ConstantStringMsg.dailyStepGoal)
        //        }
        //        else if (Int(self.waterTxtFld.text ?? "0") ?? 0) <= 0{
        //            NotificationAlert.notificationAlert(titles: ConstantStringMsg.dailyWaterIntakeGoal)
        //        }
        //        else  if (Int(self.caloriesTxtFld.text ?? "0") ?? 0) <= 0{
        //            NotificationAlert.notificationAlert(titles: ConstantStringMsg.dailyCalories)
        //        }
        //        else  if (Int(self.weightTxtFld.text ?? "0") ?? 0) <= 0{
        //            NotificationAlert.notificationAlert(titles: ConstantStringMsg.weightGoal)
        //        }
        //        else  if (Int(self.sleepTimeTxtFld.text ?? "0") ?? 0) <= 0{
        //            NotificationAlert.notificationAlert(titles: ConstantStringMsg.sleepGoal)
        //        }
        //        else{
        //            let todayDate = Date.getFormattedDate()
        //            self.fitnessVM?.setFitnessGoals(dict: FitnessModel(date: todayDate,epoch_time:"\(Int(Date().timeIntervalSince1970))",step_count: self.stepTxtFld.text ?? "0",water_intake: self.waterTxtFld.text ?? "0",calorie: self.caloriesTxtFld.text ?? "0", weight: self.weightTxtFld.text ?? "0",sleep_hours: self.sleepTimeTxtFld.text ?? "0"))
        //        }
        self.validateAndSave()
    }
    
    private func validateAndSave() {
        let validations: [(UITextField, GoalType, String)] = [
            (stepTxtFld, .step, ConstantStringMsg.dailyStepGoal),
            (waterTxtFld, .water, ConstantStringMsg.dailyWaterIntakeGoal),
            (caloriesTxtFld, .calories, ConstantStringMsg.dailyCalories),
            (weightTxtFld, .weight, ConstantStringMsg.weightGoal),
            (sleepTimeTxtFld, .sleep, ConstantStringMsg.sleepGoal)
        ]
        
        for (textField, type, message) in validations {
            let value = Int(textField.text ?? "0") ?? 0
            let range = HealthKitManager.shared.limit(for: type)
            
            if value < range.min || value > range.max {
                NotificationAlert.notificationAlert(
                    titles: "\(message) must be between \(range.min) and \(range.max)"
                )
                return
            }
        }
        
        self.saveGoals()
    }
    
    private func saveGoals() {
        let todayDate = Date.getFormattedDate()
        
        fitnessVM?.setFitnessGoals(
            dict: FitnessModel(
                date: todayDate,
                epoch_time: "\(Int(Date().timeIntervalSince1970))",
                step_count: stepTxtFld.text ?? "0",
                water_intake: waterTxtFld.text ?? "0",
                calorie: caloriesTxtFld.text ?? "0",
                weight: weightTxtFld.text ?? "0",
                sleep_hours: sleepTimeTxtFld.text ?? "0"
            )
        )
    }
    
    
    
    @IBAction func increaseBtnAction(_ sender: UIButton) {
        guard let type = GoalType(rawValue: sender.tag),
              let textField = textField(for: sender.tag),
              let value = Int(textField.text ?? "0") else { return }
        
        let range = HealthKitManager.shared.limit(for: type)
        
        if value < range.max {
            textField.text = "\(value + 1)"
        }
    }
    
    @IBAction func decreaseBtnAction(_ sender: UIButton) {
        guard let type = GoalType(rawValue: sender.tag),
              let textField = textField(for: sender.tag),
              let value = Int(textField.text ?? "0") else { return }
        
        let range = HealthKitManager.shared.limit(for: type)
        
        if value > range.min {
            textField.text = "\(value - 1)"
        }
    }
    
    private func textField(for tag: Int) -> UITextField? {
        switch tag {
        case 1:
            return self.stepTxtFld
        case 2:
            return self.waterTxtFld
        case 3:
            return self.caloriesTxtFld
        case 4:
            return self.weightTxtFld
        case 5:
            return self.sleepTimeTxtFld
        default:
            return nil
        }
    }
}

extension AddGoalsVC:FitnessProtocal{
    func getFitnessDataSuccessfully() {
        if let list = self.fitnessVM?.fitnessTrackerList, list.count > 5 {
            self.stepTxtFld.text = self.fitnessVM?.fitnessTrackerList?[0].goal?.targetValue ?? "0"
            self.waterTxtFld.text = self.fitnessVM?.fitnessTrackerList?[1].goal?.targetValue ?? "0"
            self.caloriesTxtFld.text = self.fitnessVM?.fitnessTrackerList?[2].goal?.targetValue ?? "0"
            self.weightTxtFld.text = self.fitnessVM?.fitnessTrackerList?[3].goal?.targetValue ?? "0"
            self.sleepTimeTxtFld.text = self.fitnessVM?.fitnessTrackerList?[5].goal?.targetValue ?? "0"
        }
    }
    
    func setGoalsSuccessfully() {
        DataManager.saveDailyGoals = true
        self.sceneDelegate?.setRoot()
    }
    
    func updateGoalsSuccessfully() {
        
    }
}

extension AddGoalsVC: UITextFieldDelegate {
    
    func textField(_ textField: UITextField,
                   shouldChangeCharactersIn range: NSRange,
                   replacementString string: String) -> Bool {
        
        // Allow backspace
        if string.isEmpty { return true }
        
        // Allow only digits
        if !CharacterSet.decimalDigits.isSuperset(of: CharacterSet(charactersIn: string)) {
            return false
        }
        
        let currentText = textField.text ?? ""
        guard let stringRange = Range(range, in: currentText) else { return false }
        
        let updatedText = currentText.replacingCharacters(in: stringRange, with: string)
        
        guard let value = Int(updatedText),
              let type = GoalType(rawValue: textField.tag) else {
            return false
        }
        
        let limitRange = HealthKitManager.shared.limit(for: type)
        
        // ❌ Block above max
        if value > limitRange.max {
            return false
        }
        
        // ❌ Block below min (only when user finishes entering full number)
        if updatedText.count >= "\(limitRange.min)".count && value < limitRange.min {
            return false
        }
        
        return true
    }
    
    func textFieldDidEndEditing(_ textField: UITextField) {
        guard let type = GoalType(rawValue: textField.tag),
              let value = Int(textField.text ?? "0") else {
            if let type = GoalType(rawValue: textField.tag){
                let range = HealthKitManager.shared.limit(for: type)
                textField.text = "\(range.min)"
            }
            return
        }
        
        let range = HealthKitManager.shared.limit(for: type)
        
        if value < range.min {
            textField.text = "\(range.min)"
        } else if value > range.max {
            textField.text = "\(range.max)"
        }
    }
}
