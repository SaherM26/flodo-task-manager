# Flodo Task Management App

A. Overview
A clean and functional Task Management app built using Flutter. This app allows users to create, manage, and track tasks with dependency handling and smooth UI interactions.

B. Track Chosen
Track B – Mobile Specialist

C. Features Implemented

1. Core Features
- Create, Read, Update, Delete (CRUD) tasks
- Task fields:
  - Title
  - Description
  - Due Date
  - Status (To-Do, In Progress, Done)
  - Blocked By (task dependency)
- Blocked tasks appear greyed out until dependency is completed
- Search tasks by title
- Filter tasks by status

2. Advanced Features
- Draft saving (auto-save form inputs)
- 2-second simulated delay for create/update
- Loading indicator and disabled button during save
- Clean and responsive UI

D. Tech Stack
- Flutter (UI)
- Provider (State Management)
- Hive (Local Database)

E. Setup Instructions

A. Clone the repository:
    bash
   git clone <your-repo-link>
   cd flodo_task_manager
B. Install dependencies:
    flutter pub get
C. Run the app:
    flutter run