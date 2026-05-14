//
//  AntiScrollMonitorExtension.swift
//  NOTE:
//  這個檔案是「Device Activity Monitor Extension」的樣板。
//  真正使用時，請在 Xcode 建立一個 Device Activity Monitor Extension 目標，
//  然後把這個檔案的 Target Membership 改到 Extension 目標（取消主 App 目標）。
//
//  為了避免在主 App 目標編譯報錯，這裡用 #if canImport(DeviceActivity) 做條件編譯。
//

#if canImport(DeviceActivity)
import DeviceActivity
import ManagedSettings
import FamilyControls

// 小朋友版說明：
// 這個「監控員」會在系統通知「開始監控」或「達到某個事件」時被叫醒。
// 你就可以在這裡決定要不要把某些 App 封起來（shield）。

public final class AntiScrollMonitor: DeviceActivityMonitor {
    private let store = ManagedSettingsStore()

    // 當某個排程的區間開始時，系統會叫這個方法
    // 正確的簽名是：intervalDidStart(for activity: DeviceActivityName)
    public override func intervalDidStart(for activity: DeviceActivityName) {
        super.intervalDidStart(for: activity)
        // 這裡可以根據 activity 名稱，決定要不要啟動封鎖
        // 範例：什麼都不做，或是把事先選好的 App 封起來
        // store.shield.applications = 預先存好的 tokens（建議透過 App Group 共享）
    }

    // 當某個排程區間結束時
    public override func intervalDidEnd(for activity: DeviceActivityName) {
        super.intervalDidEnd(for: activity)
        // 可以在這裡解除封鎖
        // store.shield.applications = nil
    }

    // 如果你有設定特定事件（像是使用時間到達門檻），會呼叫這個
    public override func eventDidReachThreshold(_ event: DeviceActivityEvent.Name, for activity: DeviceActivityName) {
        super.eventDidReachThreshold(event, for: activity)
        // 這裡可以把 App 加入封鎖
        // store.shield.applications = ...
    }
}
#endif
