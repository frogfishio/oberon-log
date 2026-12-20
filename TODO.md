# Log · current scope

The original [plan](evidence/archive/TODO.md) is preserved. The 0.1.0 core
constructs bounded structured events with deterministic single-line encoding.
It borrows input only for each call and does no destination IO or clock reads.

- [x] Check deterministic bytes, UTF-8/control escaping, explicit timestamps,
  field budgets, redaction, atomic output, one-byte stop/retry and mutations.
- [x] Verify the local capsule and installed heap-free consumer with a cold
  frozen restore against the pinned stdlib.
- [ ] Defer JSON/telemetry adapters, transports, global policy and optional
  drop counters until concrete callers define their contracts.
