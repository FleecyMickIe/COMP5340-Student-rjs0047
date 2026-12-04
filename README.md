# StudyPlanner

StudyPlanner is an iPhone app that helps students organize courses, manage assignments, and track their coursework.

## Platform

Built with **Swift and SwiftUI** for **iPhone**, with iPhone 17 Pro as the primary device. Requires **iOS 26.0 or later** and **Xcode 26.5 or newer**.

## Features

- **Courses:** Create and edit courses, choose a color, and view assignment counts.
- **Assignments:** Add and edit titles, due dates, priorities, notes, and course selections.
- **Completion tracking:** Mark assignments complete or reopen them.
- **Search and filters:** Search titles, notes, and course names; filter by course and completion status.
- **Local storage:** Saved courses and assignments remain available between app launches.
- **Data management:** Delete assignments or delete a course and its linked assignments with confirmation.
- **Helpful feedback:** Input validation, empty states, and save/error messages.

### Special Feature: Progress Dashboard

The Overview tab automatically displays active and overdue assignment counts, completion progress, and the next five active assignments ordered by earliest due date. Completing or reopening an assignment updates these summaries.

Assignments become overdue the day after their due date. Completed work is excluded from overdue counts.

## Setup and Run

1. Download or clone the repository and extract it if needed.
2. Open **StudyPlanner.xcodeproj** in Xcode.
3. Select the **StudyPlanner** scheme and an **iPhone 17 Pro** simulator with a compatible iOS runtime.
4. Press **Command-R** to build and run.

For a physical iPhone, choose your development team under **Signing & Capabilities**.

## Using the App

1. Add a course and choose its color.
2. Open **Assignments**, tap **+**, and enter the assignment details.
3. Save, then open the assignment to edit, complete, reopen, or delete it.
4. Use search and filters to find work, and check **Overview** for progress.

An empty planner also offers **Try Sample Planner** to load example courses and assignments.

Data is stored locally in a JSON file. No account or internet connection is required. Unsaved form changes are discarded when canceled; deleting the app removes its local data.

## Credits

Created as a student final project with OpenAI ChatGPT assistance for code and documentation. Uses Apple's SwiftUI, Foundation, and Combine frameworks. Initial Xcode project structure adapted from the supplied course-demo scaffold.
