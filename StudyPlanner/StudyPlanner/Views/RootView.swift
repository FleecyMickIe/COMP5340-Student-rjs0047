//
//  RootView.swift
//  StudyPlanner
//
//  Created by Ryan Smith on 12/3/26.
//

import SwiftUI

struct RootView: View {
    @EnvironmentObject private var store: PlannerStore
    var body: some View {
        Group {
            if store.isLoading {
                ProgressView("Loading your planner…")
            } else if !store.canWrite {
                ContentUnavailableView {
                    Label("Planner Unavailable", systemImage: "externaldrive.badge.exclamationmark")
                } description: {
                    Text("Saved data could not be read. Your existing file has not been replaced.")
                } actions: {
                    Button("Try Again") { store.load() }.buttonStyle(.borderedProminent)
                }
            } else {
                TabView {
                    DashboardView().tabItem { Label("Overview", systemImage: "square.grid.2x2") }
                    AssignmentsView().tabItem { Label("Assignments", systemImage: "checklist") }
                    CoursesView().tabItem { Label("Courses", systemImage: "books.vertical") }
                }
            }
        }
        .task { store.load() }
        .overlay(alignment: .bottom) {
            if let feedback = store.feedback {
                HStack {
                    Image(systemName: "checkmark.circle.fill").foregroundStyle(.green)
                    Text(feedback).font(.subheadline)
                    Button { store.feedback = nil } label: { Image(systemName: "xmark") }
                        .accessibilityLabel("Dismiss message")
                }
                .padding().background(.regularMaterial, in: Capsule())
                .padding(.horizontal).padding(.bottom, 65)
                .task(id: feedback) {
                    try? await Task.sleep(for: .seconds(3))
                    guard !Task.isCancelled else { return }
                    store.feedback = nil
                }
                .accessibilityElement(children: .contain)
            }
        }
        .alert("Unable to Complete Action", isPresented: Binding(
            get: { store.errorMessage != nil },
            set: { if !$0 { store.errorMessage = nil } }
        )) {
            Button("OK", role: .cancel) { store.errorMessage = nil }
        } message: { Text(store.errorMessage ?? "") }
    }
}
#Preview {
    RootView()
        .environmentObject(PlannerStore())
}
