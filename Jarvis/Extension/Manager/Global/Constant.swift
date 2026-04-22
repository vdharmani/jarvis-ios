//
//  Constant.swift
//  Hailup
//
//  Created by Dharmani Apps on 19/01/24.
//

import Foundation
import UIKit

class Constant: NSObject {
    
    //    Test URL
    //    static let baseUrl = ""
    //    Live Url =
    static let baseUrl = "http://161.97.132.85/D2/jarvis/public/api/v1/"
    //    static let sharedSecret = "341c528249af4cfdb41f8c28460ab063"
    static let deviceType = "2"
    func setLoginType(){
        UserDefaults.standard.set(0, forKey: "selectedMenuIndex")
        let nav = UINavigationController(rootViewController: SignUpVC())
        DataManager.token = nil
        nav.isNavigationBarHidden = true
        let window = UIApplication.shared.windows[0]
        window.rootViewController = nav
        window.makeKeyAndVisible()
    }
}

//MARK:  Api's url
struct ApiName {
    static let signupApi = "signup"
    static let loginApi = "login"
    static let voiceOnboardingApi = "getOnboardingScreensStaticData"
    static let forgotApi = "forgetPassword"
    static let appleLogin = "appleLogin"
    static let googleLogin = "googleLogin"
    static let addNameApi = "addOwnProfile"
    static let onBoardingStep = "updateNewUserOnboarding"
    static let getProfileApi = "getProfile"
    static let updateUserPreference = "updateUserPreference"
    static let updateUserNotificationPreference = "updateUserNotificationPreference"
    static let editProfile =  "editProfile"
    static let changePassword = "changePassword"
    static let addTask = "addTask"
    static let updateTask = "updateTask"
    static let deleteTask = "deleteTask"
    static let markTaskAsComplete = "markTaskAsComplete"

    static let logoutApi = "logout"
    static let deleteApi = "deleteAccount"
    static let addEvent = "addEvent"
    static let setFitnessGoalType = "setFitnessGoalByType"
    static let getFitnessGraphDataByDayFilterByFitnessType = "getFitnessGraphDataByDayFilterByFitnessType"
    static let getFitnessDataByFitnessType = "getFitnessDataByFitnessType"
    static let setCurrentValueForGoalByType = "setCurrentValueForGoalByType"
    static let ItunesMusic = "connectDisconnectITune"
    static let getUserNotificationPreference = "getUserNotificationPreference"
    static let addOtherLocation = "addOtherLocationType"
    static let getUserLocationType = "getUserLocationsWithType"
    static let deleteLocationById = "deleteUserLocation/"
    static let makeLocationDefault = "makeUserLocationDefault/"
    
    static let getEvents = "getEvents"
    static let getEventsId = "getEvent/1"
    static let editEvent = "updateEvent"
    static let addReminder = "addReminder"
    static let getReminder = "getReminders"
    static let getReminderID = "getReminder/1"
    static let updateReminderID = "updateReminder"
    static let deleteEvent = "deleteEvent"
    static let deleteReminder = "deleteReminder"
    static let getAllTask = "getAllTask"
    static let getTaskId = "getTask/2"
    static let updateTaskId = "updateTask/1"
    static let deleteTaskId = "deleteTask/1"
    static let addUserLocationToSpecificType = "addUserLocationToSpecificType"
    static let getUserProfile = "getUserProfiles"
    static let homeApiData = "homeData"
    static let getUserFitnessHome = "getUserFitnessHomeData"
    
    static let notificationlistApi = "notifications"
    static let notificationsDelete = "notifications/"
    static let notificationIDApi = "notifications/"
    static let getMusic = "getMusic"
    static let saveMusic = "saveMusic"
    static let getLanguagesToTalkWithJarvis = "getLanguagesToTalkWithJarvis"
    static let selectLanguageToTalkWithJarvis = "selectLanguageToTalkWithJarvis"
    
    
    
    static let updateStatus = "api/update-last-login-time"
    
    static let verifyEmailStatus = "api/email-verify-status.php"
    static let emailVerify = "api/verify-email.php"
    static let contactUs = "contact-us.php"
    static let privacy = "privacy-policy.php"
    static let termsConditions = "terms-and-conditions.php"
    static let homeApi = "api/dashboard-counts.php"
    static let loadOfferApi = "api/load-offers.php"
    static let loadOfferDetailApi = "api/load-offer-details.php"
    static let createRoomApi = "api/create-room.php"
    static let loadTransitApi = "api/load-in-transits.php"
    static let loadTransitDetailApi = "api/load-in-transit-details.php"
    static let acceptLoadOffer = "api/accept-load-offer.php"
    static let rejectLoadOffer = "api/reject-load-offer.php"
    static let markasComplete = "api/compete-load-offer.php"
    static let payrolls = "api/payrolls.php"
    static let payrollStatus = "api/payroll_details.php"
    static let notification = "api/notifications.php"
    static let notificationReadStatus = "api/update-notification-read-status.php"
    static let chatListApi = "api/get-all-chat-users.php"
    static let sendMessageApi = "api/send-message.php"
    static let deleteChatListApi = "api/delete-chat.php"
    static let getAllMessageApi = "api/get-all-message.php"
    static let unreadMsg = "api/update-unread-message.php"
    
    static let saveMusic1 = "saveMusic"
    
}

func getAppEnv()->String {
#if DEBUG
    return "staging"
#else
    return "live"
#endif
}
class NavigationController: UINavigationController {
    override init(nibName nibNameOrNil: String?, bundle nibBundleOrNil: Bundle?) {
        super.init(nibName: nibNameOrNil, bundle: nibBundleOrNil)
        self.navigationBar.isHidden = true
    }
    
    required init?(coder aDecoder: NSCoder) {
        super.init(coder: aDecoder)
    }
    
    
    override init(rootViewController: UIViewController) {
        super.init(rootViewController: rootViewController)
        self.navigationBar.isHidden = true
        //        self.interactivePopGestureRecognizer?.isEnabled = true
    }
    
}

class ConstantStringMsg:NSObject{
    static let appName = "Jarvis"
    static let wrongMessage = "Something went wrong"
    static let OkTitle = "OK"
    static let CancelTitle = "Cancel"
    static let DoneTitle = "Done"
    static let appleTitle = "Apple Sign-In"
    static let errorTitle = "ERROR"
    static let firstName = "Please enter your first name" //
    static let reminder = "Please enter reminder name" //
    static let addtask = "Please enter task name" //
    static let event = "Please enter event name" //
    static let loactions = "Please enter locations name" //
    static let selectOption = "Please select any option"
    static let announceTitle = "Please enter announces" //
    static let selectDate = "Please select date" //
    static let selectstartDate = "Please select start date" //
    static let selectendDate = "Please select end date" //
    static let latlong = "Please get user location." //
    static let selectDay = "Please select day" //
    
    static let selectTime = "Please select time" //
    static let selectstartTime = "Please select start time" //
    static let selectendTime = "Please select end time" //
    
    static let reminderFor = "Please select reminder text" //
    static let taskFor = "Please select task" //
    
    static let selectRepeat = "Please select repeat content" //
    static let addEventLocation = "Please select location."
    static let firstNameValid = "First name contains invalid characters like numbers and special characters. Please use only permitted characters."//
    static let firstNameCount = "First name should not exceed 25 characters."//
    static let lastNameCount = "Last name should not exceed 25 characters."//
    
    static let lastNameValid = "Last name contains invalid characters like numbers and special characters. Please use only permitted characters."//
    static let NameValid = "First name contains invalid characters like numbers and special characters. Please use only permitted characters."//
    static let truckNumber = "Please enter your truck number"
    static let dLNumber = "Please enter DL number"
    static let currentPassword = "Please enter your current password" //
    static let newPassword = "Please enter your new password"//
    static let confirmNewPassword = "Please re-enter your new password."//
    static let reMatchPassword = "New and Re-enter new password not matching"//
    static let oldMatchPassword = "The new password cannot be the same as the current password."//
    static let lastName = "Please enter your last name"//
    static let emailAddress = "Please enter your email address."//
    static let validEmailAddress = "Please enter a valid email address."//
    static let password = "Please enter your password" //
    static let dateofBirth = "Please select your date of birth" //
    static let phone = "Please enter phone number"
    static let phoneValid = "Please enter a valid phone number."//
    static let validpassword = "Password must be at least 6 characters long."//
    static let validCountpassword = "Password must not exceed maximum 20 charcters"
    static let validProperpassword = "Password must include at least 1 uppercase, 1 lowercase, 1 number, and 1 special character."
    
    static let validSignature = "Please add signature to accept."
    static let termCondition = "Please agree to the terms and conditions."//
    static let internetConnection = "No internet connection. Please check your network and try again."
    
    
    static let dailyStepGoal = "Please enter your daily step goal"
    static let dailyWaterIntakeGoal = "Please enter your daily water intake goal"
    static let dailyCalories = "Please enter your daily calorie goal"
    static let weightGoal = "Please enter your weight goal"
    static let sleepGoal = "Please enter your sleep goal"


}
