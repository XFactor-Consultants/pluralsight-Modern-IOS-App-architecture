# TaskFlow: Modern iOS App Architecture

Source code for the Pluralsight course *Modern iOS App Architecture*.

Working features don't guarantee a maintainable app. This course takes a SwiftUI app that works but is organized the way many real projects drift, and refactors it step by step into one that stays understandable as the code and the team grow. You will move from folders grouped by type to feature-first organization, give every piece of state one owner, put dependencies and async work where they belong, split out a first module, centralize navigation, put data code behind a boundary, and keep older code from spreading.

## Who this course is for

You should already be comfortable building SwiftUI views and managing state with Observation. You should have loaded remote data with `URLSession`, persisted local data, and used basic Swift Concurrency. This is not an entry-level course. It doesn't re-teach those topics. It shows where their code belongs in a larger app.

## The app

TaskFlow is a small SwiftUI team task app with four tabs:

| Tab | What it shows |
|---|---|
| **Tasks** | A sortable task list with a detail screen and a new-task form. Pull to refresh brings in two tasks from a stand-in network client. |
| **Activity** | A feed of what teammates completed or reopened. Tapping an entry opens the task. |
| **History** | Archived tasks for a selected teammate, stored with SwiftData. |
| **Settings** | Workspace counts (open tasks, teammates, sync runs), the team list, and actions for starting a new task and clearing reminders. |

The app starts out working but badly organized. Files are grouped by kind, the same number is stored in several places, services are reached through globals, navigation is spread across three views, and data code sits inside stores and views. Each module fixes a different set of those problems. The network client and the reminder library are stubs, so there is no server and nothing to sign up for.

## Requirements and setup

- Xcode 26.x, with an iOS 26.5 deployment target.
- The project uses Default Actor Isolation = MainActor, Approachable Concurrency on, Swift Language Mode 5, and Member Import Visibility on. With Member Import Visibility on, every file that uses a type must import the module that defines it, even for something as small as reading a property.
- SwiftData is used only for the History archive.

Open `TaskFlow-modern-ios-app-architecture.xcodeproj`, choose an iPhone simulator, and run. The app folders are synchronized with the project, so files you add to them are added to the app automatically.

If you want to build alongside as we go, clone the repo and check out its first commit, which is the starting point for the course.

Module 1 uses Terminal for the file moves. Run those commands from the project folder, the one that holds the `.xcodeproj` and the source folders.

## Branches

`main` holds the finished course. There is one branch per module, `m1` through `m4`, holding the code as it stands at the end of that module. The starting point of the course is the repository's first commit.

To follow along from the beginning:

```
git switch -c start $(git rev-list --max-parents=0 main)
```

The start of Module 2 is the `m1` branch, the start of Module 3 is `m2`, and the start of Module 4 is `m3`.

The videos sometimes say a change was made off camera and can be seen in the git changes. To see exactly what a module changed, compare the branches:

```
git diff m1 m2 --stat
git diff m1 m2 -- Settings/SettingsView.swift
```

## Files added during the course

| File | Added in | Role |
|---|---|---|
| `Shared/Teammate.swift` | Module 1 | The teammate type, split out of the task models |
| `Tasks/TaskRowView.swift` | Module 1 | The task row, split out of the list file |
| `Shared/TeamStore.swift` | Module 1 | Owns the team roster (moved into the package in Module 3) |
| `Shared/Dependencies.swift` | Module 2 | Environment entries for analytics and reminders |
| `Tasks/TaskFetching.swift` | Module 2 | The one protocol seam, plus a stub for previews |
| `TaskFlowCore/` | Module 3 | A local Swift package holding `Teammate` and `TeamStore` |
| `App/AppRouter.swift` | Module 3 | Tabs, routes, sheets, and the router |
| `Tasks/TaskRepository.swift` | Module 4 | Owns where task data comes from, and the cache policy |
| `History/HistoryStore.swift` | Module 4 | Owns the History database context |

`App/Notifications.swift` is removed in Module 3, when the router replaces it.

---

## Module 1: Feature Organization and State Ownership

This module takes the app from a structure organized by kind of file to one organized by what it does for people, and then gives every piece of state a single owner.

1. **Reorganize by feature.** Tour the navigator, `RootView`, `TaskListView` (which also holds the row view and a `toggle` function that writes to Activity), and `HistoryView` (which asks the tasks store for teammates). Then, from Terminal, use `git mv` to create `App`, `Tasks`, `Activity`, `History`, `Settings`, and `Shared`, and move every file into the feature it serves. Rename `Models.swift` to `TaskItem.swift`, move `Teammate` into `Shared`, and move `TaskRowView` into its own file.
2. **Give each piece of state one owner.** Complete a task from the detail screen and then from a swipe, and watch Settings disagree with the list. The cause is a stored `openCount`, a second `setComplete` method, a copied `isComplete` in the detail view, and a per-row recount. Delete them, add computed `openCount` and `openCountByAssignee` to `TasksStore`, make `TaskDetailView` take a task ID and look the task up, and pass each row its own count.
3. **Close the backdoors between features.** History and Settings read teammates from the tasks store, and only the list writes to Activity. Add a `TeamStore` in `Shared` that owns the roster, make `TasksStore` receive its teammates, and add an `onCompletionChange` closure that `TaskFlowApp` connects to the activity store. `HistoryView` and `SettingsView` read the team directly, and the list stops feeding Activity.

**Result:** The folders match the four tabs, Settings, the rows, and the detail screen agree no matter which screen completes a task, and completing a task from either screen adds an Activity entry.

---

## Module 2: Dependency Boundaries and Async-Safe Services

This module makes the app's dependencies visible, adds a protocol only where it earns its place, and gives all asynchronous work an owner.

1. **Remove dependency sprawl.** Find three ways of reaching a dependency: `APIClient.shared`, `Analytics.shared`, and a new `ReminderScheduler()` created on every tap. Delete the shared instances and follow the compiler errors. Add `Dependencies.swift` with environment entries for analytics and reminders, give `TasksStore` its services through its initializer, and make `TaskFlowApp` the one place that creates everything.
2. **Add one protocol seam.** Of three services, only the network client gets a seam. `TaskFetching` has one method, `APIClient` adopts it, and a `StubTaskFetcher` returns whatever it's given. Analytics stays concrete. `TasksStore` holds `any TaskFetching`, and a new preview in `TaskListView` uses the stub.
3. **Give async work an owner.** Delete the polling loop that starts itself in the store's initializer. Add a cancellable `poll()` that `RootView` starts with `.task`, guard `refresh()` against overlapping runs, and stop the fetch from swallowing cancellation. The list uses `.task` instead of an unowned `Task`, `APIClient` becomes an actor, and `ReminderScheduler.schedule(for:)` becomes an async function that wraps the old callback.

**Result:** Every service has one creator, the list previews with no server, and every piece of async work has an owner: the root view owns polling, the store guards its own refresh, and a tap owns one short job.

---

## Module 3: Modularity and Navigation Coordination

This module extracts a first module, then moves navigation and presentation out of the views and into one place.

1. **Extract a first module.** Weigh the candidates. `Teammate` and `TeamStore` depend on nothing, are used by several features, and change rarely, so they qualify. The reminder scheduler depends on `TaskItem`, analytics is tiny, and `TasksStore` is too tangled, so they stay. Create the `TaskFlowCore` package (see the setup steps below), mark what the app needs as `public`, keep the default roster internal, and add `import TaskFlowCore` where the compiler asks.
2. **Turn navigation into state.** Tapping an Activity entry works today through a notification, a string tab selection in `RootView`, and a private path in `TaskListView`. Replace all three with `AppRouter`, which holds `AppTab`, `Route`, and the tasks path. The root, the list, and `ActivityView` use it, and `Notifications.swift` is deleted.
3. **Coordinate flows that cross features.** Settings and the task list each keep their own flag and sheet for the new-task form, and saving leaves you where you started. Add `AppSheet`, `present`, and `finishNewTask` to the router. The root view presents the sheet, the buttons ask the router, and `NewTaskView` hands the new task's ID to `finishNewTask`, which closes the sheet and opens the task.

**Result:** The app looks the same, but the package can only be seen through what it chose to share, the whole navigation flow is values in one object, and saving a new task lands on it whether you started from Settings or from Tasks.

---

## Module 4: Data Boundaries and Interoperability Containment

This module puts remote and stored data behind boundaries, moves the freshness rule into the data layer, and looks at how to keep older code from spreading.

1. **Define the data boundaries.** `TasksStore` converts server response types and writes a cache under a defaults key, and `HistoryView` imports SwiftData and builds its own query. Add `TaskRepository`, which returns tasks and owns the cache, and `HistoryStore`, which owns the database context and returns plain `ArchiveEntry` values. `TasksStore` takes a repository, and `HistoryView` reads from the store and no longer imports SwiftData.
2. **Let the data layer own freshness.** The freshness rule lives in the list view, the store keeps a timestamp only so the list can read it, and the poll has no rule at all. Move the rule into `TaskRepository`: a `lastFetch`, a 60-second `maxAge`, and `refreshedTasks(force:)`, which returns `nil` when the data is fresh. The list asks to refresh on appear, and pull-to-refresh forces it. Then change the cache from user defaults to a file by rewriting only the repository.
3. **Contain UIKit and legacy code.** This part is a walkthrough, with no code changes. `PriorityDot` asks for a `UIColor`, so the row knows a UIKit type. `ReminderScheduler` returns the old library's raw number, so the detail screen knows that zero means success. We look at how an `Interop` folder, a dot that takes a priority, and a scheduler that returns a small outcome would contain both, and how to check the border with a search.

**Result:** The screens look the same, but response types, cache keys, and the database framework are known only to the data layer. The Sync runs counter in Settings reads one after the list appears, stays at one as you switch tabs, and goes to two after a pull-to-refresh. The repository has no `Interop` folder, so applying containment to `PriorityDot` and `ReminderScheduler` is a good exercise to try on your own.

---

## Off-camera edits

A few edits are mechanical, so the videos skip them. You can see each one in the git changes, using the branch comparisons above.

| Module | Edit |
|---|---|
| Module 1 | `SettingsView` reads `TeamStore` instead of the tasks store |
| Module 2 | `SettingsView` reads reminders from the environment |
| Module 3 | `import TaskFlowCore` in the remaining files that use the package, and `SettingsView` asks the router for the new-task form instead of presenting it |
| Module 4 | `TaskFlowApp` creates the repository and the history store, and `TaskListView`'s preview builds a repository. These edits carry a comment in the code. |

## Setting up the TaskFlowCore package (Module 3)

1. Choose **File > New > Package**.
2. Pick the **Library** template and name it `TaskFlowCore`. Set **Testing System** to **None**.
3. In the save dialog, go to the project folder, next to the `.xcodeproj` and the source folders, and save there. Under **Add to**, choose the TaskFlow project.
4. The package folder sits inside the synchronized app folder, so Xcode would try to compile it into the app. Select the `TaskFlowCore` folder in the navigator, open the File inspector, and under **Target Membership**, uncheck the app target.
5. Select the project, then the app target, then **General**. Under **Frameworks, Libraries, and Embedded Content**, click **+** and add the `TaskFlowCore` library.
6. Delete the placeholder `TaskFlowCore.swift` that Xcode generated. Add `Teammate.swift` and `TeamStore.swift` under `TaskFlowCore/Sources/TaskFlowCore`.
7. Replace `Package.swift` with the minimal manifest shown in the video:

```swift
// swift-tools-version: 6.0
import PackageDescription

let package = Package(
    name: "TaskFlowCore",
    platforms: [.iOS(.v18)],
    products: [
        .library(name: "TaskFlowCore", targets: ["TaskFlowCore"])
    ],
    targets: [
        .target(name: "TaskFlowCore")
    ]
)
```

8. Add `import TaskFlowCore` to every file that uses `Teammate` or `TeamStore`: `TaskItem.swift`, `TaskListView.swift`, `TaskDetailView.swift`, `TaskRowView.swift`, `HistoryView.swift`, `SettingsView.swift`, `TaskFlowApp.swift`, and `TasksStore.swift`.

---

## Where the course leaves you

You started with an app grouped by type, with duplicated state, hidden dependencies, tangled navigation, and data code in its views. Across four modules the fix was the same each time: decide where each responsibility lives, give it one owner, and let everything else ask. You now have the tools to apply this to your own app, one boundary at a time.

## Troubleshooting

**Errors appear in the middle of a step.**
This is expected. Many edits break the build until the last change in the sequence is made, and the videos say so. Follow the errors, which usually point at the next edit.

**"No such module 'TaskFlowCore'" or "Unable to resolve module dependency: 'TaskFlowCore'".**
The library isn't linked to the app. Select the project, then the app target, then General, and add `TaskFlowCore` under Frameworks, Libraries, and Embedded Content. Make sure the package folder's target membership is unchecked, then build again.

**"Property 'name' is not available due to missing import of defining module" (or the same for `initials`, `teammates`).**
With Member Import Visibility on, every file that touches a package type needs `import TaskFlowCore`, even for a property. Add the import to the file named in the error.

**"Cannot find type 'Teammate' (or 'TeamStore') in scope."**
Same cause: the file is missing `import TaskFlowCore`.

**"Initializer 'init(value:label:)' requires that 'Route' conform to 'Hashable'", or "Cannot find 'rawValue' in scope".**
Check the declarations in `AppRouter.swift`. They should read `enum Route: Hashable` and `enum AppSheet: String, Identifiable`, with `case newTask`.

**"Cannot find 'UUID' in scope" or "Cannot find 'Date' in scope" in `HistoryStore.swift`.**
Add `import Foundation` at the top of the file.

**"Call to main actor-isolated static method 'makeTask' in a synchronous nonisolated context."**
Pass a closure instead of the function reference: `dtos.map { Self.makeTask($0) }`.

**"Cannot infer type of closure parameter 'task' without a type annotation" in `TaskFlowApp`.**
This is usually a knock-on error. `TasksStore.init` still takes the old parameters. Make the initializer and the call in `TaskFlowApp` match, and the error clears.

**The Sync runs counter goes up by itself, or by two.**
This happens until the store's self-starting polling loop is removed in Module 2, after which only the root view's task polls. In the second half of Module 4, a refresh within 60 seconds of the last one does nothing unless you pull to refresh.

**Xcode's autocomplete mangles typed code.**
Turn off Xcode, Settings, Text Editing, Code Completion, "Suggest completions while typing", and turn off "Automatically insert closing braces."
