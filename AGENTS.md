# Fairu Dart & Flutter SDK

- Start with [the client example](README.md#graphql-quickstart-for-agents) and [the offline catalog](operations.json). Use exact keys, argument types, required arguments and the selected fields. Do not invent helpers or assume every field is selected.
- Use ApiOperations.discover to find reads first. A mutation requires user intent and appropriate permissions. Never retry a write blindly.
- Use [synthetic requests and responses](test/fixtures.json) for tests. Cover empty results, pagination, missing arguments and errors. Keep tokens, personal data and temporary URLs out of prompts and logs.
- Regenerate with `dart tool/generate.dart`. Review output changes and run the offline suite before shipping.

```sh
dart test
dart analyze
dart tool/benchmark.dart
```
