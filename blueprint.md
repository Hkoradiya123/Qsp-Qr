# Smart QR Attendance App

## Overview

A Flutter application for managing student attendance using QR codes. The app allows students to generate a QR code with their ID and the current date, which can be scanned to record attendance. It also provides a feature for students to view their attendance history.

## Features

*   **QR Code Generation:** Generates a unique QR code for each student, containing their ID and the current date.
*   **Home Screen Widget:** Displays the QR code directly on the home screen for quick access.
*   **Attendance Tracking:** Allows students to view their attendance history by logging in with their credentials.
*   **Secure Authentication:** Uses email and password authentication to protect student data.
*   **User-Friendly Interface:** A clean and intuitive interface built with Material Design components.

## Style & Design

*   **Theming:** Implements a modern and visually appealing theme using Material Design 3, with a color scheme derived from a primary seed color.
*   **Typography:** Utilizes custom fonts from the `google_fonts` package to create a consistent and readable text hierarchy.
*   **Layout:** Employs a responsive and well-structured layout that adapts to different screen sizes.
*   **Components:** Leverages a variety of Material components, such as `Card`, `ElevatedButton`, and `AppBar`, to create a polished user experience.

## Current Task: Display QR Code on Home Screen Widget

### Plan

1.  **Investigate the Existing Code:** Examine the Android widget provider and the Flutter main application to understand how the QR code is being generated and displayed.
2.  **Identify the Issue:** Determine why the QR code is not appearing on the home screen widget.
3.  **Implement the Fix:** Correct the code to ensure the QR code image is properly encoded and transmitted to the widget.
4.  **Update Documentation:** Reflect the changes in the `blueprint.md` file.

### Steps

*   **[Done]** Analyzed `QrCodeWidgetProvider.kt` and `home_widget_layout.xml` to confirm the Android setup.
*   **[Done]** Inspected `lib/main.dart` to understand the QR code generation and widget update process.
*   **[Done]** Identified that the QR code image was not being correctly encoded before being sent to the widget.
*   **[Done]** Modified `_updateWidget` in `lib/main.dart` to encode the QR code image as a Base64 string.
*   **[Done]** Updated `blueprint.md` to document the implemented solution.