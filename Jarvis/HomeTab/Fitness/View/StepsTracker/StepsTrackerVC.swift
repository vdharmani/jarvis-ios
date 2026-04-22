//
//  StepsTrackerVC.swift
//  Jarvis
//
//  Created by dr mac on 27/01/25.
//

import UIKit
import DGCharts

class StepsTrackerVC: UIViewController {
    @IBOutlet weak var stepCount: UILabel!
    @IBOutlet weak var dayView: UIView!
    @IBOutlet weak var dailyAvgTableView: UITableView!
    @IBOutlet weak var daysLbl: UILabel!
    @IBOutlet weak var daysHeightConstant: NSLayoutConstraint!
    @IBOutlet weak var daysTableView: UITableView!
    @IBOutlet weak var chartView: BarChartView!
    @IBOutlet weak var stepsCircleView: JKCircleView!
    @IBOutlet weak var stepsLbl: UILabel!
    @IBOutlet weak var goalStepTxtFld: UITextField!
    @IBOutlet weak var todayStepTxtFld: UITextField!
    @IBOutlet weak var updateCurrentStatusView: UIView!
    @IBOutlet weak var btnIncreaseGoal: UIButton!
    @IBOutlet weak var btnDecreaseGoal: UIButton!
    @IBOutlet weak var btnIncreaseTodayStep: UIButton!
    @IBOutlet weak var btnDecreaseTodayStep: UIButton!
    
    
    var stepsData : FitnessTrackerData?
    var stepsTrackerVM:StepsTrackerVM?
    var graphDataArray: [GraphDatum]?
    var weeklyEntriesData: [WeeklyEntriesData]?
    var fitnessTrackerArray: [FitnessTrackerData]?
    
    let customRed = UIColor(red: 224/255, green: 27/255, blue: 37/255, alpha: 1.0)
    var daysArray = ["7 Days","30 Days","90 Days","365 Days"]
    var stepTimer: Timer?
    var stepChangeDirection: Int = 0
    
    private let stepMinLimit = HealthKitManager.shared.limit(for: .step).min
    private let stepMaxLimit = HealthKitManager.shared.limit(for: .step).max
    
    var stepGoalValue = 8 {
        didSet {
            self.goalStepTxtFld.text = "\(self.stepGoalValue)"
            self.updateStepsCircleAnimation()
        }
    }
    
    
    var currentGoalStatus = 0 {
        didSet {
            self.stepCount.text = "\(self.currentGoalStatus)"
            self.todayStepTxtFld.text = "\(self.currentGoalStatus)"
            let steps = "\(self.currentGoalStatus) steps"
            let fullText = "You have walked \(steps) today"
            let attributedText = NSMutableAttributedString(string: fullText)
            
            attributedText.addAttribute(.foregroundColor, value: customRed, range: (fullText as NSString).range(of: steps))
            attributedText.addAttribute(.foregroundColor, value: UIColor.white, range: (fullText as NSString).range(of: "You have walked "))
            attributedText.addAttribute(.foregroundColor, value: UIColor.white, range: (fullText as NSString).range(of: " today"))
            self.stepsLbl.attributedText = attributedText
            self.updateStepsCircleAnimation()
        }
    }
    
    override func viewDidLoad() {
        super.viewDidLoad()
        self.updateCurrentStatusView.isHidden = HealthKitManager.shared.isStepCountAuthorized() == true
        self.goalStepTxtFld.delegate = self
        self.todayStepTxtFld.delegate = self
        self.stepsTrackerVM = StepsTrackerVM(observer: self)
        self.daysTableView.delegate = self
        self.daysTableView.dataSource = self
        self.daysTableView.register(UINib(nibName: "StepsDaysTableCell", bundle: nil), forCellReuseIdentifier: "StepsDaysTableCell")
        self.dailyAvgTableView.delegate = self
        self.dailyAvgTableView.dataSource = self
        self.dailyAvgTableView.register(UINib(nibName: "DailyAverageTableCell", bundle: nil), forCellReuseIdentifier: "DailyAverageTableCell")
        self.goalStepTxtFld.addTarget(self, action: #selector(self.stepTextChanged(_:)), for: .editingChanged)
        self.todayStepTxtFld.addTarget(self, action: #selector(self.stepTextChanged(_:)), for: .editingChanged)
        let incrementLongPress = UILongPressGestureRecognizer(target: self, action: #selector(self.handleGoalStepLongPress(_:)))
        incrementLongPress.minimumPressDuration = 0.5
        self.btnIncreaseGoal.addGestureRecognizer(incrementLongPress)
        let decrementLongPress = UILongPressGestureRecognizer(target: self, action: #selector(self.handleGoalStepLongPress(_:)))
        decrementLongPress.minimumPressDuration = 0.5
        self.btnDecreaseGoal.addGestureRecognizer(decrementLongPress)
        
        
        let incrementTodayLongPress = UILongPressGestureRecognizer(target: self, action: #selector(self.handleTodayStepLongPress(_:)))
        incrementTodayLongPress.minimumPressDuration = 0.5
        self.btnIncreaseTodayStep.addGestureRecognizer(incrementTodayLongPress)
        let decrementTodayLongPress = UILongPressGestureRecognizer(target: self, action: #selector(self.handleTodayStepLongPress(_:)))
        decrementTodayLongPress.minimumPressDuration = 0.5
        self.btnDecreaseTodayStep.addGestureRecognizer(decrementTodayLongPress)
        self.setDataOnView()
    }
    
    override func viewDidAppear(_ animated: Bool) {
        super.viewDidAppear(animated)
    }
    
    override func viewWillAppear(_ animated: Bool) {
        super.viewWillAppear(animated)
        self.stepsTrackerVM?.getFitnessDataByFitnessType(typeId: "1",type: "0",epochTime: "\(Int(Date().timeIntervalSince1970))")
    }
    
    
    @objc func handleGoalStepLongPress(_ gesture: UILongPressGestureRecognizer) {
        guard let button = gesture.view else { return }
        
        switch gesture.state {
        case .began:
            if button == self.btnIncreaseGoal {
                self.stepChangeDirection = 100
            } else if button == self.btnDecreaseGoal {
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
            if button == self.btnIncreaseTodayStep {
                self.stepChangeDirection = 100
            } else if button == self.btnDecreaseTodayStep {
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
    
    func setDataOnView(){
        self.bargraph(yValues: self.graphDataArray ?? [])
        self.currentGoalStatus = Int(self.stepsData?.currentValue?.value ?? "0") ?? 0
        self.stepGoalValue = Int(self.stepsData?.goal?.targetValue ?? "0") ?? 0
    }
    
    
    @objc func changeGoalStepValue() {
        let currentValue = Int(goalStepTxtFld.text ?? "0") ?? 0
        var newValue = currentValue + stepChangeDirection
        
        if newValue < stepMinLimit { newValue = stepMinLimit }
        if newValue > stepMaxLimit { newValue = stepMaxLimit }
        self.stepGoalValue = newValue
        
    }
    
    
    @objc func changeTodayStepValue() {
        let currentValue = Int(todayStepTxtFld.text ?? "0") ?? 0
        var newValue = currentValue + stepChangeDirection
        
        if newValue < stepMinLimit { newValue = stepMinLimit }
        if newValue > stepMaxLimit { newValue = stepMaxLimit }
        self.currentGoalStatus = newValue
    }
    
    @objc func stepTextChanged(_ textField: UITextField) {
        self.currentGoalStatus = Int(self.todayStepTxtFld.text ?? "0") ?? 0 // Use today steps
        self.stepGoalValue = Int(self.goalStepTxtFld.text ?? "0") ?? 0
    }
    
    @IBAction func btnGoalIncrement(_ sender: Any) {
        let value = Int(self.goalStepTxtFld.text ?? "0") ?? 0
        
        if value < self.stepMaxLimit {
            self.goalStepTxtFld.text = "\(value + 1)"
            self.stepGoalValue = value + 1
        }
    }
    
    @IBAction func btnGoalDecrement(_ sender: Any) {
        let value = Int(self.goalStepTxtFld.text ?? "0") ?? 0
        
        if value > self.stepMinLimit {
            self.goalStepTxtFld.text = "\(value - 1)"
            self.stepGoalValue = value - 1
        }
    }
    
    @IBAction func btnDays(_ sender: Any) {
        self.daysTableView.isHidden.toggle()
        if self.daysTableView.isHidden {
            self.daysHeightConstant.constant = 0
            self.dayView.isHidden = true
        }else{
            self.daysHeightConstant.constant = 200
            self.dayView.isHidden = false
        }
    }
    
    @IBAction func btnBack(_ sender: Any) {
        self.navigationController?.popViewController(animated: true)
    }
    
    func callSaveGoalAPI() {
        let dict = self.stepsData?.goal
        let currentTimestamp = Int(Date().timeIntervalSince1970)
        self.stepsTrackerVM?.setFitnessGoaltypeApi(
            type: String(dict?.type ?? 0),
            targetValue: self.goalStepTxtFld.text ?? "",
            epoch_Time: "\(currentTimestamp)",
            goal_date: dict?.goalDate ?? "",
            type_Id: String(dict?.typeID ?? 0),
            bmin: "",
            bmax: "",
            currentValue: "\(Int(self.todayStepTxtFld.text ?? "0") ?? 0)"
        )
    }
    
    func updateStepsCircleAnimation() {
        let currentSteps = CGFloat(Float(self.todayStepTxtFld.text ?? "0") ?? 0) // Use today steps
        let goalSteps = CGFloat(Float(self.goalStepTxtFld.text ?? "0") ?? 0)
        
        
        // 1. If goal is 0 or progress is 0, just hide the circle
        if goalSteps <= 0 || currentSteps <= 0 {
            self.stepsCircleView.circleLayer.isHidden = true
            self.stepsCircleView.animateCircle(to: 0)
            return
        } else {
            self.stepsCircleView.circleLayer.isHidden = false
        }
        
        let progress = max(0, min(currentSteps / goalSteps, 1.0))
        
        self.stepsCircleView.lineWidth = 10
        self.stepsCircleView.trackColor = UIColor.darkGray.withAlphaComponent(0.3)
        self.stepsCircleView.circleColor = self.customRed
        self.stepsCircleView.animationDuration = 1.0 // Shorter duration feels more responsive
        
        // 2. Animate to the actual progress
        self.stepsCircleView.animateCircle(to: progress)
    }
    
    @IBAction func btnCurrentIncremnt(_ sender: Any) {
        let value = Int(todayStepTxtFld.text ?? "0") ?? 0
        
        if value < stepMaxLimit {
            todayStepTxtFld.text = "\(value + 1)"
            self.currentGoalStatus = value + 1
        }
    }
    
    @IBAction func btnCurrentDecrement(_ sender: Any) {
        let value = Int(todayStepTxtFld.text ?? "0") ?? 0
        
        if value > stepMinLimit {
            todayStepTxtFld.text = "\(value - 1)"
            self.currentGoalStatus = value - 1
        }
    }
    
    @IBAction func btnSaveAction(_ sender: Any) {
        let currentValue = self.goalStepTxtFld.text ?? "0"
        
        if currentValue == (self.stepsData?.goal?.targetValue ?? "0") && self.todayStepTxtFld.text ?? "0" == (self.stepsData?.currentValue?.value ?? "0") {
            self.navigationController?.popViewController(animated: true)
        } else {
            self.callSaveGoalAPI()
        }
    }
    
}
//MARK: - UITableDataSource & UItableDelegates

extension StepsTrackerVC: UITableViewDelegate,UITableViewDataSource{
    func tableView(_ tableView: UITableView, numberOfRowsInSection section: Int) -> Int {
        if tableView == dailyAvgTableView{
            return weeklyEntriesData?.count ?? 0
        }else{
            return daysArray.count
        }
    }
    
    func tableView(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> UITableViewCell {
        if tableView == dailyAvgTableView{
            let cell = tableView.dequeueReusableCell(withIdentifier: "DailyAverageTableCell", for: indexPath) as! DailyAverageTableCell
            if (weeklyEntriesData?.count ?? 0) - 1 == indexPath.row {
                cell.hashLbl.isHidden = true
            }else{
                cell.hashLbl.isHidden = false
            }
            cell.daysLbl.text = graphDataArray?[indexPath.row].x/*weeklyEntriesData?[indexPath.row].weekDay*/
            cell.stepsLbl.text = "\(Int(Double(graphDataArray?[indexPath.row].y ?? "0") ?? 0)) steps"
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
        
    }
    
}


extension StepsTrackerVC :StepsTrackerProtocol{
    func setCurrentValueForGoalByTypeSuccess() {
        
    }
    
    func getFitnessDataByFitnessSuccess() {
        self.stepsData = self.stepsTrackerVM?.GetFitnessDataType?.fitnessData
        self.graphDataArray = self.stepsTrackerVM?.GetFitnessDataType?.graphData ?? []
        self.weeklyEntriesData = self.stepsTrackerVM?.GetFitnessDataType?.weeklyEntriesData ?? []
        self.dailyAvgTableView.reloadData()
        self.setDataOnView()
    }
    
    func StepsTrackerSuccess() {
        self.navigationController?.popViewController(animated: true)
    }
    
    func fitnessHomeDataSuccess() {
        
    }
    
    func fitnessFilterGraphDaySuccess() {
        
    }
    
    func tokenNil() {
        self.sceneDelegate?.setRoot()
    }
    
    
}

extension StepsTrackerVC {
    
    // MARK: - Graph Details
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
        
        // Prepare entries for chart
        for (index, data) in last7DaysData.enumerated() {
            salesEntries.append(BarChartDataEntry(x: Double(index), y: data.value))
            salesLabels.append(data.day)
        }
        
        // Setup BarChart
        let chartDataSet = BarChartDataSet(entries: salesEntries, label: "")
        chartDataSet.setColor(customRed)
        chartDataSet.drawValuesEnabled = false
        
        let chartData = BarChartData(dataSet: chartDataSet)
        chartData.barWidth = 0.3
        
        self.chartView.data = chartData
        self.chartView.legend.enabled = false
        self.chartView.isUserInteractionEnabled = false
        self.chartView.backgroundColor = UIColor(red: 73/255, green: 73/255, blue: 73/255, alpha: 1.0)
        self.chartView.cornerRadius = 10
        self.chartView.setExtraOffsets(left: 10, top: 20, right: 10, bottom: 20)
        self.chartView.renderer = RoundedBarChartRenderer(dataProvider: chartView, animator: chartView.chartAnimator, viewPortHandler: chartView.viewPortHandler)
        self.chartView.notifyDataSetChanged()
        
        // X Axis
        let xAxis = self.chartView.xAxis
        xAxis.valueFormatter = IndexAxisValueFormatter(values: salesLabels)
        xAxis.labelPosition = .bottom
        xAxis.granularity = 1
        xAxis.drawGridLinesEnabled = false
        xAxis.labelFont = .boldSystemFont(ofSize: 12)
        xAxis.labelTextColor = #colorLiteral(red: 0.6, green: 0.6, blue: 0.6, alpha: 1)
        xAxis.axisLineWidth = 1
        xAxis.axisLineColor = #colorLiteral(red: 0.6, green: 0.6, blue: 0.6, alpha: 1)
        xAxis.drawLabelsEnabled = true
        
        // Left Axis (Dynamic max)
        let leftAxis = chartView.leftAxis
        leftAxis.axisMinimum = 0
        let maxYValue = max(last7DaysData.map { $0.value }.max() ?? 0, 100) // avoid 0 max
        leftAxis.axisMaximum = maxYValue
        leftAxis.labelCount = 5
        leftAxis.granularity = maxYValue / 5
        leftAxis.drawGridLinesEnabled = false
        leftAxis.labelFont = .boldSystemFont(ofSize: 12)
        leftAxis.labelTextColor = #colorLiteral(red: 0.6, green: 0.6, blue: 0.6, alpha: 1)
        self.chartView.rightAxis.enabled = false
    }
}


extension StepsTrackerVC: UITextFieldDelegate {
    
    func textField(_ textField: UITextField,
                   shouldChangeCharactersIn range: NSRange,
                   replacementString string: String) -> Bool {
        
        // Allow backspace
        if string.isEmpty { return true }
        
        // Only allow digits
        if !CharacterSet.decimalDigits.isSuperset(of: CharacterSet(charactersIn: string)) {
            return false
        }
        
        return (Int((textField.text ?? "0") + string) ?? 0) <= self.stepMaxLimit
    }
    
    func textFieldDidEndEditing(_ textField: UITextField) {
        guard let value = Int(textField.text ?? "0") else{
            textField.text = "\(self.stepMinLimit)"
            if textField == self.goalStepTxtFld{
                self.stepGoalValue = self.stepMinLimit
            }
            else{
                self.currentGoalStatus = self.stepMinLimit
            }
            return
            
        }
        if value < self.stepMinLimit {
            textField.text = "\(self.stepMinLimit)"
            if textField == self.goalStepTxtFld{
                self.stepGoalValue = self.stepMinLimit
            }
            else{
                self.currentGoalStatus = self.stepMinLimit
            }
        } else if value > self.stepMaxLimit {
            textField.text = "\(self.stepMaxLimit)"
            if textField == self.goalStepTxtFld{
                self.stepGoalValue = self.stepMaxLimit
            }
            else{
                self.currentGoalStatus = self.stepMaxLimit
            }
        }
    }
}

extension JKCircleView {
    func hideProgress() {
        self.circleLayer.strokeEnd = 0
        self.circleLayer.isHidden = true
    }
}

