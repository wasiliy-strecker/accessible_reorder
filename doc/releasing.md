# Release process

Releases use an immutable, GitHub-first workflow. A version reaches pub.dev only
after the exact GitHub tag has passed manual platform validation.

## 1. Prepare the version

1. Update `CHANGELOG.md`, `README.md`, and the version in `pubspec.yaml`.
2. Keep public API changes documented and covered by focused tests.
3. Run the complete local quality gate:

   ```sh
   dart format --output=none --set-exit-if-changed lib test example/lib example/test tool
   flutter analyze
   flutter test --coverage --exclude-tags golden
   dart run tool/check_coverage.dart coverage/lcov.info 85
   flutter test --tags golden test/accessible_collections_golden_test.dart
   dart doc
   dart pub publish --dry-run
   cd example && flutter analyze && flutter test
   ```

4. Push the release commit and wait for every required GitHub Actions job.

## 2. Publish on GitHub

Create and push an annotated tag whose value matches `pubspec.yaml`:

```sh
git tag -a v0.1.1 -m "accessible_reorder 0.1.1"
git push origin v0.1.1
```

The tag workflow verifies the version and changelog, then creates the GitHub
release. Published tags are never moved or replaced.

## 3. Validate manually

Install from the GitHub tag and exercise the matrix in
`doc/accessibility.md`. Record defects against the released version.

If validation finds a defect, fix it in a new patch version and repeat the
GitHub-first process. Do not publish the superseded version to pub.dev.

## 4. Publish on pub.dev

Only after explicit manual approval:

1. Check out the approved tag in a clean worktree.
2. Repeat `dart doc` and `dart pub publish --dry-run`.
3. Run `dart pub publish` from the approved commit.
4. Verify the package page and install it in a fresh consumer project.

The first registry publication remains a deliberate human action. Later
versions may use pub.dev trusted publishing after the publisher is configured.
