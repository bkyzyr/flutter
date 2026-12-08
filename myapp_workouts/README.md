# Workouts

A multi-screen Flutter app for workout plans. Every session has a title, a type, a date, a participant limit, an online or offline mode, optional notes and a favourite flag. Users browse sessions, join or leave them, add and edit sessions, and keep favourites. All data lives in memory.

## Screenshots

| Phone, light                               | Phone, dark                              | Tablet, grid |
|--------------------------------------------|------------------------------------------|---|
| ![Phone light](screenshots/light_mode.png) | ![Phone dark](screenshots/dark_mode.png) |

## Decisions

The list of workouts and the profile live in the State of the shell, because three tabs and every pushed screen need the same data, and a single owner keeps them consistent. The detail screen receives the workout and callbacks through its route arguments, so it never reaches into the shell and only reports what changed. The form receives a nullable workout and returns a new one through pop, so the caller decides what to do with the result and backing out changes nothing. The list switches between a list and a grid with LayoutBuilder, because the decision depends on the width the tab actually gets and not on the whole screen size. PopScope compares the current field values with a snapshot taken when the form opened, so a form that was edited and then restored does not ask about discarding. Theme mode lives above MaterialApp in MyApp because the whole app depends on it. With the tools of week 9 I would move the shared state out of the shell into a dedicated state management solution and persist the data instead of keeping it in memory.