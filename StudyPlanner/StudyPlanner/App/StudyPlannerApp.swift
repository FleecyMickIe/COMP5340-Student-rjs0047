//
//  StudyPlannerApp.swift
//  StudyPlanner
//
//  Created by Ryan Smith on 12/3/26.
//

import SwiftUI

@main
struct StudyPlannerApp: App {
    @StateObject private var store = PlannerStore()
    var body: some Scene {
        WindowGroup {
            RootView()
                .environmentObject(store)
                .tint(.indigo)
        }
    }
}
