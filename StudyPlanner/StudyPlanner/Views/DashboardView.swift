//
//  DashboardView.swift
//  StudyPlanner
//
//  Created by Ryan Smith on 12/3/26.
//

import SwiftUI

struct DashboardView: View {
    @EnvironmentObject private var store: PlannerStore
    @State private var addingCourse = false
    var body: some View {
        NavigationStack {
            List {
                Section {
                    VStack(alignment: .leading, spacing: 8) {
                        Text("Course Overview").font(.title2.bold())
                        Text(Date(), format: .dateTime.weekday(.wide).month(.wide).day())
                            .foregroundStyle(.secondary)
                    }.padding(.vertical, 8)
                    HStack(alignment: .top) {
                        SummaryTile(title: "Active", count: store.active.count, symbol: "tray", color: .indigo)
                        SummaryTile(title: "Overdue", count: store.overdueCount, symbol: "clock", color: .orange)
                    }
                    VStack(alignment: .leading, spacing: 8) {
                        Text("\(store.completedCount) of \(store.assignments.count) completed").font(.subheadline.bold())
                        ProgressView(value: Double(store.completedCount), total: Double(max(1, store.assignments.count)))
                    }.padding(.vertical, 8)
                }
                .listRowSeparator(.hidden)

                if store.courses.isEmpty {
                    Section("Start Your Semester") {
                        Text("Add a course, then create assignments with due dates and priorities.")
                            .foregroundStyle(.secondary)
                        Button("Add Your First Course") { addingCourse = true }
                        Button("Try Sample Planner") { store.addDemoData() }
                        Text("Sample data is optional and saved on this device.")
                            .font(.caption).foregroundStyle(.secondary)
                    }
                } else {
                    Section("Next Up · Earliest Due First") {
                        if store.active.isEmpty {
                            ContentUnavailableView("All Clear", systemImage: "checkmark.seal",
                                description: Text("Add assignments in the Assignments tab, or reopen completed work."))
                        } else {
                            ForEach(Array(store.active.prefix(5))) { assignment in
                                NavigationLink { AssignmentDetailView(assignmentID: assignment.id) } label: { AssignmentRow(assignment: assignment) }
                            }
                        }
                    }
                }
            }
            .navigationTitle("StudyPlanner")
        
            .sheet(isPresented: $addingCourse) { CourseEditorView() }
        }
    }
}
#Preview {
    DashboardView()
        .environmentObject(PlannerStore())
}
