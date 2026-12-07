# FLauncher documentation

Documentation for this fork of FLauncher, an Android TV launcher built with Flutter.

Following Dart and Flutter practice, the API is documented with dartdoc (`///`) comments in the code. The
files in this folder cover what dartdoc can't: how the parts fit together and how to keep them that way.

| Document | Contents |
|---|---|
| [architecture.md](architecture.md) | Layers, data flow, native bridge, database |
| [reusable_components.md](reusable_components.md) | Shared widgets, utilities, tokens and services, and how to use them |
| [performance.md](performance.md) | Memory-heavy operations, fixes made and open items |

## Keeping the docs up to date

Any change that affects the architecture or reusable code updates the matching document in the same commit:

- Architecture: layers, providers, data flow, native channels, database schema.
- Reusable code: a new or changed shared widget, utility, token, theme or base class.
- Performance: a change to how images, blobs or lists are loaded and held in memory.

Incidental changes (a bug fix inside one screen, a copy change, a test) don't need a doc update.
