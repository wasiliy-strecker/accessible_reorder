# accessible_reorder catalog

Interactive multi-platform catalog for the local `accessible_reorder` package.

The example demonstrates:

- A priority list with a locked item and constrained drop positions
- A responsive reorderable color grid
- Mouse, touch, keyboard, and screen-reader workflows
- Dark and light themes
- A high-contrast preview
- An in-app accessibility and keyboard guide

Run it from this directory:

```sh
flutter pub get
flutter run
```

For a fixed local web address:

```sh
flutter run -d chrome --web-port=53545
```

The app intentionally depends on the package through `path: ..` and has no
network service, account, analytics, or secrets.
