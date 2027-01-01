# Structured logging for Oberon

`Log` builds deterministic UTF-8 structured lines without allocating memory or writing to a destination. The caller chooses storage and delivers the resulting bytes.

## Getting started

```sh
curl -fsSL https://get.gritpack.org/install/gritpack | sh
export PATH="$HOME/.frogfish/gritpack/bin:$PATH"
gritpack install oberon
oberon new demo
cd demo
gritpack add @oberon/log '=0.1.0'
gritpack add @oberon/stdlib '=1.0.0'
```

Put this in `src/main.ob`:

```oberon
(* SPDX-FileCopyrightText: Copyright (C) Alexander R. Croft *)
(* SPDX-License-Identifier: MIT *)
MODULE Main;
IMPORT L := Log, Bytes, IO, Console := IO.Console;

PROCEDURE Put(VAR dst: ARRAY OF BYTE; text: ARRAY OF CHAR): INTEGER;
VAR i: INTEGER;
BEGIN i := 0; WHILE text[i] # 0X DO dst[i] := ORD(text[i]); INC(i) END
RETURN i END Put;

PROCEDURE main(): INTEGER;
VAR e: L.State; fields: ARRAY 4 OF L.Field; data, out: ARRAY 128 OF BYTE;
    input: ARRAY 32 OF BYTE; text: ARRAY 32 OF CHAR; part, written: Bytes.Range;
    n, used, sent: INTEGER;
BEGIN
  text := "request"; n := Put(input, text); part.start := 0; part.count := n;
  ASSERT(L.BeginWith(e, data, fields, L.Info, input, part) = L.Ok);
  text := "status"; n := Put(input, text); part.count := n;
  ASSERT(L.IntWith(e, data, fields, input, part, 200) = L.Ok);
  text := "token"; n := Put(input, text); part.count := n;
  ASSERT(L.RedactedWith(e, data, fields, input, part) = L.Ok);
  used := 0; ASSERT(L.EncodeWith(e, data, fields, out, used) = L.Ok);
  written.start := 0; written.count := used;
  ASSERT((Console.WriteAllRange(Console.Stdout, out, written, sent) = IO.Ok) & (sent = used))
RETURN 0 END main;
END Main.
```

`oberon run` prints:

```text
level=info event="request" status=200 token="[REDACTED]"
```

The display example uses `IO.Console` and a heap-enabled profile. Log itself and the original assertion-only `examples/Main.ob` run heap-free.

## Caller-owned events

`Enabled(threshold, level)` checks the `Debug`, `Info`, `Warn`, `Error` and `Off` levels. A compact `State` and arrays of bytes and `Field` entries hold a staged event. Call `BeginWith(state, data, fields, level, name, part)` to start one. `IntWith(state, data, fields, key, part, value)`, `BoolWith` and `RedactedWith` take the same first five arguments; `TextWith(state, data, fields, key, keyPart, value, valuePart)` adds a UTF-8 value. `AtWith(state, data, fields, unixNanos)` adds an explicit signed Unix nanosecond timestamp; it does not consume a field slot.

`EncodeWith(state, data, fields, dst, used)` appends the entire encoded line, including LF, to `dst` and advances `used`. The data array reserves space for this LF. `NoSpace` preserves the destination and used count. Caller arrays determine the field and encoded-byte limits; keys have no additional length limit. Use the same backing arrays and preserve their contents between calls. Length mismatches return `InvalidRange`, but a same-length replacement cannot be detected. Keep backing arrays, input ranges, and destination disjoint during calls; no pointers are retained. Inputs may be reused after a successful insertion. Never copy state and then mutate shared backing arrays independently.

Keys are nonempty ASCII identifiers: a letter or underscore followed by letters, digits, underscore, hyphen or period. `level`, `event` and `unix_ns` are reserved; duplicates are refused. Names and text must be valid UTF-8. Quotes, backslashes, control characters and Unicode line separators are escaped so the event is a single line. `RedactedWith` emits the fixed marker `[REDACTED]` and never accepts a secret. Begin and field operations preflight all work and preserve state, backing and indexes on any refusal. `AtWith` refuses a repeated timestamp. The module does not read a clock or perform sink I/O. Retain an encoded prefix until your sink confirms it has been written.

## Compatibility API

`Event` embeds `MaxBytes` (4096) bytes and `MaxFields` (32) field slots. `Begin(e, level, name, part, maxFields, maxBytes)` selects budgets within those capacities; `MaxKey` (32) limits key bytes. `Int`, `Bool`, `Text`, `Redacted`, `At` and `Encode` have the same behavior as their `With` counterparts and use the embedded storage. The old record and defaults remain available for existing programs. See [LIMITS.md](LIMITS.md).

Statuses are `Ok`, `InvalidState`, `InvalidRange`, `InvalidKey`, `Duplicate`, `TooManyFields`, `TooLarge`, `NoSpace`, and `BadUTF8`. Operations require an active event. Insufficient event storage returns `TooLarge`; an exhausted field array returns `TooManyFields`. A malformed range returns `InvalidRange`; malformed UTF-8 returns `BadUTF8`.

## Running the tests

```sh
git clone https://github.com/frogfishio/oberon-log
cd oberon-log
gritpack sync
oberon run --member tests
```

The clients check escaping, transactional refusals, legacy capacities and caller-owned storage.

## Learn more

See [oberonlang.org](https://oberonlang.org).

## Licence

[MIT](LICENSE). Copyright Alexander R. Croft. Published by Frogfish LLC.
