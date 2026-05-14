//
//  ContentView.swift
//  antiScroll
//
//  Created by pachinko on 2025/12/3.
//
//  說人話版：
//  這個 App 想要幫你「少滑手機」。
//  你可以：
//  1. 先跟系統說「我需要管理螢幕使用時間」(請求授權)
//  2. 選你想要限制的 App（像 Threads、IG、FB）
//  3. 設定每天可以打開幾次（次數限制）
//  4. 開啟一段時間的「專心模式」，在這段時間完全不能打開它們
//
//  注意：真正要在背景強制封鎖，需要 Apple 的 FamilyControls/DeviceActivity/ManagedSettings，
//  並且通常要加上一個 Device Activity Monitor Extension 目標。
//  這份範例先在 App 內示範流程，等你開好 Capabilities 與 Extension，我們再把封鎖交給系統在背景執行。

import SwiftUI
import FamilyControls
import DeviceActivity
import ManagedSettings
import Combine

@MainActor
final class AppRestrictionViewModel: ObservableObject {
    // @Published：告訴畫面「這些資料變了要更新 UI」。
    @Published var authorizationGranted: Bool = false
    @Published var selection = FamilyActivitySelection()
    @Published var dailyLimitCount: Int = 5
    @Published var focusMinutes: Int = 60

    private let center = AuthorizationCenter.shared

    // 跟系統說：「我想要管理螢幕使用時間（Screen Time）」
    func requestAuthorization() async {
        do {
            try await center.requestAuthorization(for: .individual)
            let status = center.authorizationStatus
            authorizationGranted = (status == .approved)
        } catch {
            authorizationGranted = false
        }
    }

    // 開始專心模式：把選到的 App 暫時全部封鎖
    func startFocusSession() {
        RestrictionController.shared.startFocusBlock(for: selection, minutes: focusMinutes)
    }

    // 套用每日次數限制（示範版）：先把要管控的 App 交給系統，之後在 Extension 內做真正的「次數扣打」
    func applyDailyLimit() {
        RestrictionController.shared.applyDailyCountLimit(for: selection, maxCount: dailyLimitCount)
    }

    // 手動解除所有封鎖（你可以自己加個按鈕呼叫它）
    func stopAll() {
        RestrictionController.shared.stopAllBlocking()
    }
}

struct ContentView: View {
    // @StateObject：把 ViewModel 放在這個畫面裡，畫面會跟著它的資料變動而更新
    @StateObject private var model = AppRestrictionViewModel()
    // 控制是否顯示 App 選擇器
    @State private var showingPicker = false

    var body: some View {
        NavigationStack {
            Form {
                // 1. 先請求授權
                Section(header: Text("授權")) {
                    HStack {
                        Text(model.authorizationGranted ? "已取得螢幕使用時間授權" : "尚未授權")
                        Spacer()
                        Button("請求授權") {
                            Task { await model.requestAuthorization() }
                        }
                        .buttonStyle(.borderedProminent)
                    }
                }

                // 2. 選擇要限制的 App
                Section(header: Text("選擇要限制的 App"), footer: Text("請選擇 Threads、Instagram、Facebook 等社交軟體。")) {
                    Button("開啟 App 選擇器") {
                        showingPicker = true
                    }
                    // 這個是 Apple 提供的官方選擇器，會列出可被管控的 App
                    .familyActivityPicker(isPresented: $showingPicker, selection: $model.selection)

                    if !model.selection.applicationTokens.isEmpty {
                        Text("已選擇 \(model.selection.applicationTokens.count) 個 App")
                            .font(.subheadline)
                            .foregroundStyle(.secondary)
                    } else {
                        Text("尚未選擇 App")
                            .font(.subheadline)
                            .foregroundStyle(.secondary)
                    }
                }

                // 3. 設定每天可使用次數（示範版）
                Section(header: Text("每天可使用次數")) {
                    Stepper(value: $model.dailyLimitCount, in: 1...50) {
                        Text("每日次數：\(model.dailyLimitCount)")
                    }
                    Button("套用每日次數限制") {
                        model.applyDailyLimit()
                    }
                    .disabled(!model.authorizationGranted || model.selection.applicationTokens.isEmpty)
                }

                // 4. 專心模式：在一段時間內完全封鎖
                Section(header: Text("專心模式（期間完全封鎖）"), footer: Text("在專心模式期間，所選 App 將被完全封鎖。")) {
                    Stepper(value: $model.focusMinutes, in: 5...240, step: 5) {
                        Text("專心分鐘數：\(model.focusMinutes) 分鐘")
                    }
                    Button("開始專心模式") {
                        model.startFocusSession()
                    }
                    .disabled(!model.authorizationGranted || model.selection.applicationTokens.isEmpty)

                    // 你也可以加一個「解除封鎖」按鈕
                    Button("立刻解除封鎖") {
                        model.stopAll()
                    }
                    .disabled(!model.authorizationGranted)
                }
            }
            .navigationTitle("AntiScroll")
        }
    }
}

#Preview {
    ContentView()
}

