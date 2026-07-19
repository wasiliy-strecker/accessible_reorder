# Roadmap

The roadmap favors correctness, accessibility, and a small stable API over a
large surface area.

## Before 1.0

- Complete manual TalkBack and VoiceOver validation on physical devices.
- Add variable-span and sliver-based grid exploration without weakening lazy
  rendering or keyboard predictability.
- Validate nested-scroll and desktop trackpad edge cases.
- Add a documented migration and deprecation policy.
- Finalize repository links, package screenshots, example media, and pub.dev
  metadata before enabling publication.
- Publish an API reference and accessibility conformance statement.

## Under consideration

- Optional multi-item selection and grouped moves.
- Cross-collection transfer primitives.
- Additional grid delegates where final-index semantics remain unambiguous.
- Community-provided message translations maintained outside the runtime core.

## Explicit non-goals

- Owning application domain state.
- Depending on a particular state-management library.
- Silently mutating the caller's list.
- Replacing drag-and-drop APIs for transfers outside a collection.

Features may move between sections as platform APIs and accessibility tooling
evolve. An item on this roadmap is not a compatibility promise.
