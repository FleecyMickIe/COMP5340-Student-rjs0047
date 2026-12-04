//
//  Components.swift
//  StudyPlanner
//
//  Created by Ryan Smith on 12/3/26.
//

import SwiftUI

struct AssignmentRow: View {
    @EnvironmentObject private var store: PlannerStore
    let assignment: StudyAssignment

    var body: some View {
        HStack(alignment: .top, spacing: 12) {
            Image(systemName: assignment.isComplete ? "checkmark.circle.fill" : "circle")
                .foregroundStyle(assignment.isComplete ? .green : (store.course(for: assignment.courseID)?.color.color ?? .indigo))
                .font(.title3)
                .accessibilityHidden(true)
            VStack(alignment: .leading, spacing: 5) {
                Text(assignment.title).font(.headline)
                    .strikethrough(assignment.isComplete)
                Text(store.course(for: assignment.courseID)?.name ?? "Course")
                    .font(.subheadline).foregroundStyle(.secondary)
                HStack {
                    Text(assignment.dueDate, format: .dateTime.month(.abbreviated).day())
                    Text("· \(assignment.priority.rawValue) priority")
                }
                .font(.caption).foregroundStyle(.secondary)
                if assignment.isComplete {
                    Text("Completed").font(.caption.bold()).foregroundStyle(.green)
                } else if assignment.isOverdue() {
                    Label("Overdue", systemImage: "exclamationmark.circle")
                        .font(.caption.bold()).foregroundStyle(.red)
                }
            }
        }
        .padding(.vertical, 5)
    }
}

struct SummaryTile: View {
    let title: String
    let count: Int
    let symbol: String
    let color: Color
    var body: some View {
        VStack(alignment: .leading, spacing: 10) {
            Image(systemName: symbol).foregroundStyle(color).font(.title3)
            Text("\(count)").font(.largeTitle.bold())
            Text(title).font(.subheadline).foregroundStyle(.secondary)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding()
        .background(color.opacity(0.08), in: RoundedRectangle(cornerRadius: 18))
    }
}
