# Log 0.1.0 qualification

**Technically accepted by Astra · 2026-12-20 UTC.** I checked the exact line encoding, escaping and refusal cases after correction and verified the buffered client under one-byte backpressure. All nine mutations reached their intended checks. The integrated core and clean and restored consumers passed with no heap. [Accepted capsule and integration checks](evidence/stream/accepted/). Publication requires separate authorization.

The candidate provides bounded
structured events and deterministic single-line bytes; destination IO is the
caller's responsibility. It depends on exact `@oberon/stdlib =1.0.0` and uses
approved first-party MIT. Publication requires separate authorization. The
original [plan](evidence/archive/TODO.md) and [baseline inventory](evidence/archive/inputs.sha256)
are preserved. A source and test text scan found no third-party notices; this
is not a full provenance audit.

Terra runner authored the implementation and self client. Terra dist authored
the independent caller, automation and distribution. Astra independently
reviewed and ran these observations on Victus Linux x86-64, using published
Oberon 1.0.0+build-371 executable SHA-256
`1ad0fb64d32d69ad56d1055f87935aae6462aa99c4d7b04912b751e0f1f65c1f`,
Bosun and Captain 1.0.1+build-1029, and Gritpack 1.2.91+build-1356. The
three profiles are flags on one compiler. Logs are local and unsigned.

## Caller and behavior

The [installed caller](examples/Main.ob) constructs a `request.complete` event,
checks a literal canonical line, overwrites the input arrays and then transfers
the live output through a one-byte `IO.Buffered` queue. It observes WouldBlock
before every byte is drained and compares all delivered bytes. It runs without
a heap. The [self client](tests/src/Main.ob) checks a 145-byte golden line,
UTF-8 and control escaping, redaction, reserved/duplicate keys, explicit
nanosecond timestamp, quota, exact and short output and state preservation.
The caller supplies clock values; the core does not read a clock.

Astra's first heap-free probe failed because the earlier draft imported Time,
which brought unavailable `Host.Monotonic` into that profile. The runner
changed `At` to accept caller-supplied integer nanoseconds. A later probe found
incorrect final hex digits for U+2028/U+2029; the encoder now uses the low
nibble and the golden checks all 145 bytes. Another probe used stale UTF-8
continuations in a supposed oversized-ASCII input and saw BadUTF8 first; the
fixture was corrected to isolate size. These initial failures and the later
passing checks are retained; they are not counted as mutation detections.

## Mutation and replay

Astra ran clean self, independent demo, three single-site implementation
mutations, wrong expectation and restored self in debug, optimized and
heap-free profiles. All nine product mutations reached their intended
assertions; wrong control reached line 297 and is not a product mutation.
Clean and restored passed. [Results](evidence/stream/results.json),
[wrong patch](evidence/wrong-oracle.diff), source diffs, logs and gate JSON
identify each executable and outcome. A build error is not detection.

| Fault | Self-client line | Protected behavior |
|---|---:|---|
| newline | 151 | An embedded LF is escaped, preserving one physical line |
| quota | 150 | A full field budget refuses an additional field |
| short | 55 | NoSpace preserves a nonzero output cursor |

Run the README's self/demo and mutate commands in each profile with fresh
scratch and one Victus gate unit per command. Run clean and restored self
around each mutation. The example's one-byte buffer is an independent public
caller, not a claim about external transports.

## Local installation

The capsule SHA-256 is
`16b9db32eccaafd3fa17d16e15697d0969e9e86a09712ac7f63efa05ef93d44c`.
Astra ran clean install and cold frozen restore with exact stdlib through a
read-only local hub: 19 and 16 steps passed, fetching each capsule once per
run. The package files, locks and executables matched. Both installed
heap-free examples exited zero with executable SHA-256
`53249f2873879c0208198b6d09f949eb89e12c4d44fe3ba7804b02f650bfb8b1`.
The [consumer lock](evidence/stream/consumer.lock) SHA-256 is
`a31c345fafe905f4f03e8f0eb0df71d1a3f6a7527759769593665dc90455eb6b`.
The [input inventory](evidence/stream/inputs.sha256) covers source, tests,
examples, Bosun, manifest, README and license; evidence and this record are
excluded. A local fixture does not establish public registry availability.

## Pattern disposition

Reuses [preflight and commit](../oberon-ecosystem/patterns/bytes.md#3-preflight-and-commit)
for atomic event/encoding updates and [reverse communication](../oberon-ecosystem/patterns/transfer.md#7-reverse-communication)
for caller-controlled partial output. The [independent caller](examples/Main.ob)
checks every one-byte queue stop and resumed transfer. No new handbook entry is
proposed.
