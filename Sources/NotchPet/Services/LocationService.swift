import Foundation
import Combine
import IOBluetooth

public struct SpideyTrackedDevice: Identifiable, Equatable {
    public let id = UUID()
    public let name: String
    public let role: String
    public let location: String
    public let status: String
    public let icon: String
    public let ping: String
    public var isConnected: Bool
    public var radarAngle: Double // Angle on circular radar in degrees
    public var radarDistance: CGFloat // Distance from center 0.2 to 0.85
    public var isTarget: Bool
    
    public init(
        name: String,
        role: String,
        location: String,
        status: String,
        icon: String,
        ping: String,
        isConnected: Bool = false,
        radarAngle: Double = 0.0,
        radarDistance: CGFloat = 0.5,
        isTarget: Bool = false
    ) {
        self.name = name
        self.role = role
        self.location = location
        self.status = status
        self.icon = icon
        self.ping = ping
        self.isConnected = isConnected
        self.radarAngle = radarAngle
        self.radarDistance = radarDistance
        self.isTarget = isTarget
    }
    
    public var radarX: CGFloat {
        let rad = radarAngle * .pi / 180.0
        return cos(rad) * 60.0 * radarDistance
    }
    
    public var radarY: CGFloat {
        let rad = radarAngle * .pi / 180.0
        return sin(rad) * 60.0 * radarDistance
    }
}

public class LocationService: ObservableObject {
    public static let shared = LocationService()
    
    @Published public var userLocation: String = "Noida, Uttar Pradesh, India"
    @Published public var shortLocation: String = "Noida, UP"
    @Published public var coordinatesText: String = "28.58° N, 77.33° E"
    @Published public var latitude: Double = 28.58
    @Published public var longitude: Double = 77.33
    @Published public var sectorCode: String = "SECTOR 2026 • EARTH-616"
    @Published public var devices: [SpideyTrackedDevice] = []
    @Published public var selectedDeviceIndex: Int = 0
    
    public init() {
        loadDevices()
        fetchCurrentLocation()
    }
    
    public func loadDevices() {
        let hostName = Host.current().localizedName ?? "MacBook Pro"
        
        // Instant initial devices including user's primary Apple ecosystem devices
        self.devices = [
            SpideyTrackedDevice(
                name: "\(hostName) (This Mac)",
                role: "Primary Web-Hub",
                location: userLocation,
                status: "ACTIVE • ONLINE",
                icon: "laptopcomputer",
                ping: "1 ms",
                isConnected: true,
                radarAngle: 0.0,
                radarDistance: 0.0,
                isTarget: true
            ),
            SpideyTrackedDevice(
                name: "Kapil’s iPhone",
                role: "Mobile Web-Beacon",
                location: "Within 2 meters",
                status: "Paired • Ready",
                icon: "iphone.gen3",
                ping: "4 ms",
                isConnected: true,
                radarAngle: 45.0,
                radarDistance: 0.42,
                isTarget: false
            ),
            SpideyTrackedDevice(
                name: "Kapil’s iPad",
                role: "Tactical Slate",
                location: "Nearby Sector",
                status: "Paired • Ready",
                icon: "ipad.gen2",
                ping: "12 ms",
                isConnected: false,
                radarAngle: 135.0,
                radarDistance: 0.65,
                isTarget: false
            ),
            SpideyTrackedDevice(
                name: "Kapil’s AirPods",
                role: "Audio Comms",
                location: "Audio Link Active",
                status: "Connected • Nearby",
                icon: "airpodspro",
                ping: "2 ms",
                isConnected: true,
                radarAngle: 215.0,
                radarDistance: 0.38,
                isTarget: false
            ),
            SpideyTrackedDevice(
                name: "Spider-Suit Nano-HUD",
                role: "Tactical Exosuit",
                location: "Synchronized",
                status: "Armed • 100%",
                icon: "shield.lefthalf.filled",
                ping: "0 ms",
                isConnected: true,
                radarAngle: 290.0,
                radarDistance: 0.55,
                isTarget: false
            )
        ]
        
        // Discover dynamic bluetooth devices safely in the background
        refreshBluetoothDevicesInBackground()
    }
    
    public func refreshBluetoothDevicesInBackground() {
        DispatchQueue.global(qos: .utility).async { [weak self] in
            let pipe = Pipe()
            let proc = Process()
            proc.executableURL = URL(fileURLWithPath: "/usr/sbin/system_profiler")
            proc.arguments = ["SPBluetoothDataType", "-json"]
            proc.standardOutput = pipe
            proc.standardError = FileHandle.nullDevice
            
            do {
                try proc.run()
                let data = pipe.fileHandleForReading.readDataToEndOfFile()
                proc.waitUntilExit()
                
                guard let json = try JSONSerialization.jsonObject(with: data) as? [String: Any],
                      let btArray = json["SPBluetoothDataType"] as? [[String: Any]],
                      let firstBt = btArray.first else {
                    return
                }
                
                var dynamicList: [SpideyTrackedDevice] = []
                let hostName = Host.current().localizedName ?? "MacBook Pro"
                let userLoc = self?.userLocation ?? "Noida, Uttar Pradesh, India"
                
                dynamicList.append(
                    SpideyTrackedDevice(
                        name: "\(hostName) (This Mac)",
                        role: "Primary Web-Hub",
                        location: userLoc,
                        status: "ACTIVE • ONLINE",
                        icon: "laptopcomputer",
                        ping: "1 ms",
                        isConnected: true,
                        radarAngle: 0.0,
                        radarDistance: 0.0,
                        isTarget: true
                    )
                )
                
                let angles: [Double] = [45, 135, 215, 290, 75, 170, 320]
                var angleIdx = 0
                var seenNames = Set<String>()
                seenNames.insert(hostName)
                
                // Helper to parse device groups
                let parseGroup = { (groupKey: String, isConn: Bool) in
                    guard let groupList = firstBt[groupKey] as? [[String: Any]] else { return }
                    for devDict in groupList {
                        for (devName, _) in devDict {
                            guard !devName.isEmpty, !seenNames.contains(devName) else { continue }
                            seenNames.insert(devName)
                            
                            let (icon, role) = self?.categorizeDevice(name: devName) ?? ("wave.3.forward.circle.fill", "Signal Relay")
                            let angle = angles[angleIdx % angles.count]
                            let dist = CGFloat(0.35 + Double(angleIdx % 4) * 0.15)
                            angleIdx += 1
                            
                            dynamicList.append(
                                SpideyTrackedDevice(
                                    name: devName,
                                    role: role,
                                    location: isConn ? "Within 2 meters" : "Last seen nearby",
                                    status: isConn ? "Connected • Nearby" : "Paired • Ready",
                                    icon: icon,
                                    ping: isConn ? "3 ms" : "22 ms",
                                    isConnected: isConn,
                                    radarAngle: angle,
                                    radarDistance: dist,
                                    isTarget: false
                                )
                            )
                        }
                    }
                }
                
                parseGroup("device_connected", true)
                parseGroup("device_not_connected", false)
                
                if dynamicList.count > 1 {
                    DispatchQueue.main.async {
                        self?.devices = dynamicList
                    }
                }
            } catch {
                // Fallback gracefully without crash
            }
        }
    }
    
    private func categorizeDevice(name: String) -> (String, String) {
        let lower = name.lowercased()
        if lower.contains("iphone") {
            return ("iphone.gen3", "Mobile Web-Beacon")
        } else if lower.contains("ipad") {
            return ("ipad.gen2", "Tactical Slate")
        } else if lower.contains("airpod") || lower.contains("buds") || lower.contains("headphone") || lower.contains("audio") {
            return ("airpodspro", "Audio Comms")
        } else if lower.contains("watch") {
            return ("applewatch", "Wrist Chrono")
        } else if lower.contains("mouse") || lower.contains("trackpad") {
            return ("magicmouse", "Peripheral Link")
        } else {
            return ("wave.3.forward.circle.fill", "Signal Relay")
        }
    }
    
    public func fetchCurrentLocation() {
        guard let url = URL(string: "http://ip-api.com/json") else { return }
        var request = URLRequest(url: url)
        request.timeoutInterval = 2.5
        
        URLSession.shared.dataTask(with: request) { [weak self] data, _, error in
            guard let data = data, error == nil else { return }
            do {
                if let json = try JSONSerialization.jsonObject(with: data) as? [String: Any],
                   let city = json["city"] as? String,
                   let region = json["regionName"] as? String,
                   let country = json["country"] as? String {
                    let lat = json["lat"] as? Double ?? 28.58
                    let lon = json["lon"] as? Double ?? 77.33
                    
                    DispatchQueue.main.async {
                        self?.userLocation = "\(city), \(region), \(country)"
                        self?.shortLocation = "\(city), \(country)"
                        self?.coordinatesText = String(format: "%.2f° N, %.2f° E", abs(lat), abs(lon))
                        self?.latitude = lat
                        self?.longitude = lon
                        if !(self?.devices.isEmpty ?? true) {
                            self?.devices[0] = SpideyTrackedDevice(
                                name: self?.devices[0].name ?? "MacBook Pro (This Mac)",
                                role: "Primary Web-Hub",
                                location: "\(city), \(region), \(country)",
                                status: "ACTIVE • ONLINE",
                                icon: "laptopcomputer",
                                ping: "1 ms",
                                isConnected: true,
                                radarAngle: 0.0,
                                radarDistance: 0.0,
                                isTarget: true
                            )
                        }
                    }
                }
            } catch {}
        }.resume()
    }
}
