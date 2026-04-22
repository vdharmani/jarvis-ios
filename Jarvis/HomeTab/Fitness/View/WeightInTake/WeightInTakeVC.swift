//
//  WeightInTakeVC.swift
//  Jarvis
//
//  Created by dr mac on 28/01/25.
//

import UIKit
import DGCharts
import ObjectiveC
var AssociatedActionKey: UInt8 = 0


class WeightInTakeVC: UIViewController {
    
    @IBOutlet weak var weightDroppedLabel: UILabel!
    @IBOutlet weak var Label63: UILabel!
    @IBOutlet weak var Label82: UILabel!
    @IBOutlet weak var dayView: UIView!
    @IBOutlet weak var averageTableView: UITableView!
    @IBOutlet weak var tableHeightConstant: NSLayoutConstraint!
    @IBOutlet weak var daysTableView: UITableView!
    @IBOutlet weak var weightChart: BarChartView!
    @IBOutlet weak var daysLbl: UILabel!
    @IBOutlet weak var currentStatusWeightLbl: UILabel!
    @IBOutlet weak var updateGoalWeightLbl: UILabel!
    @IBOutlet weak var currentWeightLbl: UILabel!
    @IBOutlet weak var weightCircleView: HalfCircleProgressView!
    @IBOutlet weak var topWeightLbl: UILabel!
    @IBOutlet weak var updateBtnDecrement: UIButton!
    @IBOutlet weak var updateBtnIncreament: UIButton!
    @IBOutlet weak var currentWightDecrement: UIButton!
    @IBOutlet weak var currentWeightIncrement: UIButton!
    @IBOutlet weak var updateCurrentStatusView: UIView!
    
    var weeklyEntriesData: [WeeklyEntriesData]?
    var fitnessTrackerArray: [FitnessTrackerData]?
    
    var stepsData : FitnessTrackerData?
    var stepsTrackerVM:StepsTrackerVM?
    var graphDataArray: [GraphDatum]?
    let customRed = UIColor(red: 224/255, green: 27/255, blue: 37/255, alpha: 1.0)
    var daysArray = ["7 Days","30 Days","90 Days","365 Days"]    
    let minWeight = HealthKitManager.shared.limit(for: .weight).min
    let maxWeight = HealthKitManager.shared.limit(for: .weight).max
    var longPressTimer: Timer?
    
    var weightGoalValue = 8 {
        didSet {
            self.updateGoalWeightLbl.text = "\(self.weightGoalValue)"
            self.Label63.text = "\(self.weightGoalValue)"
            self.updateContent()
        }
    }
    
    
    var currentGoalStatus = 0 {
        didSet {
            self.Label82.text = "\(self.currentGoalStatus)"
            self.currentStatusWeightLbl.text = "\(self.currentGoalStatus)"
            self.currentWeightLbl.text = "\(self.currentGoalStatus)"
            let weight = "\(self.currentGoalStatus) kg"
            let fullText = "Your Current Weight is \(weight)\nToday"
            let attributedText = NSMutableAttributedString(string: fullText)
            
            attributedText.addAttribute(.foregroundColor, value: customRed, range: (fullText as NSString).range(of: weight))
            attributedText.addAttribute(.foregroundColor, value: UIColor.white, range: (fullText as NSString).range(of: "Your Current Weight is "))
            attributedText.addAttribute(.foregroundColor, value: UIColor.white, range: (fullText as NSString).range(of: "Today"))
            self.topWeightLbl.attributedText = attributedText
            self.updateContent()
        }
    }
    
    
    override func viewDidLoad() {
        super.viewDidLoad()
        self.updateCurrentStatusView.isHidden = HealthKitManager.shared.isBodyMassAuthorized() == true
        self.currentWeightLbl.text = "0"
        self.updateGoalWeightLbl.text = "0"
        self.Label63.text = "0"
        self.setUp()
        self.stepsTrackerVM = StepsTrackerVM(observer: self)
        self.setupLongPressButtons()
        self.setUpDataOnView()
    }
    
    
    override func viewDidAppear(_ animated: Bool) {
        super.viewDidAppear(animated)
        
    }
    
    override func viewWillAppear(_ animated: Bool) {
        super.viewWillAppear(animated)
        self.stepsTrackerVM?.getFitnessDataByFitnessType(typeId: "4", type: "3", epochTime: "\(Int(Date().timeIntervalSince1970))")
    }
    
    func setUpDataOnView(){
        self.currentGoalStatus = Int(self.stepsData?.currentValue?.value ?? "0") ?? 0
        self.weightGoalValue = Int(self.stepsData?.goal?.targetValue ?? "0") ?? 0
    }
    
    
    func setUp(){
        self.daysTableView.delegate = self
        self.daysTableView.dataSource = self
        self.daysTableView.register(UINib(nibName: "StepsDaysTableCell", bundle: nil), forCellReuseIdentifier: "StepsDaysTableCell")
        self.averageTableView.delegate = self
        self.averageTableView.dataSource = self
        self.averageTableView.register(UINib(nibName: "DailyAverageTableCell", bundle: nil), forCellReuseIdentifier: "DailyAverageTableCell")
    }
    
    // MARK: - Update Weight Content & Circle Progress
    func updateContent() {
        let currentWeight = CGFloat(Float(self.currentStatusWeightLbl.text ?? "0") ?? 0) // Use today steps
        let goalWeight = CGFloat(Float(self.updateGoalWeightLbl.text ?? "0") ?? 0)
        
        guard goalWeight > 0 else {
            self.weightCircleView.setProgress(0, animated: true)
            return
        }
        let progress = min(max(currentWeight / goalWeight, 0), 1)
        if goalWeight > currentWeight{
            self.weightDroppedLabel.text = "Dropped - \(Int(goalWeight - currentWeight)) kg"
        }
        else{
            self.weightDroppedLabel.text = "Gained - \(Int(goalWeight - currentWeight)) kg"
        }
        self.weightCircleView.setProgress(CGFloat(progress), animated: true)
    }
    
    @IBAction func btnDays(_ sender: Any) {
        self.daysTableView.isHidden.toggle()
        if self.daysTableView.isHidden {
            self.tableHeightConstant.constant = 0
            self.dayView.isHidden = true
        }else{
            self.tableHeightConstant.constant = 190
            self.dayView.isHidden = false
        }
    }
    @IBAction func btnCurrentDecrement(_ sender: Any) {
        if self.currentGoalStatus > self.minWeight {
            self.currentGoalStatus -= 1
        } else {
            print("Minimum value reached")
        }
    }
    @IBAction func btnCurrentIncrement(_ sender: Any) {
        if self.currentGoalStatus < self.maxWeight {
            self.currentGoalStatus += 1
        } else {
            print("Maximum value reached")
        }
    }
    @IBAction func btnUpdateDecrement(_ sender: Any) {
        if self.weightGoalValue > self.minWeight {
            self.weightGoalValue -= 1
        } else {
            print("Minimum value reached")
        }
    }
    @IBAction func btnUpdateIncrement(_ sender: Any) {
        if self.weightGoalValue < self.maxWeight {
            self.weightGoalValue += 1
        } else {
            print("Maximum value reached")
        }
        
    }
    
    @IBAction func btnBack(_ sender: Any) {
        self.navigationController?.popViewController(animated: true)
    }
    
    
    func showBackConfirmationPopup() {
        self.callSaveWeightAPI()
    }
    
    
    func callSaveWeightAPI() {
        let dict = stepsData?.goal
        let currentTimestamp = Int(Date().timeIntervalSince1970)
        
        self.stepsTrackerVM?.setFitnessGoaltypeApi(
            type: String(dict?.type ?? 0),
            targetValue: updateGoalWeightLbl.text ?? "",
            epoch_Time: "\(currentTimestamp)",
            goal_date: dict?.goalDate ?? "",
            type_Id: String(dict?.typeID ?? 0),
            bmin: "",
            bmax: "",
            currentValue: self.currentStatusWeightLbl.text ?? ""
        )
    }
    func startLongPress(action: @escaping () -> Void) {
        self.longPressTimer = Timer.scheduledTimer(withTimeInterval: 0.15, repeats: true) { _ in
            action()
        }
    }
    
    func stopLongPress() {
        self.longPressTimer?.invalidate()
        self.longPressTimer = nil
    }
    
    @IBAction func btnSaveAction(_ sender: Any) {
        let currentWeight = self.stepsData?.currentValue?.value ?? "0"
        let goalWeight = self.stepsData?.goal?.targetValue ?? "0"
        
        if currentWeight == "\(self.currentGoalStatus)" &&
            goalWeight == "\(self.weightGoalValue)" {
            self.navigationController?.popViewController(animated: true)
        } else {
            self.showBackConfirmationPopup()
        }
    }
    
}


//Mark- UITableDataSource & UItableDelegates

extension WeightInTakeVC: UITableViewDelegate,UITableViewDataSource{
    func tableView(_ tableView: UITableView, numberOfRowsInSection section: Int) -> Int {
        if tableView == self.averageTableView{
            return self.weeklyEntriesData?.count ?? 0
        }else{
            return self.daysArray.count
        }
    }
    
    func tableView(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> UITableViewCell {
        if tableView == self.averageTableView{
            let cell = tableView.dequeueReusableCell(withIdentifier: "DailyAverageTableCell", for: indexPath) as! DailyAverageTableCell
            if (weeklyEntriesData?.count ?? 0) - 1 == indexPath.row {
                cell.hashLbl.isHidden = true
            }else{
                cell.hashLbl.isHidden = false
            }
            cell.daysLbl.text = weeklyEntriesData?[indexPath.row].weekDay ?? "0"
            cell.stepsLbl.text = "\(weeklyEntriesData?[indexPath.row].value ?? "0") kg"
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
        if tableView == self.daysTableView{
            self.daysLbl.text = daysArray[indexPath.row]
            self.daysTableView.isHidden = true
            self.tableHeightConstant.constant = 0
            self.dayView.isHidden = true
        }else{}
    }
    
    
    func setupLongPressButtons() {
        
        self.addLongPress(to: self.currentWeightIncrement) {
            if self.currentGoalStatus < self.maxWeight {
                self.currentGoalStatus += 10
            }
        }
        
        self.addLongPress(to: self.currentWightDecrement) {
            if self.currentGoalStatus > self.minWeight {
                self.currentGoalStatus -= 10
            }
        }
        
        self.addLongPress(to: self.updateBtnIncreament) {
            if self.weightGoalValue < self.maxWeight {
                self.weightGoalValue += 10
            }
        }
        
        self.addLongPress(to: self.updateBtnDecrement) {
            if self.weightGoalValue > self.minWeight {
                self.weightGoalValue -= 10
            }
        }
    }
    
    
    func addLongPress(to button: UIButton, action: @escaping () -> Void) {
        let gesture = UILongPressGestureRecognizer(target: self, action: #selector(handleLongPress(_:)))
        button.addGestureRecognizer(gesture)
        button.isUserInteractionEnabled = true
        
        objc_setAssociatedObject(button, &AssociatedActionKey, action, .OBJC_ASSOCIATION_RETAIN_NONATOMIC)
    }
    @objc func handleLongPress(_ gesture: UILongPressGestureRecognizer) {
        guard let button = gesture.view as? UIButton,
              let action = objc_getAssociatedObject(button, &AssociatedActionKey) as? () -> Void
        else { return }
        
        switch gesture.state {
        case .began:
            self.startLongPress(action: action)
        case .ended, .cancelled, .failed:
            self.stopLongPress()
        default:
            break
        }
    }
    
}

extension UIViewController{
    
    class RoundedBarChartRenderer: BarChartRenderer {
        override func drawDataSet(context: CGContext, dataSet: BarChartDataSetProtocol, index: Int) {
            guard let dataProvider = dataProvider else { return }
            let barData = dataProvider.barData
            let trans = dataProvider.getTransformer(forAxis: dataSet.axisDependency)
            let phaseY = animator.phaseY
            let barWidthHalf = (barData?.barWidth ?? 0.0) / 2.0
            
            for i in 0..<dataSet.entryCount {
                guard let entry = dataSet.entryForIndex(i) as? BarChartDataEntry else { continue }
                
                // Calculate bar coordinates
                let left = entry.x - barWidthHalf
                let right = entry.x + barWidthHalf
                let top = max(entry.y * phaseY, 0) // Ensure top is non-negative
                let bottom: CGFloat = 0 // Align to the base of the chart
                
                var barRect = CGRect(x: left, y: bottom, width: right - left, height: top - bottom)
                trans.rectValueToPixel(&barRect)  // Convert to pixel coordinates
                
                // Apply rounded corners dynamically based on bar height
                let cornerRadius = min(barRect.height / 4, 6) // Cap the radius at 6
                let path = UIBezierPath(roundedRect: barRect,
                                        byRoundingCorners: [.topLeft, .topRight],
                                        cornerRadii: CGSize(width: cornerRadius, height: cornerRadius))
                
                // Safely cycle through available colors
                let colorIndex = i % max(1, dataSet.colors.count) // Prevent index out of range
                
                let color = dataSet.color(atIndex:colorIndex)
                context.setFillColor(color.cgColor)
                context.addPath(path.cgPath)
                context.fillPath()
            }
        }
    }
    
    
}
extension WeightInTakeVC :StepsTrackerProtocol{
    func setCurrentValueForGoalByTypeSuccess() {    }
    
    
    func getFitnessDataByFitnessSuccess() {
        self.stepsData = self.stepsTrackerVM?.GetFitnessDataType?.fitnessData
        self.graphDataArray = self.stepsTrackerVM?.GetFitnessDataType?.graphData ?? []
        self.bargraph(yValues: self.graphDataArray ?? [])
        self.weeklyEntriesData = self.stepsTrackerVM?.GetFitnessDataType?.weeklyEntriesData ?? []
        self.averageTableView.reloadData()
        self.setUpDataOnView()
    }
    
    func StepsTrackerSuccess() {
        self.navigationController?.popViewController(animated: true)
    }
    
    func fitnessHomeDataSuccess() {    }
    
    func fitnessFilterGraphDaySuccess() {  }
    
    func tokenNil() {
        self.sceneDelegate?.setRoot()
    }
}


extension WeightInTakeVC{
    
    //MARK:  Graph updates
    
    func bargraph(yValues: [GraphDatum]) {
        var salesEntries = [BarChartDataEntry]()
        var weekdays = [String]()
        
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
                weekdays.append(dayStr)
            }
        }
        let chartDataSet = BarChartDataSet(entries: salesEntries, label: "Profit")
        chartDataSet.setColor(customRed)
        chartDataSet.drawValuesEnabled = false
        let chartData = BarChartData(dataSet: chartDataSet)
        chartData.barWidth = 0.3 // Adjust this value to control the bar width (0.4 is smaller than default 0.85)
        self.weightChart.data = chartData
        self.weightChart.legend.enabled = false
        self.weightChart.isUserInteractionEnabled = false
        self.weightChart.backgroundColor = UIColor(red: 73/255, green: 73/255, blue: 73/255, alpha: 1.0)
        self.weightChart.cornerRadius = 10
        self.weightChart.renderer = RoundedBarChartRenderer(dataProvider: self.weightChart, animator: self.weightChart.chartAnimator, viewPortHandler: self.weightChart.viewPortHandler)
        self.weightChart.notifyDataSetChanged()
        
        let xAxis = self.weightChart.xAxis
        xAxis.valueFormatter = IndexAxisValueFormatter(values: weekdays) // Custom labels like "Week 1", "Week 2"
        xAxis.labelPosition = .bottom
        xAxis.granularity = 1
        
        xAxis.labelCount = weekdays.count
        xAxis.avoidFirstLastClippingEnabled = false
        xAxis.drawGridLinesEnabled = false
        xAxis.centerAxisLabelsEnabled = false
        xAxis.labelRotationAngle = 0
        xAxis.drawLabelsEnabled = true// Rotate for better visibility
        xAxis.labelFont = .boldSystemFont(ofSize: 12)
        xAxis.labelTextColor = #colorLiteral(red: 0.6000000238, green: 0.6000000238, blue: 0.6000000238, alpha: 1)
        xAxis.axisLineWidth = 1
        xAxis.axisLineColor = #colorLiteral(red: 0.6000000238, green: 0.6000000238, blue: 0.6000000238, alpha: 1)
        xAxis.yOffset = 10
        self.weightChart.setExtraOffsets(left: 10, top: 20, right: 10, bottom: 20) // Space ABOVE the labels
        
        let leftAxis = weightChart.leftAxis
        let totalCount = Int(updateGoalWeightLbl.text ?? "") ?? 100
        
        let maxYValue = max(yValues.compactMap { Int($0.y ?? "") }.max() ?? 0, totalCount)// Get max data value
        leftAxis.labelCount = 5 // Labels: 0, 1,000, ..., 10,000
        leftAxis.axisMinimum = 5
        leftAxis.axisMaximum = Double(maxYValue)
        leftAxis.granularity = Double(maxYValue / 5)
        leftAxis.forceLabelsEnabled = true
        leftAxis.drawGridLinesEnabled = false
        leftAxis.labelFont = .boldSystemFont(ofSize: 12)
        leftAxis.labelTextColor = #colorLiteral(red: 0.6000000238, green: 0.6000000238, blue: 0.6000000238, alpha: 1)
        leftAxis.axisLineWidth = 1
        leftAxis.axisLineColor = #colorLiteral(red: 0.6000000238, green: 0.6000000238, blue: 0.6000000238, alpha: 1)
        self.weightChart.rightAxis.enabled = false
    }
    
}
