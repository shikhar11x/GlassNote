<div align="center">

# 🗒️ GlassNote

**Sticky notes, study tools and a watch-style mini widget for Windows 11**

![Flutter](https://img.shields.io/badge/Flutter-3.47+-02569B?logo=flutter&logoColor=white)
![Platform](https://img.shields.io/badge/Platform-Windows%2011-0078D4)
![Storage](https://img.shields.io/badge/Data-Local%20only-22C55E)

</div>

## 📸 Screenshots

| Dashboard | Tasks | Mini widget |
|:---:|:---:|:---:|
| ![Dashboard](docs/screenshots/dashboard.png) | ![Tasks](docs/screenshots/tasks.png) | ![Mini widget](docs/screenshots/mini.png) |

## ✨ Features

| Area | What you get |
|---|---|
| 📝 **Notes** | Paper-style sticky notes with colours, pin, collapse, duplicate, drag and resize |
| ✅ **Tasks** | Priorities, categories, due dates, reminders and repeating tasks |
| 📅 **Calendar** | Exams, assignment deadlines and upcoming events |
| 📚 **Study** | Study planner and flashcards with spaced repetition |
| ⏱️ **Focus** | Pomodoro, stopwatch, countdown and ambient sounds |
| 🔥 **Habits** | Daily streaks and weekly consistency score |
| ❤️ **Wellness** | Eye rest, stretch, water and long sitting reminders |
| 📊 **Screen time** | Usage by app, with productive and distracting categories |
| ⌚ **Mini widget** | Round, always-on-top dial for time, focus, tasks, notes and screen time |

## 🚀 Getting started

### Requirements

- Windows 11
- Flutter 3.47 or later
- Visual Studio with the **Desktop development with C++** workload

### Run from source

```powershell
git clone https://github.com/YOUR_USERNAME/glassnote.git
cd glassnote
flutter pub get
flutter run -d windows
```

### Build the app

```powershell
flutter build windows --release
```

The output is in `build\windows\x64\runner\Release\`. Share the **whole folder**, not only the `.exe`. Other PCs may need the Microsoft Visual C++ Redistributable.

## 💡 Usage

- **✕** hides GlassNote to the system tray. Choose **Exit** from the tray menu to quit.
- Use the picture-in-picture button in the header to open the mini widget.
- Enable **Start with Windows** in Settings, from the release build.
- Reminders and screen time work only while GlassNote is running.

## 🔒 Privacy

Your data stays on your PC, in `%APPDATA%\GlassNote\notes.json`. Screen time records only app names and durations, never window titles or websites.

To back it up, exit GlassNote and run:

```powershell
Copy-Item "$env:APPDATA\GlassNote\notes.json" "$HOME\Documents\glassnote-backup.json"
```

## 🗂️ Project structure

```
lib/
├── core/        # theme, constants, storage and Windows services
├── features/    # one folder per feature
└── shared/      # reusable widgets
```

## 🛠️ Built with

Flutter, Dart, `window_manager`, `tray_manager`, `flutter_acrylic`, `screen_retriever`, `material_ui` and `ffi`.

## 🗺️ Roadmap

- [ ] Backup and restore from inside the app
- [ ] Edit flashcards
- [ ] Morning goals and evening review prompts
- [ ] Windows installer