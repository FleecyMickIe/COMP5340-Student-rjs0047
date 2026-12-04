//
//  CourseEditorView.swift
//  StudyPlanner
//
//  Created by Ryan Smith on 12/3/26.
//

import SwiftUI

struct CourseEditorView: View {
    @EnvironmentObject private var store: PlannerStore
    @Environment(\.dismiss) private var dismiss

    private let existing: Course?

    @State private var name: String
    @State private var color: CourseColor
    @State private var message: String?

    init(course: Course? = nil) {
        existing = course
        _name = State(initialValue: course?.name ?? "")
        _color = State(initialValue: course?.color ?? .indigo)
    }

    var body: some View {
        NavigationStack {
            Form {
                Section("Course Details") {
                    TextField("Course Name", text: $name)
                }

                Section("Course Color") {
                    ForEach(CourseColor.allCases) { option in
                        Button {
                            color = option
                        } label: {
                            HStack(spacing: 12) {
                                Circle()
                                    .fill(option.color)
                                    .frame(width: 20, height: 20)

                                Text(option.rawValue.capitalized)
                                    .foregroundStyle(.primary)

                                Spacer()

                                if color == option {
                                    Image(systemName: "checkmark")
                                        .foregroundStyle(option.color)
                                }
                            }
                            .frame(maxWidth: .infinity)
                            .contentShape(Rectangle())
                        }
                        .buttonStyle(.plain)
                        .accessibilityLabel(
                            option.rawValue.capitalized
                        )
                        .accessibilityAddTraits(
                            color == option ? [.isSelected] : []
                        )
                    }
                }
            }
            .navigationTitle(
                existing == nil ? "New Course" : "Edit Course"
            )
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Cancel") {
                        dismiss()
                    }
                }

                ToolbarItem(placement: .confirmationAction) {
                    Button("Save") {
                        saveCourse()
                    }
                    .bold()
                }
            }
            .alert(
                "Check Course",
                isPresented: Binding(
                    get: { message != nil },
                    set: {
                        if !$0 {
                            message = nil
                        }
                    }
                )
            ) {
                Button("OK", role: .cancel) {
                    message = nil
                }
            } message: {
                Text(message ?? "")
            }
        }
        .interactiveDismissDisabled()
    }

    private func saveCourse() {
        let course = Course(
            id: existing?.id ?? UUID(),
            name: name,
            color: color
        )

        if store.saveCourse(course) {
            dismiss()
        } else {
            message = store.errorMessage
            store.errorMessage = nil
        }
    }
}

#Preview {
    CourseEditorView()
        .environmentObject(PlannerStore())
}
