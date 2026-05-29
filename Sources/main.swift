import Foundation
import Darwin

// MARK: - 简单的性能监控 Demo

print("=== Mac 性能监控 Demo ===")
print("按 Ctrl+C 退出\n")

// 获取 CPU 核心数
func getCPUCores() -> Int {
    var count: Int32 = 0
    var size = MemoryLayout<Int32>.size
    sysctlbyname("hw.ncpu", &count, &size, nil, 0)
    return Int(count)
}

// 获取内存大小 (GB)
func getTotalMemory() -> Double {
    var memory: Int64 = 0
    var size = MemoryLayout<Int64>.size
    sysctlbyname("hw.memsize", &memory, &size, nil, 0)
    return Double(memory) / 1024 / 1024 / 1024
}

// 获取 CPU 使用率
func getCPUUsage() -> Double {
    var cpuInfo = host_cpu_load_info()
    var count = mach_msg_type_number_t(MemoryLayout<host_cpu_load_info_data_t>.size / MemoryLayout<integer_t>.size)
    let hostPort = mach_host_self()
    let result = withUnsafeMutablePointer(to: &cpuInfo) {
        $0.withMemoryRebound(to: integer_t.self, capacity: Int(count)) {
            host_statistics(hostPort, HOST_CPU_LOAD_INFO, $0, &count)
        }
    }
    
    if result == KERN_SUCCESS {
        let user = Double(cpuInfo.cpu_ticks.0)
        let system = Double(cpuInfo.cpu_ticks.1)
        let idle = Double(cpuInfo.cpu_ticks.2)
        let total = user + system + idle
        return total > 0 ? ((user + system) / total) * 100 : 0
    }
    return 0
}

// 获取内存使用情况
func getMemoryUsage() -> (used: Double, total: Double, percent: Double) {
    var vmStats = vm_statistics64()
    var count = mach_msg_type_number_t(MemoryLayout<vm_statistics64_data_t>.size / MemoryLayout<integer_t>.size)
    let hostPort = mach_host_self()
    let result = withUnsafeMutablePointer(to: &vmStats) {
        $0.withMemoryRebound(to: integer_t.self, capacity: Int(count)) {
            host_statistics64(hostPort, HOST_VM_INFO64, $0, &count)
        }
    }
    
    let pageSize = UInt64(vm_kernel_page_size)
    let totalMemory = getTotalMemory()
    
    if result == KERN_SUCCESS {
        let freeMemory = Double(vmStats.free_count) * Double(pageSize) / 1024 / 1024 / 1024
        let activeMemory = Double(vmStats.active_count) * Double(pageSize) / 1024 / 1024 / 1024
        let inactiveMemory = Double(vmStats.inactive_count) * Double(pageSize) / 1024 / 1024 / 1024
        let wiredMemory = Double(vmStats.wire_count) * Double(pageSize) / 1024 / 1024 / 1024
        
        let usedMemory = activeMemory + wiredMemory
        let percent = totalMemory > 0 ? (usedMemory / totalMemory) * 100 : 0
        
        return (used: usedMemory, total: totalMemory, percent: percent)
    }
    return (used: 0, total: totalMemory, percent: 0)
}

// 获取磁盘使用情况
func getDiskUsage(path: String = "/") -> (used: Double, total: Double, percent: Double)? {
    guard let stats = try? FileManager.default.attributesOfFileSystem(forPath: path) as NSDictionary,
          let total = stats[FileAttributeKey.systemSize] as? UInt64,
          let free = stats[FileAttributeKey.systemFreeSize] as? UInt64 else {
        return nil
    }
    
    let used = Double(total - free) / 1024 / 1024 / 1024
    let totalGB = Double(total) / 1024 / 1024 / 1024
    let percent = total > 0 ? (Double(total - free) / Double(total)) * 100 : 0
    
    return (used: used, total: totalGB, percent: percent)
}

// 主循环
let cpuCores = getCPUCores()
let totalMemory = getTotalMemory()

print("系统信息:")
print("  CPU 核心数: \(cpuCores)")
print("  总内存: \(String(format: "%.2f", totalMemory)) GB")
print("")

var lastCPUTicks: [UInt64] = []

while true {
    // CPU 使用率
    let cpuUsage = getCPUUsage()
    
    // 内存使用
    let memUsage = getMemoryUsage()
    
    // 磁盘使用
    let diskUsage = getDiskUsage()
    
    // 清屏并打印
    print("\033[2J\033[H")
    print("=== Mac 性能监控 Demo ===")
    print("时间: \(Date().description)")
    print("")
    
    print("--- CPU ---")
    print("  使用率: \(String(format: "%.1f", cpuUsage))%")
    print("  核心数: \(cpuCores)")
    print("")
    
    print("--- 内存 ---")
    print("  已使用: \(String(format: "%.2f", memUsage.used)) GB")
    print("  总计: \(String(format: "%.2f", memUsage.total)) GB")
    print("  使用率: \(String(format: "%.1f", memUsage.percent))%")
    print("")
    
    if let disk = diskUsage {
        print("--- 磁盘 ---")
        print("  已使用: \(String(format: "%.2f", disk.used)) GB")
        print("  总计: \(String(format: "%.2f", disk.total)) GB")
        print("  使用率: \(String(format: "%.1f", disk.percent))%")
        print("")
    }
    
    print("按 Ctrl+C 退出")
    
    // 每秒刷新
    Thread.sleep(forTimeInterval: 1)
}
