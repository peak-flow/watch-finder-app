import SwiftUI
import WatchKit
import MapKit

struct DeviceDetailView: View {
    let device: Device
    @State private var isPinging = false
    @State private var showingLocationOptions = false
    
    var body: some View {
        ScrollView {
            VStack(spacing: 15) {
                // Device Icon
                Image(systemName: device.icon)
                    .font(.system(size: 50))
                    .foregroundColor(.blue)
                    .scaleEffect(isPinging ? 1.3 : 1.0)
                    .animation(.easeInOut(duration: 0.5).repeatCount(5, autoreverses: true), value: isPinging)
                
                Text(device.name)
                    .font(.title3)
                    .fontWeight(.semibold)
                
                Text("Last seen: \(timeAgoString(from: device.lastSeen))")
                    .font(.caption)
                    .foregroundColor(.gray)
                
                // Action Buttons
                VStack(spacing: 10) {
                    Button(action: {
                        playSound()
                    }) {
                        Label("Play Sound", systemImage: "speaker.wave.3.fill")
                            .frame(maxWidth: .infinity)
                    }
                    .buttonStyle(BorderedButtonStyle(tint: .green))
                    
                    Button(action: {
                        openFindMy()
                    }) {
                        Label("Open Find My", systemImage: "location.fill")
                            .frame(maxWidth: .infinity)
                    }
                    .buttonStyle(BorderedButtonStyle(tint: .blue))
                    
                    Button(action: {
                        setReminder()
                    }) {
                        Label("Set Reminder", systemImage: "bell.fill")
                            .frame(maxWidth: .infinity)
                    }
                    .buttonStyle(BorderedButtonStyle(tint: .orange))
                }
                .padding(.top, 10)
            }
            .padding()
        }
        .navigationTitle(device.name)
        .navigationBarTitleDisplayMode(.inline)
    }
    
    func playSound() {
        isPinging = true
        
        // Haptic feedback pattern
        WKInterfaceDevice.current().play(.click)
        
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.3) {
            WKInterfaceDevice.current().play(.click)
        }
        
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.6) {
            WKInterfaceDevice.current().play(.success)
        }
        
        // Open Find My app to actually trigger the sound
        openFindMy()
        
        // Reset animation
        DispatchQueue.main.asyncAfter(deadline: .now() + 2.5) {
            isPinging = false
        }
    }
    
    func openFindMy() {
        if let url = URL(string: "findmy://") {
            WKExtension.shared().openSystemURL(url)
        }
    }
    
    func setReminder() {
        NotificationManager.shared.scheduleDeviceAlert(for: device.name, in: 300) // 5 minutes
        WKInterfaceDevice.current().play(.success)
    }
    
    func timeAgoString(from date: Date) -> String {
        let interval = Date().timeIntervalSince(date)
        
        if interval < 60 {
            return "Just now"
        } else if interval < 3600 {
            let minutes = Int(interval / 60)
            return "\(minutes) minute\(minutes == 1 ? "" : "s") ago"
        } else if interval < 86400 {
            let hours = Int(interval / 3600)
            return "\(hours) hour\(hours == 1 ? "" : "s") ago"
        } else {
            let days = Int(interval / 86400)
            return "\(days) day\(days == 1 ? "" : "s") ago"
        }
    }
}