# \# GlassNote

# 

# A Windows 11 desktop app for sticky notes, tasks and study tracking, with a round floating mini widget. Built with Flutter. Data stays on your PC.

# 

# \## Features

# 

# \- \*\*Sticky notes:\*\* paper style, colours, pin, collapse, duplicate, drag and resize

# \- \*\*Tasks and calendar:\*\* priorities, categories, due dates, reminders, repeating tasks, exams and deadlines

# \- \*\*Study:\*\* planner, flashcards with spaced repetition, Pomodoro, stopwatch, countdown, ambient sounds

# \- \*\*Wellbeing:\*\* habit streaks, break reminders, screen time by app and category

# \- \*\*Dashboard:\*\* daily goals, productivity score, clock

# \- \*\*Mini widget:\*\* watch-style dial with time, focus, tasks, notes and screen time

# \- \*\*Windows:\*\* system tray, start with Windows, dark and light themes

# 

# \## Requirements

# 

# \- Windows 11

# \- Flutter 3.47 or later

# \- Visual Studio with the \*\*Desktop development with C++\*\* workload

# 

# \## Run

# 

# ```powershell

# flutter pub get

# flutter run -d windows

# ```

# 

# Only one copy can run at a time. Exit GlassNote from the tray before running it again.

# 

# \## Build

# 

# ```powershell

# flutter build windows --release

# ```

# 

# The app is created at `build\\windows\\x64\\runner\\Release\\glassnote.exe`.

# 

# To share it, zip the whole `Release` folder:

# 

# ```powershell

# Compress-Archive -Path build\\windows\\x64\\runner\\Release\\\* -DestinationPath GlassNote.zip -Force

# ```

# 

# Another PC may need the Microsoft Visual C++ Redistributable.

# 

# \## Using GlassNote

# 

# \- \*\*✕\*\* hides the app to the tray. Use \*\*Exit\*\* in the tray menu to quit.

# \- The picture-in-picture button in the header opens the mini widget.

# \- Turn on \*\*Start with Windows\*\* from the release build, in Settings.

# \- Reminders and screen time tracking work only while GlassNote is running.

# 

# \## Your data

# 

# Everything is saved in `%APPDATA%\\GlassNote\\notes.json`.

# 

# Back up (exit GlassNote first):

# 

# ```powershell

# Copy-Item "$env:APPDATA\\GlassNote\\notes.json" "$HOME\\Documents\\glassnote-backup.json"

# ```

# 

# Restore (exit GlassNote first):

# 

# ```powershell

# Copy-Item "$HOME\\Documents\\glassnote-backup.json" "$env:APPDATA\\GlassNote\\notes.json" -Force

# ```

# 

# Screen time records only app names and durations, not window titles or websites.

# 

# \## Project structure

# 

# ```

# lib/

# &#x20; core/        theme, constants, storage and Windows services

# &#x20; features/    one folder per feature

# &#x20; shared/      reusable widgets

# ```

# 

# \## Main packages

# 

# `window\_manager` 0.5.2, `tray\_manager` 0.5.3, `flutter\_acrylic`, `screen\_retriever`, `material\_ui`, `ffi`

# 

# \## Uninstall

# 

# Turn off \*\*Start with Windows\*\*, exit the app, then delete the app folder. To remove your data too, delete `%APPDATA%\\GlassNote`.

