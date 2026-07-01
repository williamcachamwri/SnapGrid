# Contributing to SnapGrid

We welcome contributions!

## Getting started

- Make sure you have Xcode 15+ and macOS 13+.
- Read [DEVELOP.md](DEVELOP.md) to understand the architecture.

## Pull Request process

1. Create a feature or fix branch.
2. Make your changes, following the existing code style.
3. Run tests: `xcodebuild test -project SnapGrid.xcodeproj -scheme SnapGrid -destination 'platform=macOS'`
4. Keep SwiftLint warnings clean (`swiftlint --quiet`).
5. Open a pull request against `main`.
6. Ensure CI passes.

## Code style

- **SwiftFormat**: the repo includes `.swiftformat` — run `swiftformat .` before committing.
- **SwiftLint**: enabled in CI; opt‑in rules used.

## Reporting issues

- Use the [bug report](.github/ISSUE_TEMPLATE/bug_report.yml) template.
- Include SnapGrid version, macOS version, and steps to reproduce.

## Commit messages

- Use [Conventional Commits](https://www.conventionalcommits.org/).
- Type can be `feat`, `fix`, `test`, `docs`, `build`, `ci`, `refactor`, `style`, `chore`. For example:

  ```
  feat(shortcuts): add shortcut recorder field
  fix(window-management): handle AX failure gracefully
  test(layouts): add snap gap calculation tests
  ```

## License

By contributing, you agree that your contributions will be licensed under the [MIT License](LICENSE).
