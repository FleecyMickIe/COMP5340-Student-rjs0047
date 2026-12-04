//
//  AssignmentEditorView.swift
//  StudyPlanner
//
//  Created by Ryan Smith on 12/3/26.
//

import SwiftUI

struct AssignmentEditorView: View {
    @EnvironmentObject private var store: PlannerStore
    @Environment(\.dismiss) private var dismiss
    private let existing: StudyAssignment?
    @State private var title: String
    @State private var courseID: UUID?
    @State private var notes: String
    @State private var dueDate: Date
    @State private var priority: Priority
    @State private var isComplete: Bool
    @State private var validationMessage: String?

    init(assignment: StudyAssignment? = nil) {
        existing = assignment
        _title = State(initialValue: assignment?.title ?? "")
        _courseID = State(initialValue: assignment?.courseID)
        _notes = State(initialValue: assignment?.notes ?? "")
        _dueDate = State(initialValue: assignment?.dueDate ?? Date())
        _priority = State(initialValue: assignment?.priority ?? .medium)
        _isComplete = State(initialValue: assignment?.isComplete ?? false)
    }

    var body: some View {
        NavigationStack {
            Form {
                Section("Assignment") {
                    TextField("Title", text: $title)
                    Picker("Course", selection: $courseID) {
                        Text("Choose a Course").tag(Optional<UUID>.none)
                        ForEach(store.courses) { Text($0.name).tag(Optional($0.id)) }
                    }
                    DatePicker("Due Date", selection: $dueDate, displayedComponents: .date)
                    Picker("Priority", selection: $priority) {
                        ForEach(Priority.allCases) { Text($0.rawValue).tag($0) }
                    }
                    Toggle("Completed", isOn: $isComplete)
                }
                Section("Notes") {
                    TextEditor(text: $notes).frame(minHeight: 140).accessibilityLabel("Assignment notes")
                }
                Section {
                    Text("Assignments become overdue the day after their due date. Past due dates are allowed.")
                        .font(.caption).foregroundStyle(.secondary)
                }
            }
            .navigationTitle(existing == nil ? "New Assignment" : "Edit Assignment")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) { Button("Cancel") { dismiss() } }
                ToolbarItem(placement: .confirmationAction) { Button("Save", action: save).bold() }
            }
            .onAppear { if courseID == nil { courseID = store.courses.first?.id } }
            .alert("Check Assignment", isPresented: Binding(
                get: { validationMessage != nil }, set: { if !$0 { validationMessage = nil } }
            )) { Button("OK", role: .cancel) { validationMessage = nil } } message: { Text(validationMessage ?? "") }
        }
        .interactiveDismissDisabled()
    }

    private func save() {
        guard !title.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty else {
            validationMessage = "Enter an assignment title."; return
        }
        guard let courseID else { validationMessage = "Choose a course."; return }
        let item = StudyAssignment(id: existing?.id ?? UUID(), courseID: courseID,
            title: title, notes: notes, dueDate: dueDate, priority: priority, isComplete: isComplete)
        if store.saveAssignment(item) { dismiss() }
        else { validationMessage = store.errorMessage; store.errorMessage = nil }
    }
}

#Preview {
    AssignmentEditorView()
        .environmentObject(PlannerStore())
}
