import SwiftUI
import WatchKit

struct ContentView: View {
    @State private var devices = [
        Device(name: "Keys", icon: "key.fill", lastSeen: Date()),
        Device(name: "Wallet", icon: "creditcard.fill", lastSeen: Date(timeIntervalSinceNow: -300)),
        Device(name: "Backpack", icon: "bag.fill", lastSeen: Date(timeIntervalSinceNow: -600)),
        Device(name: "Car", icon: "car.fill", lastSeen: Date(timeIntervalSinceNow: -900))
    ]
    
    var body: some View {
        NavigationView {
            List(devices) { device in
                DeviceRow(device: device)
            }
            .navigationTitle("My Devices")
        }
    }
}

struct Device: Identifiable {
    let id = UUID()
    let name: String
    let icon: String
    let lastSeen: Date
}

struct DeviceRow: View {
    let device: Device
    @State private var isAnimating = false
    
    var body: some View {
        HStack {
            Image(systemName: device.icon)
                .foregroundColor(.blue)
                .font(.title3)
                .scaleEffect(isAnimating ? 1.2 : 1.0)
                .animation(.easeInOut(duration: 0.5).repeatCount(3, autoreverses: true), value: isAnimating)
            
            VStack(alignment: .leading, spacing: 2) {
                Text(device.name)
                    .font(.headline)
                Text(timeAgoString(from: device.lastSeen))
                    .font(.caption2)
                    .foregroundColor(.gray)
            }
            
            Spacer()
            
            Button(action: {
                pingDevice()
            }) {
                Image(systemName: "speaker.wave.3.fill")
                    .foregroundColor(.green)
            }
            .buttonStyle(PlainButtonStyle())
            .frame(width: 44, height: 44)
        }
        .padding(.vertical, 4)
    }
    
    func pingDevice() {
        // Haptic feedback
        WKInterfaceDevice.current().play(.click)
        
        // Animate the icon
        withAnimation {
            isAnimating = true
        }
        
        // Reset animation after delay
        DispatchQueue.main.asyncAfter(deadline: .now() + 1.5) {
            isAnimating = false
        }
        
        // Open Find My app (this is the closest we can get to pinging AirTags)
        if let url = URL(string: "findmy://") {
            WKExtension.shared().openSystemURL(url)
        }
    }
    
    func timeAgoString(from date: Date) -> String {
        let interval = Date().timeIntervalSince(date)
        
        if interval < 60 {
            return "Just now"
        } else if interval < 3600 {
            let minutes = Int(interval / 60)
            return "\(minutes) min ago"
        } else if interval < 86400 {
            let hours = Int(interval / 3600)
            return "\(hours) hour\(hours == 1 ? "" : "s") ago"
        } else {
            let days = Int(interval / 86400)
            return "\(days) day\(days == 1 ? "" : "s") ago"
        }
    }
}

struct ContentView_Previews: PreviewProvider {
    static var previews: some View {
        ContentView()
    }
}