import Foundation
import Combine
import IOKit.ps
import CoreWLAN

public class SystemMonitor: ObservableObject {
    @Published public var cpuUsage: Double = 0.0
    @Published public var ramUsageGB: Double = 0.0
    @Published public var ramTotalGB: Double = 0.0
    @Published public var ramPercentage: Double = 0.0
    @Published public var batteryPercentage: Int = 100
    @Published public var isCharging: Bool = false
    @Published public var wifiSignalBars: Int = 4
    @Published public var wifiPercentage: Int = 92
    @Published public var wifiSSID: String = "Connected"
    
    public static let shared = SystemMonitor()
    
    private var timer: Timer?
    private var previousCpuInfo: processor_info_array_t?
    private var previousCpuInfoCount: mach_msg_type_number_t = 0
    
    public init() {
        ramTotalGB = Double(ProcessInfo.processInfo.physicalMemory) / 1_073_741_824.0
        startMonitoring()
    }
    
    deinit {
        stopMonitoring()
    }
    
    public func startMonitoring() {
        updateStats()
        timer = Timer.scheduledTimer(withTimeInterval: 2.0, repeats: true) { [weak self] _ in
            self?.updateStats()
        }
    }
    
    public func stopMonitoring() {
        timer?.invalidate()
        timer = nil
    }
    
    public func updateStats() {
        DispatchQueue.global(qos: .utility).async { [weak self] in
            guard let self = self else { return }
            let cpu = self.fetchCPUUsage()
            let (ramUsed, ramPercent) = self.fetchRAMUsage()
            let (battery, charging) = self.fetchBatteryInfo()
            let (bars, percent, ssid) = self.fetchWiFiInfo()
            
            DispatchQueue.main.async {
                self.cpuUsage = cpu
                self.ramUsageGB = ramUsed
                self.ramPercentage = ramPercent
                self.batteryPercentage = battery
                self.isCharging = charging
                self.wifiSignalBars = bars
                self.wifiPercentage = percent
                self.wifiSSID = ssid
            }
        }
    }
    
    private func fetchWiFiInfo() -> (Int, Int, String) {
        guard let iface = CWWiFiClient.shared().interface() else {
            return (4, 90, "Wi-Fi")
        }
        let rssi = iface.rssiValue()
        let ssid = iface.ssid() ?? "Wi-Fi Active"
        
        // RSSI: -30 to -50 is excellent (4 bars, 90-100%), -60 is 3 bars (75%), -70 is 2 bars (50%), -80 is 1 bar (25%)
        let bars: Int
        let percent: Int
        if rssi > -55 {
            bars = 4
            percent = 95
        } else if rssi > -67 {
            bars = 3
            percent = 78
        } else if rssi > -78 {
            bars = 2
            percent = 52
        } else if rssi > -90 {
            bars = 1
            percent = 28
        } else {
            bars = 4
            percent = 90
        }
        return (bars, percent, ssid)
    }
    
    private func fetchCPUUsage() -> Double {
        var processorCount: natural_t = 0
        var processorInfo: processor_info_array_t?
        var processorInfoCount: mach_msg_type_number_t = 0
        
        let result = host_processor_info(
            mach_host_self(),
            PROCESSOR_CPU_LOAD_INFO,
            &processorCount,
            &processorInfo,
            &processorInfoCount
        )
        
        guard result == KERN_SUCCESS, let info = processorInfo else {
            return 0.0
        }
        
        var totalUsage: Double = 0.0
        
        if let prevInfo = previousCpuInfo {
            for i in 0..<Int(processorCount) {
                let userDelta = Double(info[Int(CPU_STATE_MAX) * i + Int(CPU_STATE_USER)] - prevInfo[Int(CPU_STATE_MAX) * i + Int(CPU_STATE_USER)])
                let systemDelta = Double(info[Int(CPU_STATE_MAX) * i + Int(CPU_STATE_SYSTEM)] - prevInfo[Int(CPU_STATE_MAX) * i + Int(CPU_STATE_SYSTEM)])
                let idleDelta = Double(info[Int(CPU_STATE_MAX) * i + Int(CPU_STATE_IDLE)] - prevInfo[Int(CPU_STATE_MAX) * i + Int(CPU_STATE_IDLE)])
                let niceDelta = Double(info[Int(CPU_STATE_MAX) * i + Int(CPU_STATE_NICE)] - prevInfo[Int(CPU_STATE_MAX) * i + Int(CPU_STATE_NICE)])
                
                let totalTicks = userDelta + systemDelta + idleDelta + niceDelta
                if totalTicks > 0 {
                    let activeTicks = userDelta + systemDelta + niceDelta
                    totalUsage += (activeTicks / totalTicks)
                }
            }
            totalUsage = (totalUsage / Double(processorCount)) * 100.0
            
            let prevSize = MemoryLayout<integer_t>.size * Int(previousCpuInfoCount)
            vm_deallocate(mach_task_self_, vm_address_t(UInt(bitPattern: prevInfo)), vm_size_t(prevSize))
        }
        
        previousCpuInfo = processorInfo
        previousCpuInfoCount = processorInfoCount
        
        return min(100.0, max(0.0, totalUsage))
    }
    
    private func fetchRAMUsage() -> (Double, Double) {
        var stats = vm_statistics64()
        var count = mach_msg_type_number_t(MemoryLayout<vm_statistics64_data_t>.size / MemoryLayout<integer_t>.size)
        
        let kerr = withUnsafeMutablePointer(to: &stats) {
            $0.withMemoryRebound(to: integer_t.self, capacity: Int(count)) {
                host_statistics64(mach_host_self(), HOST_VM_INFO64, $0, &count)
            }
        }
        
        guard kerr == KERN_SUCCESS else { return (0.0, 0.0) }
        
        let pageSize = UInt64(vm_kernel_page_size)
        let active = UInt64(stats.active_count) * pageSize
        let wired = UInt64(stats.wire_count) * pageSize
        let compressed = UInt64(stats.compressor_page_count) * pageSize
        
        let usedBytes = active + wired + compressed
        let totalBytes = ProcessInfo.processInfo.physicalMemory
        
        let usedGB = Double(usedBytes) / 1_073_741_824.0
        let percentage = (Double(usedBytes) / Double(totalBytes)) * 100.0
        
        return (usedGB, min(100.0, max(0.0, percentage)))
    }
    
    private func fetchBatteryInfo() -> (Int, Bool) {
        let snapshot = IOPSCopyPowerSourcesInfo().takeRetainedValue()
        let sources = IOPSCopyPowerSourcesList(snapshot).takeRetainedValue() as [CFTypeRef]
        
        for ps in sources {
            guard let info = IOPSGetPowerSourceDescription(snapshot, ps).takeUnretainedValue() as? [String: Any] else {
                continue
            }
            let current = info[kIOPSCurrentCapacityKey] as? Int ?? 100
            let state = info[kIOPSPowerSourceStateKey] as? String ?? ""
            let isAC = (state == kIOPSACPowerValue)
            return (current, isAC)
        }
        return (100, true)
    }
}
