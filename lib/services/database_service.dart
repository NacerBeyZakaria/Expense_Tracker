/// Conditional export: the Dart compiler selects one implementation at
/// compile time based on which core library is available.
///
///  - dart.library.html  → browser (Chrome / web) → localStorage backend
///  - dart.library.io    → native (Android / iOS / Windows / macOS / Linux)
///                         → sqflite backend
///
/// Both files expose an identical `DatabaseService` class with the same
/// public API, so nothing else in the project needs to know which one is
/// active. This is the standard Dart pattern for platform-conditional code
/// (see: https://dart.dev/guides/libraries/create-library-packages#conditionally-importing-and-exporting-library-files).
export 'impl/database_service_native.dart'
    if (dart.library.html) 'impl/database_service_web.dart';
