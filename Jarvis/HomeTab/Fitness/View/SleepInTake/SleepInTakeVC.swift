//
//  SleepInTakeVC.swift
//  Jarvis
//
//  Created by dr mac on 28/01/25

import UIKit
import DGCharts

class SleepInTakeVC: UIViewController {
    @IBOutlet weak var dayView: UIView!
    @IBOutlet weak var averageTableHeight: UITableView!
    @IBOutlet weak var tableHeightConst: NSLayoutConstraint!
    @IBOutlet weak var daysTableView: UITableView!
    @IBOutlet weak var sleepChart: BarChartView!
    @IBOutlet weak var daysLbl: UILabel!
    @IBOutlet weak var currentSleepLbl: UILabel!
    @IBOutlet weak var updateSleepLbl: UILabel!
    @IBOutlet weak var sleepCurrentLbl: UILabel!
    @IBOutlet weak var sleepCircleView: JKCircleView!
    @IBOutlet weak var sleepTopLbl: UILabel!
    @IBOutlet weak var updateCurrentStatusView: UIView!
    @IBOutlet weak var btnIncreaseGoal: UIButton!
    @IBOutlet weak var btnDecreaseGoal: UIButton!
    @IBOutlet weak var btnIncreaseTodaySleep: UIButton!
    @IBOutlet weak var btnDecreaseTodaySleep: UIButton!
    @IBOutlet weak var hourLbl: UILabel!
    @IBOutlet weak var goalHourLbl: UILabel!
    @IBOutlet weak var currentHourLbl: UILabel!

    
    var stepsData : FitnessTrackerData?
    var stepsTrackerVM:StepsTrackerVM?
    var graphDataArray: [GraphDatum]?
    var weeklyEntriesData: [WeeklyEntriesData]?
    var fitnessTrackerArray: [FitnessTrackerData]?
    
    let customRed = UIColor(red: 224/255, green: 27/255, blue: 37/255, alpha: 1.0)
    var daysArray = ["7 Days","30 Days","90 Days","365 Days"]
    
    private let sleepMinLimit = HealthKitManager.shared.limit(for: .sleep).min
    private let sleepMaxLimit = HealthKitManager.shared.limit(for: .sleep).max
    
    var sleepGoalValue = 8 {
        didSet {
            self.updateSleepLbl.text = "\(self.sleepGoalValue)"
            let hourText = (self.sleepGoalValue) > 1 ? "Hours" : "Hour"
            self.goalHourLbl.text = hourText
            self.updateSleepCircleAnimation()
        }
    }
    
    
    var currentGoalStatus = 0 {
        didSet {
            self.currentSleepLbl.text = "\(self.currentGoalStatus)"
            self.sleepCurrentLbl.text = "\(self.currentGoalStatus)"
            let hourText = (self.currentGoalStatus) > 1 ? "Hours" : "Hour"
            self.currentHourLbl.text = hourText
            self.hourLbl.text = hourText
            let steps = "\(self.currentGoalStatus) \(hourText)"
            let fullText = "You sleep \(steps)\n last night"
            let attributedText = NSMutableAttributedString(string: fullText)
            
            attributedText.addAttribute(.foregroundColor, value: customRed, range: (fullText as NSString).range(of: steps))
            attributedText.addAttribute(.foregroundColor, value: UIColor.white, range: (fullText as NSString).range(of: "You sleep "))
            attributedText.addAttribute(.foregroundColor, value: UIColor.white, range: (fullText as NSString).range(of: " last night"))
            self.sleepTopLbl.attributedText = attributedText
            self.updateSleepCircleAnimation()
        }
    }
    var stepTimer: Timer?
    var stepChangeDirection: Int = 0
    
    override func viewDidLoad() {
        super.viewDidLoad()
        self.updateCurrentStatusView.isHidden = HealthKitManager.shared.isSleepAnalysisAuthorized() == true
        self.stepsTrackerVM = StepsTrackerVM(observer: self)
        self.updateSleepLbl.text = "\(self.stepsData?.goal?.targetValue ?? "")"
        self.bargraph(yValues: graphDataArray ?? [])
        self.daysTableView.delegate = self
        self.daysTableView.dataSource = self
        self.daysTableView.register(UINib(nibName: "StepsDaysTableCell", bundle: nil), forCellReuseIdentifier: "StepsDaysTableCell")
        self.averageTableHeight.delegate = self
        self.averageTableHeight.dataSource = self
        self.averageTableHeight.register(UINib(nibName: "DailyAverageTableCell", bundle: nil), forCellReuseIdentifier: "DailyAverageTableCell")
        
        let incrementLongPress = UILongPressGestureRecognizer(target: self, action: #selector(self.handleGoalStepLongPress(_:)))
        incrementLongPress.minimumPressDuration = 0.5
        self.btnIncreaseGoal.addGestureRecognizer(incrementLongPress)
        let decrementLongPress = UILongPressGestureRecognizer(target: self, action: #selector(self.handleGoalStepLongPress(_:)))
        decrementLongPress.minimumPressDuration = 0.5
        self.btnDecreaseGoal.addGestureRecognizer(decrementLongPress)
        
        
        let incrementTodayLongPress = UILongPressGestureRecognizer(target: self, action: #selector(self.handleTodayStepLongPress(_:)))
        incrementTodayLongPress.minimumPressDuration = 0.5
        self.btnIncreaseTodaySleep.addGestureRecognizer(incrementTodayLongPress)
        let decrementTodayLongPress = UILongPressGestureRecognizer(target: self, action: #selector(self.handleTodayStepLongPress(_:)))
        decrementTodayLongPress.minimumPressDuration = 0.5
        self.btnDecreaseTodaySleep.addGestureRecognizer(decrementTodayLongPress)
        
        self.showDataOnView()
    }
    
    override func viewDidAppear(_ animated: Bool) {
        super.viewDidAppear(animated)
    }
    
    override func viewWillAppear(_ animated: Bool) {
        super.viewWillAppear(animated)
        self.stepsTrackerVM?.getFitnessDataByFitnessType(typeId: "6", type: "5", epochTime: "\(Int(Date().timeIntervalSince1970))")
    }
    
    @objc func handleGoalStepLongPress(_ gesture: UILongPressGestureRecognizer) {
        guard let button = gesture.view else { return }
        
        switch gesture.state {
        case .began:
            if button == self.btnIncreaseGoal {
                self.stepChangeDirection = 1
            } else if button == self.btnDecreaseGoal {
                self.stepChangeDirection = -1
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
            if button == self.btnIncreaseTodaySleep {
                self.stepChangeDirection = 1
            } else if button == self.btnDecreaseTodaySleep {
                self.stepChangeDirection = -1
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
        let currentValue = Int(self.updateSleepLbl.text ?? "0") ?? 0
        var newValue = currentValue + stepChangeDirection
        
        if newValue < sleepMinLimit { newValue = sleepMinLimit }
        if newValue > sleepMaxLimit { newValue = sleepMaxLimit }
        
        self.sleepGoalValue = newValue
    }
    
    
    @objc func changeTodayStepValue() {
        let currentValue = Int(self.currentSleepLbl.text ?? "0") ?? 0
        var newValue = currentValue + stepChangeDirection
        
        if newValue < sleepMinLimit { newValue = sleepMinLimit }
        if newValue > sleepMaxLimit { newValue = sleepMaxLimit }
        self.currentGoalStatus = newValue

    }
    
    func showDataOnView() {
        self.sleepGoalValue = Int(self.stepsData?.goal?.targetValue ?? "") ?? 0
        self.currentGoalStatus = Int(self.stepsData?.currentValue?.value ?? "") ?? 0
        self.averageTableHeight.reloadData()
        self.daysTableView.reloadData()
    }
    
    func updateSleepCircleAnimation() {
        let currentSleep = CGFloat(self.currentGoalStatus)
        let goalSleep = CGFloat(self.sleepGoalValue)
        
        // Ensure the view is ready
        guard self.sleepCircleView.bounds.width > 0 else { return }
        
        // If no goal or no sleep, hide the progress to avoid the "dot" artifact
        if goalSleep <= 0 || currentSleep <= 0 {
            self.sleepCircleView.circleLayer.isHidden = true
            self.sleepCircleView.animateCircle(to: 0)
            return
        } else {
            self.sleepCircleView.circleLayer.isHidden = false
        }
        
        self.sleepCircleView.lineWidth = 10
        self.sleepCircleView.trackColor = UIColor.darkGray.withAlphaComponent(0.3)
        self.sleepCircleView.circleColor = self.customRed
        self.sleepCircleView.animationDuration = 1.0 // Shorter duration feels more responsive
        
        let progress = max(0, min(currentSleep / goalSleep, 1.0))
        self.sleepCircleView.animateCircle(to: progress)
    }
    
    
    @IBAction func btnDays(_ sender: Any) {
        self.daysTableView.isHidden.toggle()
        if self.daysTableView.isHidden {
            self.tableHeightConst.constant = 0
            self.dayView.isHidden = true
        }else{
            self.tableHeightConst.constant = 190
            self.dayView.isHidden = false
        }
    }
    
    @IBAction func btnUpdateIncrement(_ sender: Any) {
        if self.sleepGoalValue < HealthKitManager.shared.limit(for: .sleep).max {
            self.sleepGoalValue += 1
        }
    }
    
    @IBAction func btnBack(_ sender: Any) {
        self.navigationController?.popViewController(animated: true)
    }
    
    
    func isSleepDataChanged() -> Bool {
        let newGoal = "\(self.sleepGoalValue)"
        let newCurrent = "\(self.currentGoalStatus)"
        
        return newGoal != self.stepsData?.goal?.targetValue ?? "0" ||
        newCurrent != self.stepsData?.currentValue?.value ?? "0"
    }
    
    @IBAction func btnUpdateDecrement(_ sender: Any) {
        if self.sleepGoalValue > HealthKitManager.shared.limit(for: .sleep).min {
            self.sleepGoalValue -= 1
        }else {
            print("Minimum value reached")
        }
    }
    
    @IBAction func btnCurrentIncremnt(_ sender: Any) {
        if self.currentGoalStatus < HealthKitManager.shared.limit(for: .sleep).max {
            self.currentGoalStatus += 1
        }
    }
    
    @IBAction func btnCurrentDecrement(_ sender: Any) {
        if self.currentGoalStatus > HealthKitManager.shared.limit(for: .sleep).min {
            self.currentGoalStatus -= 1
        }else {
            print("Minimum value reached")
        }
    }
    
    @IBAction func btnSaveAction(_ sender: Any) {
        if !self.isSleepDataChanged() {
            self.navigationController?.popViewController(animated: true)
            return
        }
        let dict = self.stepsData?.goal
        let currentTimestamp = Int(Date().timeIntervalSince1970)
        self.stepsTrackerVM?.setFitnessGoaltypeApi(
            type: String(dict?.type ?? 0),
            targetValue: self.updateSleepLbl.text ?? "",
            epoch_Time: "\(currentTimestamp)",
            goal_date: dict?.goalDate ?? "",
            type_Id: String(dict?.typeID ?? 0),
            bmin: "",
            bmax: "",
            currentValue: self.currentSleepLbl.text ?? ""
        )
    }
}


//MARK: UITableDataSource & UItableDelegates
extension SleepInTakeVC: UITableViewDelegate,UITableViewDataSource{
    func tableView(_ tableView: UITableView, numberOfRowsInSection section: Int) -> Int {
        if tableView == averageTableHeight{
            return weeklyEntriesData?.count ?? 0
        }else{
            return daysArray.count
        }
    }
    
    func tableView(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> UITableViewCell {
        if tableView == averageTableHeight{
            let cell = tableView.dequeueReusableCell(withIdentifier: "DailyAverageTableCell", for: indexPath) as! DailyAverageTableCell
            if (weeklyEntriesData?.count ?? 0) - 1 == indexPath.row {
                cell.hashLbl.isHidden = true
            }else{
                cell.hashLbl.isHidden = false
            }
            cell.daysLbl.text = weeklyEntriesData?[indexPath.row].weekDay
            let hourText = (Int(weeklyEntriesData?[indexPath.row].value ?? "0") ?? 0) > 1 ? "hours" : "hour"
            cell.stepsLbl.text = "\(weeklyEntriesData?[indexPath.row].value ?? "0") \(hourText)"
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
            self.tableHeightConst.constant = 0
            self.dayView.isHidden = true
        }
    }
    
}


extension SleepInTakeVC :StepsTrackerProtocol{
    func setCurrentValueForGoalByTypeSuccess() {
        print("setCurrentValueForGoalByTypeSuccess")
        
    }
    
    func getFitnessDataByFitnessSuccess() {
        self.stepsData = self.stepsTrackerVM?.GetFitnessDataType?.fitnessData
        self.graphDataArray = self.stepsTrackerVM?.GetFitnessDataType?.graphData ?? []
        self.bargraph(yValues: graphDataArray ?? [])
        self.weeklyEntriesData = self.stepsTrackerVM?.GetFitnessDataType?.weeklyEntriesData ?? []
        self.showDataOnView()
        print("getFitnessDataByFitnessSuccess")
    }
    
    func StepsTrackerSuccess() {
        self.navigationController?.popViewController(animated: true)
    }
    
    func fitnessHomeDataSuccess() {
        self.fitnessTrackerArray = self.stepsTrackerVM?.fitnessTrackerList
        print("Fetched fitnessTrackerArray count: \(self.fitnessTrackerArray?.count ?? 0)")
        for (index, item) in (fitnessTrackerArray ?? []).enumerated() {
            print("Item \(index): goal = \(item.goal?.targetValue ?? "nil")")
        }
    }
    
    func fitnessFilterGraphDaySuccess() {
        print("fitnessFilterGraphDaySuccess")
        
    }
    
    func tokenNil() {
        self.sceneDelegate?.setRoot()
    }
    
}

extension SleepInTakeVC{
    
    func bargraph(yValues: [GraphDatum]) {
        var salesEntries = [BarChartDataEntry]()
        var salesLabels = [String]()
        
        let calendar = Calendar.current
        let dateFormatter = DateFormatter()
        dateFormatter.dateFormat = "EEE" // "Mon", "Tue", etc.
        
        // Last 7 days including today
        for i in (0...6).reversed() { // 0 = today
            if let date = calendar.date(byAdding: .day, value: -i, to: Date()) {
                let dayStr = dateFormatter.string(from: date) // "Mon", "Tue", etc.
                
                // Try to find GraphDatum for this day
                let value = yValues.first(where: { datum in
                    if let x = datum.x {
                        return x.lowercased().hasPrefix(dayStr.lowercased())
                    }
                    return false
                }).flatMap { Double($0.y ?? "") } ?? 0.0
                
                salesEntries.append(BarChartDataEntry(x: Double(salesEntries.count), y: value))
                salesLabels.append(dayStr)
            }
        }
        
        // Setup Chart DataSet
        let chartDataSet = BarChartDataSet(entries: salesEntries, label: "Sleep Hours")
        chartDataSet.setColor(customRed)
        chartDataSet.drawValuesEnabled = false
        
        let chartData = BarChartData(dataSet: chartDataSet)
        chartData.barWidth = 0.3
        
        self.sleepChart.data = chartData
        self.sleepChart.legend.enabled = false
        self.sleepChart.isUserInteractionEnabled = false
        self.sleepChart.backgroundColor = UIColor(red: 73/255, green: 73/255, blue: 73/255, alpha: 1.0)
        self.sleepChart.cornerRadius = 10
        self.sleepChart.renderer = RoundedBarChartRenderer(
            dataProvider: sleepChart,
            animator: sleepChart.chartAnimator,
            viewPortHandler: sleepChart.viewPortHandler
        )
        self.sleepChart.notifyDataSetChanged()
        
        // X-Axis
        let xAxis = self.sleepChart.xAxis
        xAxis.valueFormatter = IndexAxisValueFormatter(values: salesLabels)
        xAxis.labelPosition = .bottom
        xAxis.granularity = 1
        xAxis.labelCount = salesLabels.count
        xAxis.drawGridLinesEnabled = false
        xAxis.labelFont = .boldSystemFont(ofSize: 12)
        xAxis.labelTextColor = UIColor(white: 0.6, alpha: 1)
        xAxis.axisLineWidth = 1
        xAxis.axisLineColor = UIColor(white: 0.6, alpha: 1)
        
        // Y-Axis
        let leftAxis = self.sleepChart.leftAxis
        let maxYValue = max(yValues.compactMap { Double($0.y ?? "") }.max() ?? 0, Double(self.sleepGoalValue))
        leftAxis.axisMinimum = 0
        leftAxis.axisMaximum = maxYValue
        leftAxis.labelCount = 5
        leftAxis.granularity = maxYValue / 5
        leftAxis.drawGridLinesEnabled = false
        leftAxis.labelFont = .boldSystemFont(ofSize: 12)
        leftAxis.labelTextColor = UIColor(white: 0.6, alpha: 1)
        
        self.sleepChart.rightAxis.enabled = false
        self.sleepChart.setExtraOffsets(left: 10, top: 20, right: 10, bottom: 20)
    }
}
