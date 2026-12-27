# Changelog

## 1.0.0

- The first version.
- Add structured events of any length, one line each. A line is cut only to a size that the caller asks for, and says so.
- The levels are 101 to 105. An event below its `threshold` writes nothing and gives the same statuses. A threshold that is no level lets
  everything through.
- LIMITS.md gives the reason for each number in the source.
- Add Log.Fixed, which writes the same lines into the caller's array without a heap.
- License first-party package material under MIT.
