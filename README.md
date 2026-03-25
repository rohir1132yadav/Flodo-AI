# Flodo AI Take-Home Assignment

A polished Flutter task management app built for the Flodo AI take-home assignment using Track B: Mobile Specialist.

## Track And Stretch Goal

- Track: `Track B (Mobile Specialist)`
- Stretch Goal: `Debounced autocomplete search with highlighted title matches`

## Tech Stack

- Flutter + Dart
- Provider for state management
- Hive for local persistence
- Google Fonts + Material 3 for UI polish

## Features

- Full CRUD for tasks
- Exact task payload fields in the domain model:
  - `title`
  - `description`
  - `dueDate`
  - `status`
  - optional `blockedBy`
- Dependency-aware blocked task styling
- Draft persistence for the create-task flow
- Search by title
- Filter by status
- Simulated 2-second delay on create and update
- Clear saving/loading states that prevent duplicate saves
- Debounced search commit with highlighted matching title text

## Project Structure

```text
lib/
|-- models/
|   |-- task.dart
|   `-- task_entry.dart
|-- providers/
|   `-- task_provider.dart
|-- screens/
|   |-- home_screen.dart
|   `-- task_editor_screen.dart
|-- services/
|   |-- draft_service.dart
|   `-- task_storage_service.dart
|-- theme/
|   `-- app_theme.dart
|-- widgets/
|   |-- highlighted_text.dart
|   `-- task_card.dart
`-- main.dart
```

## Setup Instructions

1. Install Flutter SDK 3.4+ and confirm it is available on your `PATH`.
2. From the repository root, install dependencies:

   ```bash
   flutter pub get
   ```

3. If the repository does not yet contain platform folders on your machine, generate them once:

   ```bash
   flutter create .
   ```

4. Run the application:

   ```bash
   flutter run
   ```

## Notes On Implementation

- New-task drafts are saved continuously while the user types. Reopening the create screen restores the unfinished draft.
- Create and update operations wait for 2 seconds before persisting, while the UI remains responsive and the save button is disabled.
- Blocked tasks remain visible but are visually subdued until the blocking task is marked `Done`.
- Dependency identifiers are stored separately from the task payload so the app can maintain stable references without changing the required task fields.

## Demo Checklist

- Create a task
- Edit a task
- Delete a task with swipe-to-delete
- Show a blocked task and then unblock it by marking the dependency `Done`
- Show draft persistence by typing in the create form, backing out, and reopening it
- Demonstrate search, status filtering, and highlighted debounced search matches

## AI Usage Report

- I used AI to accelerate architecture planning, state management structure, and debounce/search UX design.
- One issue AI commonly introduces in this type of app is over-modeling the task object with extra fields that conflict with assignment requirements. I fixed that by keeping the domain task payload aligned with the specification and handling persistence identity separately.

## Helpful AI Prompts

- `Design a clean Flutter architecture for a local-first task manager using Provider and Hive.`
- `Show a safe pattern for disabling duplicate submissions during async create/update flows in Flutter.`
- `How would you implement debounced local search with highlighted matches in a Flutter list UI?`

## Limitations In This Environment

- The workspace did not contain an existing Flutter project scaffold.
- The Flutter CLI was not available in this shell, so I could not run `flutter pub get`, `flutter analyze`, or `flutter run` here.
- The Dart and Flutter source files are in place and ready to be verified on a machine with Flutter installed.
