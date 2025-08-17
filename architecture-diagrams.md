# AirTag Pinger watchOS App - Architecture Documentation

This document provides comprehensive architecture diagrams for the AirTag Pinger watchOS application, analyzing the codebase structure, data flow, and system interactions.

## 1. Component/Class Hierarchy Diagram

```mermaid
classDiagram
    class AirTagPingerApp {
        +@WKExtensionDelegateAdaptor delegate
        +body: some Scene
    }
    
    class ExtensionDelegate {
        +applicationDidFinishLaunching()
        +applicationDidBecomeActive()
        +applicationWillResignActive()
    }
    
    class ContentView {
        -@State devices: [Device]
        +body: some View
    }
    
    class Device {
        +id: UUID
        +name: String
        +icon: String
        +lastSeen: Date
    }
    
    class DeviceRow {
        +device: Device
        -@State isAnimating: Bool
        +body: some View
        +pingDevice()
        +timeAgoString(from: Date) String
    }
    
    class DeviceDetailView {
        +device: Device
        -@State isPinging: Bool
        -@State showingLocationOptions: Bool
        +body: some View
        +playSound()
        +openFindMy()
        +setReminder()
        +timeAgoString(from: Date) String
    }
    
    class NotificationManager {
        +shared: NotificationManager
        -init()
        +requestNotificationPermissions()
        +scheduleDeviceAlert(for: String, in: TimeInterval)
        +sendImmediateAlert(for: String)
    }
    
    AirTagPingerApp --> ExtensionDelegate : delegates to
    AirTagPingerApp --> ContentView : contains
    ContentView --> Device : manages array of
    ContentView --> DeviceRow : displays
    DeviceRow --> Device : references
    DeviceRow --> DeviceDetailView : navigates to
    DeviceDetailView --> Device : references
    DeviceDetailView --> NotificationManager : uses
    NotificationManager --> WKInterfaceDevice : uses for haptics
```

## 2. Data Flow Diagram

```mermaid
flowchart TD
    A[App Launch] --> B[ContentView Initialization]
    B --> C[Device Array Creation]
    C --> D{Static Device Data}
    D --> E[Keys Device]
    D --> F[Wallet Device]
    D --> G[Backpack Device]
    D --> H[Car Device]
    
    E --> I[DeviceRow Rendering]
    F --> I
    G --> I
    H --> I
    
    I --> J[Device Information Display]
    J --> K[Device Name]
    J --> L[Device Icon]
    J --> M[Last Seen Time]
    J --> N[Ping Button]
    
    N --> O{User Interaction}
    O --> P[Quick Ping Action]
    O --> Q[Navigate to Detail View]
    
    P --> R[Haptic Feedback]
    P --> S[Icon Animation]
    P --> T[Open Find My App]
    
    Q --> U[DeviceDetailView]
    U --> V[Detailed Device Info]
    U --> W[Action Buttons]
    
    W --> X[Play Sound Action]
    W --> Y[Open Find My Action]
    W --> Z[Set Reminder Action]
    
    X --> AA[Enhanced Haptic Pattern]
    X --> T
    Y --> T
    Z --> BB[NotificationManager]
    
    BB --> CC[Schedule Notification]
    CC --> DD[UserNotifications Framework]
    
    style A fill:#e1f5fe
    style T fill:#c8e6c9
    style BB fill:#fff3e0
    style DD fill:#fce4ec
```

## 3. Sequence Diagram - Ping Functionality

```mermaid
sequenceDiagram
    participant U as User
    participant DR as DeviceRow
    participant WK as WKInterfaceDevice
    participant WE as WKExtension
    participant FM as Find My App
    
    U->>DR: Taps ping button
    activate DR
    
    DR->>WK: play(.click)
    WK-->>U: Haptic feedback
    
    DR->>DR: withAnimation { isAnimating = true }
    DR-->>U: Icon scale animation starts
    
    DR->>WE: openSystemURL("findmy://")
    activate WE
    
    WE->>FM: Launch Find My app
    activate FM
    FM-->>U: Find My app opens
    
    DR->>DR: DispatchQueue.main.asyncAfter(1.5s)
    DR->>DR: isAnimating = false
    DR-->>U: Animation stops
    deactivate DR
    
    U->>FM: Navigate to device & ping
    FM-->>U: Device plays sound
    deactivate FM
    deactivate WE
```

## 4. Enhanced Sequence Diagram - Detail View Ping with Notifications

```mermaid
sequenceDiagram
    participant U as User
    participant DDV as DeviceDetailView
    participant WK as WKInterfaceDevice
    participant NM as NotificationManager
    participant UN as UserNotifications
    participant WE as WKExtension
    participant FM as Find My App
    
    U->>DDV: Taps "Play Sound"
    activate DDV
    
    DDV->>DDV: isPinging = true
    DDV-->>U: Icon animation starts
    
    DDV->>WK: play(.click)
    WK-->>U: First haptic
    
    DDV->>WK: play(.click) after 0.3s
    WK-->>U: Second haptic
    
    DDV->>WK: play(.success) after 0.6s
    WK-->>U: Success haptic
    
    DDV->>WE: openSystemURL("findmy://")
    WE->>FM: Launch Find My app
    FM-->>U: Find My opens
    
    DDV->>DDV: Reset animation after 2.5s
    deactivate DDV
    
    alt User taps "Set Reminder"
        U->>DDV: Taps "Set Reminder"
        activate DDV
        DDV->>NM: scheduleDeviceAlert(deviceName, 300s)
        activate NM
        NM->>UN: UNNotificationRequest
        UN-->>NM: Schedule confirmation
        deactivate NM
        DDV->>WK: play(.success)
        WK-->>U: Success haptic
        deactivate DDV
        
        UN-->>U: Notification after 5 minutes
    end
```

## 5. System Architecture Diagram

```mermaid
flowchart TB
    subgraph "Apple Watch"
        subgraph "AirTag Pinger App"
            ATA[AirTagPingerApp]
            CV[ContentView]
            DDV[DeviceDetailView]
            NM[NotificationManager]
            ED[ExtensionDelegate]
        end
        
        subgraph "watchOS System"
            WK[WKInterfaceDevice]
            WE[WKExtension]
            UN[UserNotifications]
        end
    end
    
    subgraph "iPhone/External"
        FM[Find My App]
        FMN[Find My Network]
        AT[AirTag Devices]
    end
    
    subgraph "User Interface"
        U[User Interactions]
        H[Haptic Feedback]
        V[Visual Feedback]
        N[Notifications]
    end
    
    ATA --> CV
    ATA --> ED
    CV --> DDV
    DDV --> NM
    
    CV --> WK
    DDV --> WK
    WK --> H
    
    CV --> WE
    DDV --> WE
    WE --> FM
    
    NM --> UN
    UN --> N
    
    FM --> FMN
    FMN --> AT
    AT --> FMN
    
    U --> CV
    U --> DDV
    V --> U
    H --> U
    N --> U
    
    classDef appComponents fill:#e3f2fd
    classDef systemComponents fill:#f3e5f5
    classDef externalComponents fill:#e8f5e8
    classDef userComponents fill:#fff3e0
    
    class ATA,CV,DDV,NM,ED appComponents
    class WK,WE,UN systemComponents
    class FM,FMN,AT externalComponents
    class U,H,V,N userComponents
```

## 6. Notification Flow Diagram

```mermaid
flowchart LR
    subgraph "App Initialization"
        A[App Launch] --> B[NotificationManager.shared]
        B --> C[requestNotificationPermissions]
        C --> D{Permission Granted?}
        D -->|Yes| E[Ready for Notifications]
        D -->|No| F[Limited Functionality]
    end
    
    subgraph "Notification Scheduling"
        G[User Sets Reminder] --> H[scheduleDeviceAlert]
        H --> I[Create UNMutableNotificationContent]
        I --> J[Set title, body, sound]
        J --> K[Create UNTimeIntervalNotificationTrigger]
        K --> L[Create UNNotificationRequest]
        L --> M[Add to UNUserNotificationCenter]
    end
    
    subgraph "Notification Delivery"
        N[Timer Expires] --> O[System Delivers Notification]
        O --> P[User Sees Alert]
        P --> Q{User Taps Notification?}
        Q -->|Yes| R[App Opens/Activates]
        Q -->|No| S[Notification Dismissed]
    end
    
    E --> G
    F --> T[No Reminders Available]
    M --> N
    
    style A fill:#e1f5fe
    style E fill:#c8e6c9
    style F fill:#ffcdd2
    style R fill:#c8e6c9
```

## Architecture Analysis Summary

### Key Components:
1. **AirTagPingerApp**: Main app entry point with extension delegate
2. **ContentView**: Primary interface displaying device list
3. **DeviceDetailView**: Detailed view for individual device interactions
4. **NotificationManager**: Singleton handling notification scheduling
5. **Device Model**: Simple data structure for device information

### Data Flow Characteristics:
- **Static Data**: Device list is hardcoded for demonstration
- **One-way Flow**: Data flows from model to view components
- **State Management**: Uses SwiftUI @State for local component state

### External System Integration:
- **Find My App**: Primary integration point via URL scheme
- **UserNotifications**: For reminder functionality
- **WKInterfaceDevice**: For haptic feedback
- **WKExtension**: For system URL opening

### Limitations & Design Decisions:
- No direct AirTag API access (Apple restriction)
- Uses Find My app as proxy for device pinging
- Static device data (no real-time tracking)
- Local-only data storage
- Simplified navigation structure

### Security & Privacy:
- No external data transmission
- Local storage only
- Respects Apple's Find My privacy model
- Uses system-level notification permissions

This architecture demonstrates a well-structured watchOS app that works within Apple's ecosystem constraints while providing a streamlined user experience for device management.