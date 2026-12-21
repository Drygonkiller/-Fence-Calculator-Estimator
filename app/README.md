# Fence Calculator & Estimator

Android app for offline fence estimates. Open this directory with Flutter and use
`flutter pub get`, `flutter analyze`, `flutter test`, and `flutter run` with an attached Android phone.

Each added run shares a corner by default. Uncheck the corner for disconnected runs.
Sections round up per run. Panel and picket counts use combined length.
Slope is descriptive. Tax applies to materials and markup to materials plus labour.
Currency and unit selections label the entered amounts without exchange-rate conversion.

A 150 ft Wood Privacy fence at 8 ft spacing with one gate, $10 posts and $50 panels
uses 22 posts, 19 panels and 42 rails including waste. Total $1,170 or $7.80/ft.

SQLite schema 2 adds project options and the price book without replacing M1 rows.
Only Google test ads are configured. Release signing and publication are outside this checkout.
