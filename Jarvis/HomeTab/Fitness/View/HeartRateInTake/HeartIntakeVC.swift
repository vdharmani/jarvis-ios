//
//  HeartIntakeVC.swift
//  Jarvis
//
//  Created by dr mac on 28/01/25.
//

import UIKit
import DGCharts

class HeartIntakeVC: UIViewController {
    @IBOutlet weak var dayView: UIView!
    @IBOutlet weak var averageTableView: UITableView!
    @IBOutlet weak var tableHeightConst: NSLayoutConstraint!
    @IBOutlet weak var daysTableView: UITableView!
    @IBOutlet weak var heartBarGraph: BarChartView!
    @IBOutlet weak var daysLbl: UILabel!
    @IBOutlet weak var maxBpLbl: UILabel!
    @IBOutlet weak var minimumBPLbl: UILabel!
    @IBOutlet weak var currentHeartLbl: UILabel!
    @IBOutlet weak var heartCircle: JKCircleView!
    @IBOutlet weak var heartTopLbl: UILabel!
    var stepsTrackerVM:StepsTrackerVM?
    var graphDataArray: [GraphDatum]?
    var weeklyEntriesData: [WeeklyEntriesData]?
    var stepsData : FitnessTrackerData?
    let nowss = Date()
    let startOfDay = Calendar.current.startOfDay(for: Date())
    var minBPM = String()
    var maxBPM = String()
    let customRed = UIColor(red: 224/255, green: 27/255, blue: 37/255, alpha: 1.0)
    var daysArray = ["7 Days","30 Days","90 Days","365 Days"]
    var fitnessTrackerArray: [FitnessTrackerData]?
    
    var updateBPmax : Int = 0 {
        didSet {
            maxBpLbl.text = "\(updateBPmax)"
            UserDefaults.standard.set(updateBPmax, forKey: "updateBPmax") // Save
        }
    }
    var updateBPmin : Int = 0 {
        didSet {
            minimumBPLbl.text = "\(updateBPmin)"
            UserDefaults.standard.set(updateBPmin, forKey: "updateBPmin") // Save
        }
    }
    
    override func viewDidLoad() {
        super.viewDidLoad()
        self.daysTableView.delegate = self
        self.daysTableView.dataSource = self
        self.daysTableView.register(UINib(nibName: "StepsDaysTableCell", bundle: nil), forCellReuseIdentifier: "StepsDaysTableCell")
        self.averageTableView.delegate = self
        self.averageTableView.dataSource = self
        self.averageTableView.register(UINib(nibName: "DailyAverageTableCell", bundle: nil), forCellReuseIdentifier: "DailyAverageTableCell")
        self.setDataOnView()
        self.stepsTrackerVM = StepsTrackerVM(observer: self)
    }
    
    
    override func viewWillAppear(_ animated: Bool) {
        super.viewWillAppear(animated)
        self.stepsTrackerVM?.getFitnessDataByFitnessType(typeId: "5", type: "4", epochTime: "\(Int(Date().timeIntervalSince1970))")
        
    }
    
    override func viewDidAppear(_ animated: Bool) {
        super.viewDidAppear(animated)
        
    }
    
    @IBAction func btnBack(_ sender: Any) {
        self.navigationController?.popViewController(animated: true)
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
}

//MARK: - UITableDataSource & UItableDelegates

extension HeartIntakeVC: UITableViewDelegate,UITableViewDataSource{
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
            cell.daysLbl.text = weeklyEntriesData?[indexPath.row].weekDay ?? ""
            cell.stepsLbl.text = "\(weeklyEntriesData?[indexPath.row].value ?? "") BPM"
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
        }else{}
    }
    
}
//MARK: - StepsTrackerProtocol

extension HeartIntakeVC :StepsTrackerProtocol{
    func setCurrentValueForGoalByTypeSuccess() {
        self.graphDataArray = self.stepsTrackerVM?.GetFitnessDataType?.graphData ?? []
    }
    
    func getFitnessDataByFitnessSuccess() {
        self.stepsData = self.stepsTrackerVM?.GetFitnessDataType?.fitnessData
        self.graphDataArray = self.stepsTrackerVM?.GetFitnessDataType?.graphData ?? []
        self.bargraph(yValues: self.graphDataArray ?? [])
        self.weeklyEntriesData = self.stepsTrackerVM?.GetFitnessDataType?.weeklyEntriesData ?? []
        self.averageTableView.reloadData()
        self.setDataOnView()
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
    }
    
    func fitnessFilterGraphDaySuccess() {
        print("fitnessFilterGraphDaySuccess")
        
    }
    
    func tokenNil() {
        self.sceneDelegate?.setRoot()

    }
    
    
}

extension HeartIntakeVC{
    //MARK: Graph Details ---------
    
    func bargraph(yValues: [GraphDatum]) {
        var salesEntries = [BarChartDataEntry]()
        var salesLabels = [String]()
        
        let calendar = Calendar.current
        let dateFormatter = DateFormatter()
        dateFormatter.dateFormat = "EEE" // Mon, Tue, etc.
        
        // Last 7 days including today
        for i in (0...6).reversed() { // 0 = today
            if let date = calendar.date(byAdding: .day, value: -i, to: Date()) {
                let dayStr = dateFormatter.string(from: date) // "Mon", "Tue"
                
                // Try to find GraphDatum for this day
                let value = yValues.first(where: { datum in
                    if let x = datum.x {
                        // Match by prefix or full date depending on your API
                        return x.lowercased().hasPrefix(dayStr.lowercased())
                    }
                    return false
                }).flatMap { Double($0.y ?? "") } ?? 0.0
                
                salesEntries.append(BarChartDataEntry(x: Double(salesEntries.count), y: value))
                salesLabels.append(dayStr)
            }
        }
        
        // Chart dataset
        let chartDataSet = BarChartDataSet(entries: salesEntries, label: "Heart Rate")
        chartDataSet.setColor(customRed)
        chartDataSet.drawValuesEnabled = false
        
        let chartData = BarChartData(dataSet: chartDataSet)
        chartData.barWidth = 0.3
        
        self.heartBarGraph.data = chartData
        self.heartBarGraph.legend.enabled = false
        self.heartBarGraph.isUserInteractionEnabled = false
        self.heartBarGraph.backgroundColor = UIColor(red: 73/255, green: 73/255, blue: 73/255, alpha: 1.0)
        self.heartBarGraph.cornerRadius = 10
        self.heartBarGraph.renderer = RoundedBarChartRenderer(
            dataProvider: self.heartBarGraph,
            animator: self.heartBarGraph.chartAnimator,
            viewPortHandler: self.heartBarGraph.viewPortHandler
        )
        self.heartBarGraph.notifyDataSetChanged()
        
        // X-Axis
        let xAxis = self.heartBarGraph.xAxis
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
        let leftAxis = self.heartBarGraph.leftAxis
        leftAxis.axisMinimum = 0
        let maxYValue = max(salesEntries.map { $0.y }.max() ?? 0, Double(self.updateBPmax))
        leftAxis.axisMaximum = maxYValue
        leftAxis.labelCount = 5
        leftAxis.granularity = maxYValue / 5
        leftAxis.drawGridLinesEnabled = false
        leftAxis.labelFont = .boldSystemFont(ofSize: 12)
        leftAxis.labelTextColor = UIColor(white: 0.6, alpha: 1)
        
        self.heartBarGraph.rightAxis.enabled = false
        self.heartBarGraph.setExtraOffsets(left: 10, top: 20, right: 10, bottom: 20)
    }

    
    //MARK: UI UPDate Details ---------
    func setDataOnView(){
        let steps = "\(self.stepsData?.currentValue?.value ?? "0")"
        let trimmedSteps = steps.replacingOccurrences(of: " BPM", with: "")
        let fullText = "Your Heart Rate Today is \n \(trimmedSteps) BPM"
        let attributedText = NSMutableAttributedString(string: fullText)
        
        attributedText.addAttribute(.foregroundColor, value: customRed, range: (fullText as NSString).range(of: steps))
        attributedText.addAttribute(.foregroundColor, value: customRed, range: (fullText as NSString).range(of: steps))
        attributedText.addAttribute(.foregroundColor, value: customRed, range: (fullText as NSString).range(of: " BPM"))
        attributedText.addAttribute(.foregroundColor, value: UIColor.white, range: (fullText as NSString).range(of: "Your Heart Rate Today is "))
        
        self.heartTopLbl.attributedText = attributedText
        self.currentHeartLbl.text = "\(self.stepsData?.currentValue?.value ?? "0")"
        self.minimumBPLbl.text = "\(self.stepsTrackerVM?.GetFitnessDataType?.fitnessData?.goal?.metadata?.bpmMin ?? "0") BPM"
        self.maxBpLbl.text = "\(self.stepsTrackerVM?.GetFitnessDataType?.fitnessData?.goal?.metadata?.bpmMax ?? "0") BPM"
    }
    
}
