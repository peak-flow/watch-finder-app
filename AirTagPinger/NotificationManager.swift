import UserNotifications
import WatchKit

class NotificationManager: NSObject {
    static let shared = NotificationManager()
    
    private override init() {
        super.init()
        requestNotificationPermissions()
    }
    
    func requestNotificationPermissions() {
        UNUserNotificationCenter.current().requestAuthorization(options: [.alert, .sound, .badge]) { granted, error in
            if granted {
                print("Notification permissions granted")
            } else if let error = error {
                print("Error requesting notifications: \(error.localizedDescription)")
            }
        }
    }
    
    func scheduleDeviceAlert(for deviceName: String, in seconds: TimeInterval) {
        let content = UNMutableNotificationContent()
        content.title = "Find \(deviceName)"
        content.body = "Tap to open Find My and locate your \(deviceName)"
        content.sound = .default
        content.categoryIdentifier = "DEVICE_ALERT"
        
        let trigger = UNTimeIntervalNotificationTrigger(timeInterval: seconds, repeats: false)
        let request = UNNotificationRequest(identifier: UUID().uuidString, content: content, trigger: trigger)
        
        UNUserNotificationCenter.current().add(request) { error in
            if let error = error {
                print("Error scheduling notification: \(error.localizedDescription)")
            }
        }
    }
    
    func sendImmediateAlert(for deviceName: String) {
        // Haptic feedback
        WKInterfaceDevice.current().play(.notification)
        
        // Schedule immediate notification
        scheduleDeviceAlert(for: deviceName, in: 1)
    }
}