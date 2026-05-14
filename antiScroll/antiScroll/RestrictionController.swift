//
//  RestrictionController.swift
//  antiScroll
//
//  這個檔案負責把「要封鎖哪些 App」告訴系統。
//  我們用 ManagedSettingsStore().shield.applications 來設定被封鎖的 App。
//

import Foundation
import ManagedSettings
import FamilyControls

final class RestrictionController {
    static let shared = RestrictionController()

    private let store = ManagedSettingsStore()

    // 把 FamilyActivitySelection 轉成 ManagedSettings 需要的 tokens
    private func applicationTokens(from selection: FamilyActivitySelection) -> Set<ApplicationToken> {
        selection.applicationTokens
    }

    // 專心模式：在一段時間內，完全封鎖所選 App。
    func startFocusBlock(for selection: FamilyActivitySelection, minutes: Int) {
        let tokens = applicationTokens(from: selection)
        // 1) 告訴系統：這些 App 要被封鎖
        store.shield.applications = tokens
        // 2) 設定一個簡單的計時器，到時間就解除（示範用；正式版用 DeviceActivity 排程）
        let seconds = Double(minutes * 60)
        DispatchQueue.main.asyncAfter(deadline: .now() + seconds) { [weak self] in
            self?.stopAllBlocking()
        }
    }

    // 每日次數限制（示範版）：先把 App 納入受管控集合。
    // 真正的「次數扣打」需要 Extension + App Group 記錄今天已用次數，再決定是否封鎖。
    func applyDailyCountLimit(for selection: FamilyActivitySelection, maxCount: Int) {
        store.shield.applications = applicationTokens(from: selection)
    }

    // 解除所有封鎖
    func stopAllBlocking() {
        store.shield.applications = nil
    }
}
