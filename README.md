# @oberon/log

`@oberon/log` constructs bounded structured events and encodes deterministic
single-line bytes. It performs no destination IO and can be used with
`--heap none`. It is MIT licensed and depends on exact `@oberon/stdlib =1.0.0`.

## Consumer example

For a package available on the public registry, create `gritpack.toml` in an
empty directory:

```toml
[package]
name = "@oberon/log-demo"
version = "0.1.0"
dialect = "oberon/07z"
encoding = "source/utf8"
files = ["src/**"]

[dependencies]
"@oberon/stdlib" = "=1.0.0"
```

The manifest pins stdlib directly because this client imports `Bytes` and
`IO.Buffered`. Run `gritpack add @oberon/log '=0.1.0'` and `gritpack verify`.
Save this as `src/Main.ob`:

```oberon
MODULE Main;
IMPORT L := Log, Bytes, IO, B := IO.Buffered;

PROCEDURE main(): INTEGER;
VAR e: L.Event; q: B.Buffer; part, valuePart: Bytes.Range;
    event: ARRAY 16 OF BYTE; status: ARRAY 6 OF BYTE;
    path: ARRAY 4 OF BYTE; value: ARRAY 7 OF BYTE; gold: ARRAY 62 OF BYTE;
    output, collected: ARRAY 128 OF BYTE; storage: ARRAY 1 OF BYTE;
    used, n, i, rc: INTEGER;
BEGIN
  event[0] := 114;
  event[1] := 101;
  event[2] := 113;
  event[3] := 117;
  event[4] := 101;
  event[5] := 115;
  event[6] := 116;
  event[7] := 46;
  event[8] := 99;
  event[9] := 111;
  event[10] := 109;
  event[11] := 112;
  event[12] := 108;
  event[13] := 101;
  event[14] := 116;
  event[15] := 101;
  status[0] := 115;
  status[1] := 116;
  status[2] := 97;
  status[3] := 116;
  status[4] := 117;
  status[5] := 115;
  path[0] := 112;
  path[1] := 97;
  path[2] := 116;
  path[3] := 104;
  value[0] := 47;
  value[1] := 104;
  value[2] := 101;
  value[3] := 97;
  value[4] := 108;
  value[5] := 116;
  value[6] := 104;
  gold[0] := 108;
  gold[1] := 101;
  gold[2] := 118;
  gold[3] := 101;
  gold[4] := 108;
  gold[5] := 61;
  gold[6] := 105;
  gold[7] := 110;
  gold[8] := 102;
  gold[9] := 111;
  gold[10] := 32;
  gold[11] := 101;
  gold[12] := 118;
  gold[13] := 101;
  gold[14] := 110;
  gold[15] := 116;
  gold[16] := 61;
  gold[17] := 34;
  gold[18] := 114;
  gold[19] := 101;
  gold[20] := 113;
  gold[21] := 117;
  gold[22] := 101;
  gold[23] := 115;
  gold[24] := 116;
  gold[25] := 46;
  gold[26] := 99;
  gold[27] := 111;
  gold[28] := 109;
  gold[29] := 112;
  gold[30] := 108;
  gold[31] := 101;
  gold[32] := 116;
  gold[33] := 101;
  gold[34] := 34;
  gold[35] := 32;
  gold[36] := 115;
  gold[37] := 116;
  gold[38] := 97;
  gold[39] := 116;
  gold[40] := 117;
  gold[41] := 115;
  gold[42] := 61;
  gold[43] := 50;
  gold[44] := 48;
  gold[45] := 48;
  gold[46] := 32;
  gold[47] := 112;
  gold[48] := 97;
  gold[49] := 116;
  gold[50] := 104;
  gold[51] := 61;
  gold[52] := 34;
  gold[53] := 47;
  gold[54] := 104;
  gold[55] := 101;
  gold[56] := 97;
  gold[57] := 108;
  gold[58] := 116;
  gold[59] := 104;
  gold[60] := 34;
  gold[61] := 10;
  ASSERT(~L.Enabled(L.Warn, L.Info)); ASSERT(L.Enabled(L.Info, L.Info));
  part.start := 0; part.count := LEN(event);
  ASSERT(L.Begin(e, L.Info, event, part, 8, 256) = L.Ok);
  part.count := LEN(status); ASSERT(L.Int(e, status, part, 200) = L.Ok);
  part.count := LEN(path); valuePart.start := 0; valuePart.count := LEN(value);
  ASSERT(L.Text(e, path, part, value, valuePart) = L.Ok);
  FOR i := 0 TO LEN(event)-1 DO event[i] := 0 END;
  FOR i := 0 TO LEN(value)-1 DO value[i] := 0 END;
  used := 0; ASSERT(L.Encode(e, output, used) = L.Ok);
  ASSERT(used = LEN(gold)); FOR i := 0 TO used-1 DO ASSERT(output[i] = gold[i]) END;

  (* A one-byte queue blocks until the previous byte is consumed. *)
  B.Init(q, storage);
  FOR i := 0 TO used-1 DO
    rc := B.WriteSome(q, storage, output, i, 1, n);
    ASSERT((rc = IO.Ok) & (n = 1));
    rc := B.WriteSome(q, storage, output, i, 1, n);
    ASSERT((rc = IO.WouldBlock) & (n = 0));
    rc := B.ReadSome(q, storage, collected, i, 1, n);
    ASSERT((rc = IO.Ok) & (n = 1))
  END;
  ASSERT(B.Pending(q) = 0);
  FOR i := 0 TO used-1 DO ASSERT(collected[i] = gold[i]) END
RETURN 0 END main;
END Main.
```

Build with `oberon build . -O --heap none -o demo` and run `./demo`. Success
is silent with exit zero. The client compares the encoded event with a literal
golden line, overwrites input arrays after insertion and transfers the line
through a one-byte buffer, checking each WouldBlock and retry. Keep the lock;
restore with `gritpack sync --frozen` and run `gritpack verify`.

For a separately staged local hub, append `--hub "$hub" --ca "$ca"` to both
`gritpack add` and `gritpack sync --frozen`. The hub must serve Log and its
pinned stdlib. A local fixture does not establish public availability.

## Event ownership and output

Call `Enabled` before formatting optional fields. `Begin` takes a level, event
name byte range, maximum field count and byte budget. `Int`, `Bool`, `Text`
and `Redacted` append fields in caller order. The event owns its staged bytes;
input ranges are borrowed only for the call and may be reused after success.
The fixed ceilings are 4,096 encoded bytes, 32 fields and 32 ASCII bytes per
key; callers can choose smaller budgets. `level`, `event` and `unix_ns` are
reserved names. Duplicate and invalid keys are refused. `At` takes an explicit
signed integer count of Unix nanoseconds; it neither reads a clock nor consumes
the user field quota. Elapsed durations are separate caller-supplied fields.

Text is UTF-8 checked and quoted, with controls, quotes and backslashes escaped.
`Redacted` emits the fixed marker `[REDACTED]` and never receives a secret.
On refusal, field operations preserve the previous event. `Encode` checks the
entire line including the final LF before writing; NoSpace preserves all output
bytes and `used`. It does not deliver to a sink. A caller must retain the
encoded live prefix while a destination accepts partial writes, advance only
confirmed progress and retry after WouldBlock. Do not report a broken sink by
recursively logging through that same sink.

## Checking a source checkout

Use Bosun and Captain 1.0.1+build-1029, Gritpack 1.2.91+build-1356,
Oberon 1.0.0+build-371 and the verified published stdlib 1.0.0 on Linux
x86-64. The compiler SHA-256 is
`1ad0fb64d32d69ad56d1055f87935aae6462aa99c4d7b04912b751e0f1f65c1f`.
Set `compiler` and `stdlib` to absolute paths; use a fresh absolute scratch and
one Victus gate unit per command.

```sh
bosun list --json
bosun check
bosun test compiler="$compiler" stdlib="$stdlib" scratch="$(mktemp -d)" suite=self profile=heap-free
bosun test compiler="$compiler" stdlib="$stdlib" scratch="$(mktemp -d)" suite=demo profile=heap-free
bosun mutate compiler="$compiler" stdlib="$stdlib" scratch="$(mktemp -d)" profile=heap-free fault=newline
```

Run `debug`, `optimized` and `heap-free`. Mutations `newline`, `quota` and
`short` must reach their designated self-client assertions. `wrong` changes an
expectation and is a runner control, not a product mutation. Run each between
clean and restored tests. A build failure is not detection. The published
stdlib source is verified before copying.

### Staged installation check

Run `bosun check` to produce `.bosun/log.capsule`. With a read-only loopback
hub serving Log and the pinned stdlib, an absolute CA and compiler path, and
an existing fresh absolute scratch directory, run each as a separate Victus
gate unit with the same arguments:

```sh
bosun install compiler="$compiler" scratch="$scratch" hub="$hub" ca="$ca" path="$PATH"
bosun restore compiler="$compiler" scratch="$scratch" hub="$hub" ca="$ca" path="$PATH"
```

Install creates a consumer; restore copies its lock into a separate fresh
consumer with empty caches. Both compare the capsule with the lock and
installed files, then run the README example under `--heap none`. The local hub
is prepared separately; neither task publishes.
