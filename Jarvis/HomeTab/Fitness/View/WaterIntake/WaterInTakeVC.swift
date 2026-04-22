//
//  WaterInTakeVC.swift
//  Jarvis
//
//  Created by dr mac on 27/01/25.
//

import UIKit
import DGCharts

class WaterInTakeVC: UIViewController {
    @IBOutlet weak var dayView: UIView!
    @IBOutlet weak var glassTitleLbl: UILabel!
    @IBOutlet weak var glassCircleView: JKCircleView!
    @IBOutlet weak var averageTableView: UITableView!
    @IBOutlet weak var tableHeigtConst: NSLayoutConstraint!
    @IBOutlet weak var daysTableView: UITableView!
    @IBOutlet weak var waterGraph: BarChartView!
    @IBOutlet weak var daysLbl: UILabel!
    @IBOutlet weak var drinkGlassLbl: UILabel!
    @IBOutlet weak var LitreMLTitleLbl: UILabel!
    @IBOutlet weak var waterGoalIntakeTxtFld: UITextField!
    @IBOutlet weak var btnWaterIntakeGoalIncrement: UIButton!
    @IBOutlet weak var btnWaterIntakeGoalDecrement: UIButton!
    @IBOutlet weak var waterTodayIntakeTxtFld: UITextField!
    @IBOutlet weak var btnWaterIntakeTodayIncrement: UIButton!
    @IBOutlet weak var btnWaterIntakeTodayDecrement: UIButton!
    @IBOutlet weak var updateCurrentStatusView: UIView!
    
    var stepsData : FitnessTrackerData?
    var stepsTrackerVM:StepsTrackerVM?
    var graphDataArray: [GraphDatum]?
    var weeklyEntriesData: [WeeklyEntriesData]?
    var fitnessTrackerArray: [FitnessTrackerData]?
    let customRed = UIColor(red: 224/255, green: 27/255, blue: 37/255, alpha: 1.0)
    var daysArray = ["7 Days","30 Days","90 Days","365 Days"]
    var stepTimer: Timer?
    var stepChangeDirection: Int = 0
    private let waterMinLimit:Int = HealthKitManager.shared.limit(for: .water).min
    private let waterMaxLimit:Int = HealthKitManager.shared.limit(for: .water).max
    
    var waterIntakeGoalValue:Int = 8 {
        didSet {
            self.waterGoalIntakeTxtFld.text = "\(self.waterIntakeGoalValue)"
            self.updateCircle()
        }
    }
    
    
    var currentGoalStatus:Int = 0 {
        didSet {
            self.drinkGlassLbl.text = "\(self.currentGoalStatus)"
            self.waterTodayIntakeTxtFld.text = "\(self.currentGoalStatus)"
            let waterIntake = "\(self.currentGoalStatus) mL"
            let fullText = "You took \(waterIntake) today"
            let attributedText = NSMutableAttributedString(string: fullText)
            
            attributedText.addAttribute(.foregroundColor, value: customRed, range: (fullText as NSString).range(of: waterIntake))
            attributedText.addAttribute(.foregroundColor, value: UIColor.white, range: (fullText as NSString).range(of: "You took "))
            attributedText.addAttribute(.foregroundColor, value: UIColor.white, range: (fullText as NSString).range(of: " today"))
            self.glassTitleLbl.attributedText = attributedText
            self.updateCircle()
        }
    }
    
    override func viewDidLoad() {
        super.viewDidLoad()
        self.updateCurrentStatusView.isHidden = HealthKitManager.shared.isDietaryWaterAuthorized() == true
        self.stepsTrackerVM = StepsTrackerVM(observer: self)
        self.waterGoalIntakeTxtFld.delegate = self
        self.waterTodayIntakeTxtFld.delegate = self
        self.daysTableView.delegate = self
        self.daysTableView.dataSource = self
        self.daysTableView.register(UINib(nibName: "StepsDaysTableCell", bundle: nil), forCellReuseIdentifier: "StepsDaysTableCell")
        self.averageTableView.delegate = self
        self.averageTableView.dataSource = self
        self.averageTableView.register(UINib(nibName: "DailyAverageTableCell", bundle: nil), forCellReuseIdentifier: "DailyAverageTableCell")
        
        let incrementLongPress = UILongPressGestureRecognizer(target: self, action: #selector(self.handleGoalStepLongPress(_:)))
        incrementLongPress.minimumPressDuration = 0.5
        self.btnWaterIntakeGoalIncrement.addGestureRecognizer(incrementLongPress)
        let decrementLongPress = UILongPressGestureRecognizer(target: self, action: #selector(self.handleGoalStepLongPress(_:)))
        decrementLongPress.minimumPressDuration = 0.5
        self.btnWaterIntakeGoalDecrement.addGestureRecognizer(decrementLongPress)
        
        
        let incrementTodayLongPress = UILongPressGestureRecognizer(target: self, action: #selector(self.handleTodayStepLongPress(_:)))
        incrementTodayLongPress.minimumPressDuration = 0.5
        self.btnWaterIntakeTodayIncrement.addGestureRecognizer(incrementTodayLongPress)
        let decrementTodayLongPress = UILongPressGestureRecognizer(target: self, action: #selector(self.handleTodayStepLongPress(_:)))
        decrementTodayLongPress.minimumPressDuration = 0.5
        self.btnWaterIntakeTodayDecrement.addGestureRecognizer(decrementTodayLongPress)
        
        self.setDataOnView()
    }
    
    override func viewDidAppear(_ animated: Bool) {
        super.viewDidAppear(animated)
        
    }
    
    override func viewWillAppear(_ animated: Bool) {
        super.viewWillAppear(animated)
        self.stepsTrackerVM?.getFitnessDataByFitnessType(typeId: "2", type: "1", epochTime: "\(Int(Date().timeIntervalSince1970))")
    }
    
    @objc func handleGoalStepLongPress(_ gesture: UILongPressGestureRecognizer) {
        guard let button = gesture.view else { return }
        
        switch gesture.state {
        case .began:
            if button == self.btnWaterIntakeGoalIncrement {
                self.stepChangeDirection = 100
            } else if button == self.btnWaterIntakeGoalDecrement {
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
            if button == self.btnWaterIntakeTodayIncrement {
                self.stepChangeDirection = 100
            } else if button == self.btnWaterIntakeTodayDecrement {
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
        let currentValue = Int(waterGoalIntakeTxtFld.text ?? "0") ?? 0
        var newValue = currentValue + stepChangeDirection
        
        if newValue < waterMinLimit { newValue = waterMinLimit }
        if newValue > waterMaxLimit { newValue = waterMaxLimit }
        
        waterGoalIntakeTxtFld.text = "\(newValue)"
        waterIntakeGoalValue = Int(newValue)
    }
    
    @objc func changeTodayStepValue() {
        let currentValue = Int(waterTodayIntakeTxtFld.text ?? "0") ?? 0
        var newValue = currentValue + stepChangeDirection
        
        if newValue < waterMinLimit { newValue = waterMinLimit }
        if newValue > waterMaxLimit { newValue = waterMaxLimit }
        
        waterTodayIntakeTxtFld.text = "\(newValue)"
        currentGoalStatus = Int(newValue)
    }
    
    
    func updateCircle() {
        let current = CGFloat(self.currentGoalStatus)
        let goal = CGFloat(self.waterIntakeGoalValue)
        
        // Ensure the view is ready
        guard self.glassCircleView.bounds.width > 0 else { return }
        
        // If no goal or no sleep, hide the progress to avoid the "dot" artifact
        if goal <= 0 || current <= 0 {
            self.glassCircleView.circleLayer.isHidden = true
            self.glassCircleView.animateCircle(to: 0)
            return
        } else {
            self.glassCircleView.circleLayer.isHidden = false
        }
        
        self.glassCircleView.lineWidth = 10
        self.glassCircleView.trackColor = UIColor.darkGray.withAlphaComponent(0.3)
        self.glassCircleView.circleColor = self.customRed
        self.glassCircleView.animationDuration = 1.0 // Shorter duration feels more responsive
        
        let progress = max(0, min(current / goal, 1.0))
        self.glassCircleView.animateCircle(to: progress)
    }
    
    
    @IBAction func btnBack(_ sender: Any) {
        self.navigationController?.popViewController(animated: true)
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
    
    @IBAction func btnWaterIntakeGoalIncremnt(_ sender: Any) {
        let value = Int(waterGoalIntakeTxtFld.text ?? "0") ?? 0
        
        if value < waterMaxLimit {
            waterGoalIntakeTxtFld.text = "\(value + 1)"
            waterIntakeGoalValue = Int(value + 1)
        }
    }
    
    @IBAction func btnWaterIntakeGoalDecrement(_ sender: Any) {
        let value = Int(waterGoalIntakeTxtFld.text ?? "0") ?? 0
        
        if value > waterMinLimit {
            waterGoalIntakeTxtFld.text = "\(value - 1)"
            waterIntakeGoalValue = Int(value - 1)
        }
    }
    
    @IBAction func btnTodayWaterIntakeIncremnt(_ sender: Any) {
        let value = Int(waterTodayIntakeTxtFld.text ?? "0") ?? 0
        
        if value < waterMaxLimit {
            waterTodayIntakeTxtFld.text = "\(value + 1)"
            currentGoalStatus = Int(value + 1)
        }
    }
    
    @IBAction func btnTodayWaterIntakeDecrement(_ sender: Any) {
        let value = Int(waterTodayIntakeTxtFld.text ?? "0") ?? 0
        
        if value > waterMinLimit {
            waterTodayIntakeTxtFld.text = "\(value - 1)"
            currentGoalStatus = Int(value - 1)
        }
    }
    
    @IBAction func btnSaveAction(_ sender: Any) {
        if self.waterTodayIntakeTxtFld.text == (self.stepsData?.currentValue?.value ?? "0") && self.waterGoalIntakeTxtFld.text == (self.stepsData?.goal?.targetValue ?? "0"){
            self.navigationController?.popViewController(animated: true)
        } else {
            let dict = self.stepsData?.goal
            let currentTimestamp = Int(Date().timeIntervalSince1970)
            self.stepsTrackerVM?.setFitnessGoaltypeApi(
                type: String(dict?.type ?? 0),
                targetValue: self.waterGoalIntakeTxtFld.text ?? "",
                epoch_Time: "\(currentTimestamp)",
                goal_date: dict?.goalDate ?? "",
                type_Id: String(dict?.typeID ?? 0),
                bmin: "",
                bmax: "",
                currentValue: self.waterTodayIntakeTxtFld.text ?? ""
            )
        }
    }
    
}
//Mark- UITableDataSource & UItableDelegates
extension WaterInTakeVC: UITableViewDelegate, UITableViewDataSource{
    func tableView(_ tableView: UITableView, numberOfRowsInSection section: Int) -> Int {
        if tableView == averageTableView{
            return weeklyEntriesData?.count ?? 0
        }else{
            return daysArray.count
        }
    }
    
    func tableView(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> UITableViewCell {
        if tableView == averageTableView{
            let cell = tableView.dequeueReusableCell(withIdentifier: "DailyAverageTableCell", for: indexPath) as! DailyAverageTableCell
            if (weeklyEntriesData?.count ?? 0) - 1 == indexPath.row {
                cell.hashLbl.isHidden = true
            }else{
                cell.hashLbl.isHidden = false
            }
            let totalML = Double(weeklyEntriesData?[indexPath.row].value ?? "0") ?? 0
            let liters = (totalML / 1000.0 * 10).rounded() / 10
            
            cell.stepsLbl.text = "\(liters) mL"
            
            cell.daysLbl.text = weeklyEntriesData?[indexPath.row].weekDay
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

extension WaterInTakeVC :StepsTrackerProtocol{
    func setCurrentValueForGoalByTypeSuccess() {
        print("setCurrentValueForGoalByTypeSuccess")
        
    }
    
    func getFitnessDataByFitnessSuccess() {
        self.stepsData = self.stepsTrackerVM?.GetFitnessDataType?.fitnessData
        self.graphDataArray = self.stepsTrackerVM?.GetFitnessDataType?.graphData ?? []
        self.bargraph(yValues: graphDataArray ?? [])
        self.weeklyEntriesData = self.stepsTrackerVM?.GetFitnessDataType?.weeklyEntriesData ?? []
        self.averageTableView.reloadData()
        self.setDataOnView()
        print("getFitnessDataByFitnessSuccess")
    }
    
    func StepsTrackerSuccess() {
        self.navigationController?.popViewController(animated: true)
    }
    
    func fitnessHomeDataSuccess() {
        print("fitnessHomeDataSuccess")
        self.fitnessTrackerArray = self.stepsTrackerVM?.fitnessTrackerList
        print("Fetched fitnessTrackerArray count: \(self.fitnessTrackerArray?.count ?? 0)")
        for (index, item) in (fitnessTrackerArray ?? []).enumerated() {
            print("Item \(index): goal = \(item.goal?.targetValue ?? "nil")")
        }
        self.stepsData = self.fitnessTrackerArray?[1]
    }
    
    func fitnessFilterGraphDaySuccess() {
        print("fitnessFilterGraphDaySuccess")
        
    }
    
    func tokenNil() {
        self.sceneDelegate?.setRoot()
        
    }
}

extension WaterInTakeVC{
    func bargraph(yValues: [GraphDatum]) {
        var entries = [BarChartDataEntry]()
        var labels = [String]()
        
        let dateFormatter = DateFormatter()
        dateFormatter.dateFormat = "EEE" // Mon, Tue, etc.
        
        var last7DaysData: [(day: String, value: Double)] = []
        
        // Last 7 days including today
        for i in (0...6).reversed() {
            if let date = Calendar.current.date(byAdding: .day, value: -i, to: Date()) {
                let dayStr = dateFormatter.string(from: date)
                
                // Find water intake data for this day
                let value = Double(yValues.first(where: { ($0.x ?? "").lowercased().hasPrefix(dayStr.lowercased()) })?.y ?? "0") ?? 0.0
                
                last7DaysData.append((day: dayStr, value: value))
            }
        }
        // Prepare entries
        for (index, data) in last7DaysData.enumerated() {
            entries.append(BarChartDataEntry(x: Double(index), y: data.value))
            labels.append(data.day)
        }
        // Setup Bar Chart
        let chartDataSet = BarChartDataSet(entries: entries, label: "")
        chartDataSet.setColor(customRed)
        chartDataSet.drawValuesEnabled = false
        
        let chartData = BarChartData(dataSet: chartDataSet)
        chartData.barWidth = 0.3
        self.waterGraph.setExtraOffsets(left: 10, top: 20, right: 10, bottom: 20)
        self.waterGraph.data = chartData
        self.waterGraph.legend.enabled = false
        self.waterGraph.isUserInteractionEnabled = false
        self.waterGraph.backgroundColor = UIColor(red: 73/255, green: 73/255, blue: 73/255, alpha: 1.0)
        self.waterGraph.cornerRadius = 10
        self.waterGraph.renderer = RoundedBarChartRenderer(dataProvider: self.waterGraph, animator: self.waterGraph.chartAnimator, viewPortHandler: waterGraph.viewPortHandler)
        self.waterGraph.notifyDataSetChanged()
        let xAxis = waterGraph.xAxis
        xAxis.valueFormatter = IndexAxisValueFormatter(values: labels)
        xAxis.labelPosition = .bottom
        xAxis.granularity = 1
        xAxis.drawGridLinesEnabled = false
        xAxis.labelFont = .boldSystemFont(ofSize: 12)
        xAxis.labelTextColor = #colorLiteral(red: 0.6, green: 0.6, blue: 0.6, alpha: 1)
        xAxis.axisLineWidth = 1
        xAxis.axisLineColor = #colorLiteral(red: 0.6, green: 0.6, blue: 0.6, alpha: 1)
        xAxis.drawLabelsEnabled = true
        let leftAxis = waterGraph.leftAxis
        leftAxis.axisMinimum = 0
        let maxYValue = max(
            last7DaysData.map { $0.value }.max() ?? 0.0, Double(self.waterIntakeGoalValue)
        )
        leftAxis.axisMaximum = maxYValue
        leftAxis.labelCount = 5
        leftAxis.granularity = maxYValue / 5
        leftAxis.drawGridLinesEnabled = false
        leftAxis.labelFont = .boldSystemFont(ofSize: 12)
        leftAxis.labelTextColor = #colorLiteral(red: 0.6, green: 0.6, blue: 0.6, alpha: 1)
        self.waterGraph.rightAxis.enabled = false
    }
    
    // MARK: UPDATES UI--------
    func setDataOnView(){
        self.currentGoalStatus = Int(self.stepsData?.currentValue?.value ?? "0") ?? 0
        self.waterIntakeGoalValue = Int(self.stepsData?.goal?.targetValue ?? "0") ?? 0
    }
}

extension WaterInTakeVC: UITextFieldDelegate {
    
    func textField(_ textField: UITextField,
                   shouldChangeCharactersIn range: NSRange,
                   replacementString string: String) -> Bool {
        
        if string.isEmpty { return true }
        
        if !CharacterSet.decimalDigits.isSuperset(of: CharacterSet(charactersIn: string)) {
            return false
        }
        
        return (Int((textField.text ?? "0") + string) ?? 0) <= self.waterMaxLimit
    }
    
    
    func textFieldDidEndEditing(_ textField: UITextField) {
        guard let value = Int(textField.text ?? "") else {
            textField.text = "\(self.waterMinLimit)"
            if textField == self.waterGoalIntakeTxtFld {
                self.waterIntakeGoalValue = Int(self.waterMinLimit)
            } else {
                self.currentGoalStatus = Int(self.waterMinLimit)
            }
            return
        }
        
        if value < self.waterMinLimit {
            textField.text = "\(self.waterMinLimit)"
            if textField == self.waterGoalIntakeTxtFld {
                self.waterIntakeGoalValue = Int(self.waterMinLimit)
            } else {
                self.currentGoalStatus = Int(self.waterMinLimit)
            }
        }
        else if value > self.waterMaxLimit {
            textField.text = "\(self.waterMaxLimit)"
            if textField == self.waterGoalIntakeTxtFld {
                self.waterIntakeGoalValue = Int(self.waterMaxLimit)
            } else {
                self.currentGoalStatus = Int(self.waterMaxLimit)
            }
        }
        else{
            if textField == self.waterGoalIntakeTxtFld {
                self.waterIntakeGoalValue = Int(textField.text ?? "0") ?? 0
            } else {
                self.currentGoalStatus = Int(textField.text ?? "0") ?? 0
            }
        }
    }
}
