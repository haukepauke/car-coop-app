# Car Coop Mobile App

The mobile companion app for **Car Coop**, a self-hosted platform designed for small, private car-sharing groups to manage bookings, trips, and expenses effectively.

## Features

- **📅 Booking Management**: Schedule and view car usage with support for both calendar and list views.
- **🚗 Trip Logging**: Record mileage, duration, and trip types (Vacation, Transport, Workshop).
- **💰 Expense & Payment Tracking**: Manage shared costs, fuel receipts, and settle balances between members.
- **💬 Communication**: Integrated message board for group updates and automated system notifications.
- **📍 Parking**: Save the vehicle's current location and get navigation back to it.
- **🌍 Multilingual**: Support for English, German, Spanish, French, Dutch, and Polish.

## Tech Stack

*   **Framework**: [Flutter](https://flutter.dev)
*   **State Management**: [Riverpod](https://riverpod.dev) (using code generation)
*   **API Client**: [Dio](https://pub.dev/packages/dio)
*   **Localization**: [Flutter Gen-l10n](https://docs.flutter.dev/accessibility-and-localization/internationalization)
*   **Storage**: [Flutter Secure Storage](https://pub.dev/packages/flutter_secure_storage) for credentials and Shared Preferences for settings.

## Getting Started

### Prerequisites

*   Flutter SDK `3.41.6` (see [`.flutter-version`](.flutter-version))
*   JDK 17 or newer with `javac` available
*   A running [Car Coop Server](https://github.com/haukepauke/car-coop) instance.

### Configuration

Upon first launch, the app will request the **Server URL** of your Car Coop instance. Once connected, you can sign in with your account credentials.

## License

This project is licensed under the GNU General Public License v3.0.

## F-Droid

Get [Car Coop on F-Droid](https://f-droid.org/packages/net.carcoop.app/). See the [release notes for maintainers](fdroid/SUBMISSION_NOTES.md) for the build recipe and version codes.

- only FOSS runtime dependencies are used in the Android app build
- the app connects to a user-configurable Car Coop server
- Android store metadata is included in `fastlane/metadata/android/`

### Development

1.  Clone the repository.
2.  Install dependencies:
    ```bash
    flutter pub get
    ```
3.  Generate code (for Riverpod and JSON serialization):
    ```bash
    dart run build_runner build
    ```
4.  Generate `android/local.properties` if you want to build with the Gradle wrapper directly:
    ```bash
    flutter config --android-sdk <path-to-android-sdk>
    flutter pub get
    ```
    Alternatively, export `FLUTTER_ROOT` and let Gradle pick up the Flutter SDK from the environment.
5.  Run the app:
    ```bash
    flutter run
    ```
6.  Build the unsigned Android release APKs for each architecture:
    ```bash
    flutter build apk --release --split-per-abi
    ```
