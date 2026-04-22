//
//  EventAndTaskManager.swift
//  Jarvis
//
//  Created by dharmani on 07/01/26.
//
import EventKit

enum RecurrenceType {
    case monthly
    case yearly
}

class EventAndTaskManager{
    static let shared = EventAndTaskManager()
    
    func createWeeklyReminder(title: String,notes: String?,startDate: Date,selectedTaskDays: [String],taskId:Int? = nil,reminderId:Int? = nil) {
        let store = EKEventStore()
        
        store.requestAccess(to: .reminder) { granted, _ in
            var weekdays: [EKWeekday] = []
            selectedTaskDays.forEach { id in
                if id == "1"{
                    weekdays.append(.monday)
                }
                else if id == "2"{
                    weekdays.append(.tuesday)
                }
                else if id == "3"{
                    weekdays.append(.wednesday)
                }
                else if id == "4"{
                    weekdays.append(.thursday)
                }
                else if id == "5"{
                    weekdays.append(.friday)
                }
                else if id == "6"{
                    weekdays.append(.saturday)
                }
                else if id == "7"{
                    weekdays.append(.sunday)
                }
            }
            let eventStore = EKEventStore()
            let reminder = EKReminder(eventStore: eventStore)
            
            reminder.title = title
            reminder.notes = notes
            
            reminder.dueDateComponents = Calendar.current.dateComponents(
                [.year, .month, .day, .hour, .minute],
                from: startDate
            )
            
            reminder.calendar = eventStore.defaultCalendarForNewReminders()
            
            let recurrenceDays = weekdays.map {
                EKRecurrenceDayOfWeek($0)
            }
            
            let recurrenceRule = EKRecurrenceRule(
                recurrenceWith: .weekly,
                interval: 1,
                daysOfTheWeek: recurrenceDays,
                daysOfTheMonth: nil,
                monthsOfTheYear: nil,
                weeksOfTheYear: nil,
                daysOfTheYear: nil,
                setPositions: nil,
                end: nil
            )
            
            reminder.addRecurrenceRule(recurrenceRule)
            
            do {
                try eventStore.save(reminder, commit: true)
                self.updateTaskID(id: reminder.calendarItemIdentifier, taskId: taskId,reminderId: reminderId)
                print("Reminder saved \(reminder.calendarItemIdentifier)")
            } catch {
                print("Error saving reminder:", error)
            }
        }
    }
    
    func updateWeeklyReminder(title: String,notes: String?,startDate: Date,selectedTaskDays: [String],id:String?) {
        if let calenderID = id{
            let store = EKEventStore()
            let calendar = Calendar.current
            
            store.requestAccess(to: .reminder) { granted, _ in
                guard granted else { return }
                
                guard let reminder = store.calendarItem(withIdentifier: calenderID) as? EKReminder else {
                    print("Task not found")
                    return
                }
                
                // Update fields
                reminder.title = title
                
                reminder.notes = notes
                
                reminder.dueDateComponents = calendar.dateComponents(
                    [.year, .month, .day, .hour, .minute],
                    from: startDate
                )
                
                
                do {
                    try store.save(reminder, commit: true)
                    print("Task updated")
                } catch {
                    print("Failed to update task: \(error)")
                }
            }
        }
    }
    
    
    func createOneDayTask(title: String,notes: String? = nil,dueDate: Date,taskId:Int? = nil,reminderId:Int? = nil) {
        let store = EKEventStore()
        
        store.requestAccess(to: .reminder) { granted, error in
            guard granted else { return }
            
            let reminder = EKReminder(eventStore: store)
            reminder.title = title
            reminder.notes = notes
            
            // Set calendar (default Reminders list)
            reminder.calendar = store.defaultCalendarForNewReminders()
            
            // Due date
            let components = Calendar.current.dateComponents(
                [.year, .month, .day, .hour, .minute],
                from: dueDate
            )
            reminder.dueDateComponents = components
            
            // Optional alert
            let alarm = EKAlarm(absoluteDate: dueDate)
            reminder.addAlarm(alarm)
            do {
                try store.save(reminder, commit: true)
                self.updateTaskID(id: reminder.calendarItemIdentifier, taskId: taskId,reminderId: reminderId)
                print("Reminder saved \(reminder.calendarItemIdentifier)")
            } catch {
                print("Error saving reminder:", error)
            }
        }
    }
    
    
    func updateOneDayTask(title: String,notes: String? = nil,dueDate: Date,id:String?) {
        if let calenderID = id{
            let store = EKEventStore()
            
            store.requestAccess(to: .reminder) { granted, error in
                guard granted else { return }
                
                guard let reminder = store.calendarItem(withIdentifier: calenderID) as? EKReminder else {
                    print("Task not found")
                    return
                }
                reminder.title = title
                reminder.notes = notes
                
                // Set calendar (default Reminders list)
                reminder.calendar = store.defaultCalendarForNewReminders()
                
                // Due date
                let components = Calendar.current.dateComponents(
                    [.year, .month, .day, .hour, .minute],
                    from: dueDate
                )
                reminder.dueDateComponents = components
                
                // Optional alert
                let alarm = EKAlarm(absoluteDate: dueDate)
                reminder.addAlarm(alarm)
                
                do {
                    try store.save(reminder, commit: true)
                    print("Reminder edit \(reminder.calendarItemIdentifier)")
                } catch {
                    print("Error saving reminder:", error)
                }
            }
        }
    }
    
    
    func createDailyTask(title: String,notes: String? = nil,dueDate: Date,taskId:Int? = nil,reminderId:Int? = nil) {
        let store = EKEventStore()
        
        store.requestAccess(to: .reminder) { granted, error in
            guard granted else {
                print("Reminder access denied")
                return
            }
            
            let reminder = EKReminder(eventStore: store)
            reminder.title = title
            reminder.notes = notes
            reminder.calendar = store.defaultCalendarForNewReminders()
            
            // Set time (today at given hour/minute)
            let components = Calendar.current.dateComponents(
                [.year, .month, .day, .hour, .minute],
                from: dueDate
            )
            reminder.dueDateComponents = components
            
            // Alarm
            if let date = Calendar.current.date(from: components) {
                let alarm = EKAlarm(absoluteDate: date)
                reminder.addAlarm(alarm)
            }
            
            // Daily recurrence
            let recurrenceRule = EKRecurrenceRule(
                recurrenceWith: .daily,
                interval: 1,
                end: nil
            )
            reminder.recurrenceRules = [recurrenceRule]
            
            do {
                try store.save(reminder, commit: true)
                self.updateTaskID(id: reminder.calendarItemIdentifier, taskId: taskId,reminderId: reminderId)
                print("Daily reminder added \(reminder.calendarItemIdentifier)")
            } catch {
                print("Failed to save reminder:", error)
            }
        }
    }
    
    
    
    func updateDailyTask(title: String,notes: String? = nil,dueDate: Date,id:String?) {
        if let calenderID = id{
            let store = EKEventStore()
            
            store.requestAccess(to: .reminder) { granted, error in
                guard granted else {
                    print("Reminder access denied")
                    return
                }
                
                guard let reminder = store.calendarItem(withIdentifier: calenderID) as? EKReminder else {
                    print("Task not found")
                    return
                }
                reminder.title = title
                reminder.notes = notes
                reminder.calendar = store.defaultCalendarForNewReminders()
                
                // Set time (today at given hour/minute)
                let components = Calendar.current.dateComponents(
                    [.year, .month, .day, .hour, .minute],
                    from: dueDate
                )
                reminder.dueDateComponents = components
                
                // Alarm
                if let date = Calendar.current.date(from: components) {
                    let alarm = EKAlarm(absoluteDate: date)
                    reminder.addAlarm(alarm)
                }
                
                // Daily recurrence
                let recurrenceRule = EKRecurrenceRule(
                    recurrenceWith: .daily,
                    interval: 1,
                    end: nil
                )
                reminder.recurrenceRules = [recurrenceRule]
                
                do {
                    try store.save(reminder, commit: true)
                    print("Daily reminder added \(reminder.calendarItemIdentifier)")
                } catch {
                    print("Failed to save reminder:", error)
                }
            }
        }
    }
    
    func createRecurringReminder(title: String,notes: String? = nil,recurrence: RecurrenceType,dueDate: Date,taskId:Int? = nil,reminderId:Int? = nil) {
        let store = EKEventStore()
        
        store.requestAccess(to: .reminder) { granted, error in
            guard granted else {
                print("Reminder access denied")
                return
            }
            let store = EKEventStore()
            
            let reminder = EKReminder(eventStore: store)
            reminder.title = title
            reminder.notes = notes
            reminder.calendar = store.defaultCalendarForNewReminders()
            
            let components = Calendar.current.dateComponents(
                [.year, .month, .day, .hour, .minute],
                from: dueDate
            )
            reminder.dueDateComponents = components
            
            // Alarm
            if let date = Calendar.current.date(from: components) {
                let alarm = EKAlarm(absoluteDate: date)
                reminder.addAlarm(alarm)
            }
            
            // Recurrence rule
            let frequency: EKRecurrenceFrequency = recurrence == .monthly ? .monthly : .yearly
            let rule = EKRecurrenceRule(
                recurrenceWith: frequency,
                interval: 1,
                end: nil
            )
            reminder.recurrenceRules = [rule]
            
            do {
                try store.save(reminder, commit: true)
                self.updateTaskID(id: reminder.calendarItemIdentifier, taskId: taskId,reminderId: reminderId)
                print("\(recurrence) reminder saved \(reminder.calendarItemIdentifier)")
            } catch {
                print("Error saving reminder:", error)
            }
        }
    }
    
    
    func updateRecurringReminder(title: String,notes: String? = nil,recurrence: RecurrenceType,dueDate: Date,id:String?) {
        if let calenderID = id{
            let store = EKEventStore()
            
            store.requestAccess(to: .reminder) { granted, error in
                guard granted else {
                    print("Reminder access denied")
                    return
                }
                let store = EKEventStore()
                
                guard let reminder = store.calendarItem(withIdentifier: calenderID) as? EKReminder else {
                    print("Task not found")
                    return
                }
                reminder.title = title
                reminder.notes = notes
                reminder.calendar = store.defaultCalendarForNewReminders()
                
                let components = Calendar.current.dateComponents(
                    [.year, .month, .day, .hour, .minute],
                    from: dueDate
                )
                reminder.dueDateComponents = components
                
                // Alarm
                if let date = Calendar.current.date(from: components) {
                    let alarm = EKAlarm(absoluteDate: date)
                    reminder.addAlarm(alarm)
                }
                
                // Recurrence rule
                let frequency: EKRecurrenceFrequency = recurrence == .monthly ? .monthly : .yearly
                let rule = EKRecurrenceRule(
                    recurrenceWith: frequency,
                    interval: 1,
                    end: nil
                )
                reminder.recurrenceRules = [rule]
                
                do {
                    try store.save(reminder, commit: true)
                    print("\(recurrence) reminder saved \(reminder.calendarItemIdentifier)")
                } catch {
                    print("Error saving reminder:", error)
                }
            }
        }
    }
    
    func deleteTask(on date: Date, calendarId: String, allSeriesDelete:Bool) {
        let store = EKEventStore()
        let calendar = Calendar.current
        
        store.requestAccess(to: .reminder) { granted, error in
            guard granted else { return }
            
            let calendars = store.calendars(for: .reminder)
            let predicate = store.predicateForReminders(in: calendars)
            
            store.fetchReminders(matching: predicate) { reminders in
                guard let reminders = reminders else { return }
                
                // Filter by date and optionally by task ID
                if let reminderToDelete = reminders.first(where: {
                    let matchesDate = $0.dueDateComponents?.date.map {
                        calendar.isDate($0, inSameDayAs: date)
                    } ?? false
                    return matchesDate && $0.calendarItemIdentifier == calendarId
                }) {
                    do {
                        if allSeriesDelete{
                            try store.remove(reminderToDelete, commit: true)
                            print("Deleted reminder: \(reminderToDelete.title ?? "")")
                        }
                        else{
                            reminderToDelete.isCompleted = true
                            reminderToDelete.completionDate = Date()
                            try store.save(reminderToDelete, commit: true)
                            print("Complete reminder: \(reminderToDelete.title ?? "")")
                        }
                    } catch {
                        print("Failed to delete reminder: \(error)")
                    }
                } else {
                    print("No reminder found on \(date) with given ID")
                }
            }
        }
    }
    
    
    func deleteAllSeriesReminder(reminderExternalId: String) {
        let store = EKEventStore()

        store.requestAccess(to: .reminder) { granted, _ in
            guard granted else { return }

            if let reminder = store.calendarItem(
                withIdentifier: reminderExternalId
            ) as? EKReminder {
                do {
                    try store.remove(reminder, commit: true)
                    print("Deleted entire reminder series")
                } catch {
                    print("Failed to delete reminder: \(error)")
                }
            } else {
                print("Reminder not found")
            }
        }
    }
    
    
    func markCompleteTask(on date: Date, calendarId: String) {
        let store = EKEventStore()
        let calendar = Calendar.current
        
        store.requestAccess(to: .reminder) { granted, error in
            guard granted else { return }
            
            let calendars = store.calendars(for: .reminder)
            let predicate = store.predicateForReminders(in: calendars)
            
            store.fetchReminders(matching: predicate) { reminders in
                guard let reminders = reminders else { return }
                
                // Filter by date and optionally by task ID
                if let reminderToDelete = reminders.first(where: {
                    let matchesDate = $0.dueDateComponents?.date.map {
                        calendar.isDate($0, inSameDayAs: date)
                    } ?? false
                    return matchesDate && $0.calendarItemIdentifier == calendarId
                }) {
                    do {
                        reminderToDelete.isCompleted = true
                        reminderToDelete.completionDate = Date()
                        try store.save(reminderToDelete, commit: true)
                        print("Complete reminder: \(reminderToDelete.title ?? "")")
                    } catch {
                        print("Failed to delete reminder: \(error)")
                    }
                } else {
                    print("No reminder found on \(date) with given ID")
                }
            }
        }
    }
    
    func updateTaskID(id:String,taskId:Int?,reminderId:Int?){
        if let taskID = taskId{
            let finalUrl = Constant.baseUrl + "updateCalendarIdInTask/\(taskID)"
            UserApiModel().updateTaskID(model: ["calendar_id":id], urls: finalUrl)
        }
        else if let reminderID = reminderId{
            let finalUrl = Constant.baseUrl + "updateCalendarIdInReminder/\(reminderID)"
            UserApiModel().updateTaskID(model: ["calendar_id":id], urls: finalUrl)
        }
    }
}
