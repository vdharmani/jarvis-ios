//
//  CaloriesTakeVC.swift
//  Jarvis
//
//  Created by dr mac on 27/01/25.
//

import UIKit
import DGCharts

class CaloriesTakeVC: UIViewController {
    @IBOutlet weak var dayView: UIView!
    @IBOutlet weak var tableHeigtConst: NSLayoutConstraint!
    @IBOutlet weak var dailyAverageTable: UITableView!
    @IBOutlet weak var daysTableView: UITableView!
    @IBOutlet weak var calorieBarChart: BarChartView!
    @IBOutlet weak var daysLbl: UILabel!
    @IBOutlet weak var calorieConsumeLbl: UILabel!
    @IBOutlet weak var calorieBarCircle: JKCircleView!
    @IBOutlet weak var calorieTopLbl: UILabel!
    @IBOutlet weak var goalDecrementBtn: UIButton!
    @IBOutlet weak var goalIncrementBtn: UIButton!
    @IBOutlet weak var updateCurrentStatusView: UIView!
    @IBOutlet weak var currentCaloriesTxtFld: UITextField!
    @IBOutlet weak var goalCaloriesTxtFld: UITextField!
    @IBOutlet weak var currentDecrementBtn: UIButton!
    @IBOutlet weak var currentIncrementBtn: UIButton!
    
    var stepsTrackerVM:StepsTrackerVM?
    var graphDataArray: [GraphDatum]?
    var weeklyEntriesData: [WeeklyEntriesData]?
    var fitnessTrackerArray: [FitnessTrackerData]?

    var stepsData : FitnessTrackerData?
    
    let customRed = UIColor(red: 224/255, green: 27/255, blue: 37/255, alpha: 1.0)
    var daysArray = ["7 Days","30 Days","90 Days","365 Days"]
    private let caloriesMinLimit:Int = HealthKitManager.shared.limit(for: .calories).min
    private let caloriesMaxLimit:Int = HealthKitManager.shared.limit(for: .calories).max
    
    var goalCaloriesValue:Int = 2000 {
        didSet {
            self.goalCaloriesTxtFld.text = "\(self.goalCaloriesValue)"
            self.updateCalorieCircle()
        }
    }
    
    
    var currentGoalStatus:Int = 0 {
        didSet {
            self.calorieConsumeLbl.text = "\(self.currentGoalStatus)"
            self.currentCaloriesTxtFld.text = "\(self.currentGoalStatus)"
            let calories = "\(self.currentGoalStatus) calories"
            let fullText = "You have eaten \(calories) of today"
            let attributedText = NSMutableAttributedString(string: fullText)
            
            attributedText.addAttribute(.foregroundColor, value: customRed, range: (fullText as NSString).range(of: calories))
            attributedText.addAttribute(.foregroundColor, value: UIColor.white, range: (fullText as NSString).range(of: "You have eaten "))
            attributedText.addAttribute(.foregroundColor, value: UIColor.white, range: (fullText as NSString).range(of: " of today"))
            self.calorieTopLbl.attributedText = attributedText
            self.updateCalorieCircle()
        }
    }
    
    var stepTimer: Timer?
    var stepChangeDirection: Int = 0
    
    override func viewDidLoad() {
        super.viewDidLoad()
        self.updateCurrentStatusView.isHidden = HealthKitManager.shared.isDietaryEnergyConsumedAuthorized() == true
        self.goalCaloriesTxtFld.delegate = self
        self.currentCaloriesTxtFld.delegate = self
        self.daysTableView.delegate = self
        self.daysTableView.dataSource = self
        self.daysTableView.register(UINib(nibName: "StepsDaysTableCell", bundle: nil), forCellReuseIdentifier: "StepsDaysTableCell")
        self.dailyAverageTable.delegate = self
        self.dailyAverageTable.dataSource = self
        self.dailyAverageTable.register(UINib(nibName: "DailyAverageTableCell", bundle: nil), forCellReuseIdentifier: "DailyAverageTableCell")
        self.calorieBarCircle.animationDuration = 3
        self.calorieBarCircle.lineWidth = 10
        self.calorieConsumeLbl.font = UIFont(name: "Nunito-Bold", size: 30)
        self.stepsTrackerVM = StepsTrackerVM(observer: self)
        
        
        let incrementLongPress = UILongPressGestureRecognizer(target: self, action: #selector(self.handleGoalStepLongPress(_:)))
        incrementLongPress.minimumPressDuration = 0.5
        self.goalIncrementBtn.addGestureRecognizer(incrementLongPress)
        let decrementLongPress = UILongPressGestureRecognizer(target: self, action: #selector(self.handleGoalStepLongPress(_:)))
        decrementLongPress.minimumPressDuration = 0.5
        self.goalDecrementBtn.addGestureRecognizer(decrementLongPress)
        
        
        let incrementTodayLongPress = UILongPressGestureRecognizer(target: self, action: #selector(self.handleTodayStepLongPress(_:)))
        incrementTodayLongPress.minimumPressDuration = 0.5
        self.currentIncrementBtn.addGestureRecognizer(incrementTodayLongPress)
        let decrementTodayLongPress = UILongPressGestureRecognizer(target: self, action: #selector(self.handleTodayStepLongPress(_:)))
        decrementTodayLongPress.minimumPressDuration = 0.5
        self.currentDecrementBtn.addGestureRecognizer(decrementTodayLongPress)
        
        self.setDataOnView()
    }
    
    
    override func viewWillAppear(_ animated: Bool) {
        super.viewWillAppear(animated)
        self.stepsTrackerVM?.getFitnessDataByFitnessType(typeId: "3", type: "2", epochTime: "\(Int(Date().timeIntervalSince1970))")
    }
    
    @objc func handleGoalStepLongPress(_ gesture: UILongPressGestureRecognizer) {
        guard let button = gesture.view else { return }
        
        switch gesture.state {
        case .began:
            if button == self.goalIncrementBtn {
                self.stepChangeDirection = 100
            } else if button == self.goalDecrementBtn {
                self.stepChangeDirection = -100
            }
            self.stepTimer = Timer.scheduledTimer(timeInterval: 0.1, target: self, selector: #selector(self.changeGoalStepValue), userInfo: nil, repeats: true)
        case .ended, .cancelled, .failed:
            self.stepTimer?.invalidate()
            self.stepTimer = nil
            self.stepChangeDirection = 0
        default:
            break
        }
    }
    
    @objc func handleTodayStepLongPress(_ gesture: UILongPressGestureRecognizer) {
        guard let button = gesture.view else { return }
        
        switch gesture.state {
        case .began:
            if button == self.currentIncrementBtn {
                self.stepChangeDirection = 100
            } else if button == self.currentDecrementBtn {
                self.stepChangeDirection = -100
            }
            self.stepTimer = Timer.scheduledTimer(timeInterval: 0.1, target: self, selector: #selector(self.changeTodayStepValue), userInfo: nil, repeats: true)
        case .ended, .cancelled, .failed:
            self.stepTimer?.invalidate()
            self.stepTimer = nil
            self.stepChangeDirection = 0
        default:
            break
        }
    }
    
    
    @objc func changeGoalStepValue() {
        let currentValue = Int(self.goalCaloriesTxtFld.text ?? "0") ?? 0
        var newValue = currentValue + Int(self.stepChangeDirection)
        
        if newValue < self.caloriesMinLimit { newValue = self.caloriesMinLimit }
        if newValue > self.caloriesMaxLimit { newValue = self.caloriesMaxLimit }
        
        self.goalCaloriesValue = newValue
    }

    @objc func changeTodayStepValue() {
        let currentValue = Int(self.currentCaloriesTxtFld.text ?? "0") ?? 0
        var newValue = currentValue + Int(self.stepChangeDirection)
        
        if newValue < self.caloriesMinLimit { newValue = self.caloriesMinLimit }
        if newValue > self.caloriesMaxLimit { newValue = self.caloriesMaxLimit }
        
        self.currentGoalStatus = newValue
    }

    
    func setDataOnView(){
        self.bargraph(yValues: self.graphDataArray ?? [])
        self.currentGoalStatus = Int(self.stepsData?.currentValue?.value ?? "0") ?? 0
        self.goalCaloriesValue = Int(self.stepsData?.goal?.targetValue ?? "0") ?? 0
        self.updateCalorieCircle()
    }
    
    func updateCalorieCircle() {
        let current = CGFloat(self.currentGoalStatus)
        let goal = CGFloat(self.goalCaloriesValue)
        
        // Ensure the view is ready
        guard self.calorieBarCircle.bounds.width > 0 else { return }
        
        // If no goal or no sleep, hide the progress to avoid the "dot" artifact
        if goal <= 0 || current <= 0 {
            self.calorieBarCircle.circleLayer.isHidden = true
            self.calorieBarCircle.animateCircle(to: 0)
            return
        } else {
            self.calorieBarCircle.circleLayer.isHidden = false
        }
        
        self.calorieBarCircle.lineWidth = 10
        self.calorieBarCircle.trackColor = UIColor.darkGray.withAlphaComponent(0.3)
        self.calorieBarCircle.circleColor = self.customRed
        self.calorieBarCircle.animationDuration = 1.0 // Shorter duration feels more responsive
        
        let progress = max(0, min(current / goal, 1.0))
        self.calorieBarCircle.animateCircle(to: progress)
    }
    
    
    
    @IBAction func btnBack(_ sender: Any) {
        self.navigationController?.popViewController(animated: true)
    }
    
    func showBackConfirmationPopup() {
        self.callSaveCaloriesGoalAPI()
    }
    
    func callSaveCaloriesGoalAPI() {
        let dict = self.stepsData?.goal
        let currentTimestamp = Int(Date().timeIntervalSince1970)
        
        self.stepsTrackerVM?.setFitnessGoaltypeApi(
            type: String(dict?.type ?? 0),
            targetValue: goalCaloriesTxtFld.text ?? "0",
            epoch_Time: "\(currentTimestamp)",
            goal_date: dict?.goalDate ?? "",
            type_Id: String(dict?.typeID ?? 0),
            bmin: "",
            bmax: "",
            currentValue: self.currentCaloriesTxtFld.text ?? "0"
        )
    }
    
    @IBAction func btnDays(_ sender: Any) {
        self.daysTableView.isHidden.toggle()
        if self.daysTableView.isHidden {
            self.tableHeigtConst.constant = 0
            self.dayView.isHidden = true
        }else{
            self.tableHeigtConst.constant = 190
            self.dayView.isHidden = false
        }
    }
    
    @IBAction func btnIncrement(_ sender: Any) {
        let value = Int(self.goalCaloriesTxtFld.text ?? "0") ?? 0
        if value < caloriesMaxLimit {
            self.goalCaloriesValue = value + 1
        }
    }

    @IBAction func btnDecrement(_ sender: Any) {
        let value = Int(self.goalCaloriesTxtFld.text ?? "0") ?? 0
        if value > caloriesMinLimit {
            self.goalCaloriesValue = value - 1
        }
    }

    @IBAction func btnCurrentIncremnt(_ sender: Any) {
        let value = Int(self.currentCaloriesTxtFld.text ?? "0") ?? 0
        if value < caloriesMaxLimit {
            self.currentGoalStatus = value + 1
        }
    }

    @IBAction func btnCurrentDecrement(_ sender: Any) {
        let value = Int(self.currentCaloriesTxtFld.text ?? "0") ?? 0
        if value > caloriesMinLimit {
            self.currentGoalStatus = value - 1
        }
    }
    
    @IBAction func btnSaveAction(_ sender: Any) {
        if Int(self.goalCaloriesTxtFld.text ?? "0") == Int(self.stepsData?.goal?.targetValue ?? "0") && Int(self.currentCaloriesTxtFld.text ?? "0") == Int(self.stepsData?.currentValue?.value ?? "0") {
            self.navigationController?.popViewController(animated: true)
        } else {
            self.showBackConfirmationPopup()
        }
    }
    
}
//Mark- UITableDataSource & UItableDelegates

extension CaloriesTakeVC: UITableViewDelegate, UITableViewDataSource{
    func tableView(_ tableView: UITableView, numberOfRowsInSection section: Int) -> Int {
        if tableView == dailyAverageTable{
            return weeklyEntriesData?.count ?? 0
        }else{
            return daysArray.count
        }
    }
    
    func tableView(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> UITableViewCell {
        if tableView == dailyAverageTable{
            let cell = tableView.dequeueReusableCell(withIdentifier: "DailyAverageTableCell", for: indexPath) as! DailyAverageTableCell
            if (weeklyEntriesData?.count ?? 0) - 1 == indexPath.row {
                cell.hashLbl.isHidden = true
            }else{
                cell.hashLbl.isHidden = false
            }
            cell.daysLbl.text = weeklyEntriesData?[indexPath.row].weekDay
            cell.stepsLbl.text = "\(weeklyEntriesData?[indexPath.row].value ?? "") calories"
            return cell
        }else{
            let cell = tableView.dequeueReusableCell(withIdentifier: "StepsDaysTableCell", for: indexPath) as! StepsDaysTableCell
            cell.daysLbl.text = daysArray[indexPath.row]
            if indexPath.row == 3{
                cell.hashLbl.isHidden = true
            }else{
                cell.hashLbl.isHidden = false
            }
            return cell
        }
    }
    func tableView(_ tableView: UITableView, heightForRowAt indexPath: IndexPath) -> CGFloat {
        return 49
    }
    
    func tableView(_ tableView: UITableView, didSelectRowAt indexPath: IndexPath) {
        if tableView == daysTableView{
            self.daysLbl.text = daysArray[indexPath.row]
            self.daysTableView.isHidden = true
            self.tableHeigtConst.constant = 0
            self.dayView.isHidden = true
        }else{}
    }
    
}
extension CaloriesTakeVC :StepsTrackerProtocol{
    func setCurrentValueForGoalByTypeSuccess() {
        print("setCurrentValueForGoalByTypeSuccess")
    }
    
    func getFitnessDataByFitnessSuccess() {
        self.stepsData =  self.stepsTrackerVM?.GetFitnessDataType?.fitnessData
        self.setDataOnView()
        self.graphDataArray = self.stepsTrackerVM?.GetFitnessDataType?.graphData ?? []
        self.bargraph(yValues: graphDataArray ?? [])
        self.weeklyEntriesData = self.stepsTrackerVM?.GetFitnessDataType?.weeklyEntriesData ?? []
        self.dailyAverageTable.reloadData()
    }
    
    func StepsTrackerSuccess() {
        self.navigationController?.popViewController(animated: true)
    }
    
    func fitnessHomeDataSuccess() {
        self.fitnessTrackerArray = self.stepsTrackerVM?.fitnessTrackerList
    }
    
    func fitnessFilterGraphDaySuccess() {}
    
    func tokenNil() {
        self.sceneDelegate?.setRoot()
    }
}

extension CaloriesTakeVC{
    func bargraph(yValues: [GraphDatum]) {
        var salesEntries = [BarChartDataEntry]()
        var salesLabels = [String]()
        
        // Last 7 days including today
        let dateFormatter = DateFormatter()
        dateFormatter.dateFormat = "EEE" // Mon, Tue, etc.
        
        var last7DaysData: [(day: String, value: Double)] = []
        
        for i in (0...6).reversed() { // 0 = today
            if let date = Calendar.current.date(byAdding: .day, value: -i, to: Date()) {
                let dayStr = dateFormatter.string(from: date)
                
                // Find data for this day
                let value = Double(yValues.first(where: { ($0.x ?? "").lowercased().hasPrefix(dayStr.lowercased()) })?.y ?? "0") ?? 0.0
                last7DaysData.append((day: dayStr, value: value))
            }
        }
        
        // Prepare chart entries
        for (index, data) in last7DaysData.enumerated() {
            salesEntries.append(BarChartDataEntry(x: Double(index), y: data.value))
            salesLabels.append(data.day)
        }
        
        // Chart dataset
        let chartDataSet = BarChartDataSet(entries: salesEntries, label: "")
        chartDataSet.setColor(customRed)        // Your red color
        chartDataSet.drawValuesEnabled = false  // Hide values on top
        
        let chartData = BarChartData(dataSet: chartDataSet)
        chartData.barWidth = 0.3
        
        // Setup chart
        self.calorieBarChart.data = chartData
        self.calorieBarChart.legend.enabled = false
        self.calorieBarChart.isUserInteractionEnabled = false
        self.calorieBarChart.backgroundColor = UIColor(red: 73/255, green: 73/255, blue: 73/255, alpha: 1.0)
        self.calorieBarChart.cornerRadius = 10
        self.calorieBarChart.setExtraOffsets(left: 10, top: 20, right: 10, bottom: 20)
        self.calorieBarChart.renderer = RoundedBarChartRenderer(
            dataProvider: self.calorieBarChart,
            animator: self.calorieBarChart.chartAnimator,
            viewPortHandler: self.calorieBarChart.viewPortHandler
        )
        self.calorieBarChart.notifyDataSetChanged()
        
        // X Axis
        let xAxis = self.calorieBarChart.xAxis
        xAxis.valueFormatter = IndexAxisValueFormatter(values: salesLabels)
        xAxis.labelPosition = .bottom
        xAxis.granularity = 1
        xAxis.drawGridLinesEnabled = false
        xAxis.labelFont = .boldSystemFont(ofSize: 12)
        xAxis.labelTextColor = UIColor(white: 0.6, alpha: 1)
        xAxis.axisLineWidth = 1
        xAxis.axisLineColor = UIColor(white: 0.6, alpha: 1)
        xAxis.drawLabelsEnabled = true
        
        // Left Axis
        let leftAxis = self.calorieBarChart.leftAxis
        leftAxis.axisMinimum = 0
        let maxYValue = max(last7DaysData.map { $0.value }.max() ?? 0, Double(self.currentGoalStatus))
        leftAxis.axisMaximum = maxYValue
        leftAxis.labelCount = 5
        leftAxis.granularity = maxYValue / 5
        leftAxis.drawGridLinesEnabled = false
        leftAxis.labelFont = .boldSystemFont(ofSize: 12)
        leftAxis.labelTextColor = UIColor(white: 0.6, alpha: 1)
        
        self.calorieBarChart.rightAxis.enabled = false
    }

}
extension CaloriesTakeVC: UITextFieldDelegate {
    
    func textField(_ textField: UITextField,
                   shouldChangeCharactersIn range: NSRange,
                   replacementString string: String) -> Bool {
        
        if string.isEmpty { return true }
        
        // Allow only numbers
        if !CharacterSet.decimalDigits.isSuperset(of: CharacterSet(charactersIn: string)) {
            return false
        }
        
        return (Int((textField.text ?? "0") + string) ?? 0) <= self.caloriesMaxLimit

    }
    
    func textFieldDidEndEditing(_ textField: UITextField) {
        guard let value = Int(textField.text ?? "") else {
            textField.text = "\(caloriesMinLimit)"
            return
        }
        
        var finalValue = value
        
        if value < caloriesMinLimit {
            finalValue = caloriesMinLimit
        }
        else if value > caloriesMaxLimit {
            finalValue = caloriesMaxLimit
        }
        
        if textField == goalCaloriesTxtFld {
            self.goalCaloriesValue = finalValue
        } else {
            self.currentGoalStatus = finalValue
        }
    }
}
