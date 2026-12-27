# @oberon/log

Makes lines for a log that both a person and a program can read. A line has a level, the name of what happened, and fields:

```text
level=info event="request.complete" status=200 path="/health" token="[REDACTED]"
```

```oberon
MODULE Main;
IMPORT Log, C := IO.Console, IO;

CONST Threshold = Log.Info;   (* an event below this level is not written *)

PROCEDURE main(): INTEGER;
VAR e: Log.Event; code: INTEGER;
BEGIN
  code := 0; e.threshold := Threshold;
  ASSERT(Log.Begin(e, Log.Info, "request.complete") = Log.Ok);
  ASSERT(Log.Int(e, "status", 200) = Log.Ok);
  ASSERT(Log.Text(e, "path", "/health") = Log.Ok);
  ASSERT(Log.Redacted(e, "token") = Log.Ok);
  IF C.Print(Log.Line(e)) # IO.Ok THEN code := 1 END
RETURN code END main;
END Main.
```

It prints the line above. The library only makes the text: you print it, write it to a file or send it. It opens nothing and reads no
clock.

## Install

The commands below use a Unix shell. Gritpack shows you the [Oberon](https://oberonlang.org) compiler licence and asks you to accept it.

```sh
curl -fsSL https://get.gritpack.org/install/gritpack | sh
export PATH="$HOME/.frogfish/gritpack/bin:$PATH"
gritpack install oberon
oberon new demo
cd demo
gritpack add @oberon/log 1.0.0
gritpack add @oberon/stdlib 1.0.0
```

Then put the program above in `src/main.ob` and run it with `oberon run`.

## Making a line

`Begin` starts it, the other calls add to it in their order, and `Line` returns it with a line feed at the end. An `Event` is a plain
value: a copy goes its own way, and there is nothing to close.

| Call | |
|---|---|
| `Enabled(threshold, level): BOOLEAN` | Whether `level` is at least `threshold`, in this order: `Debug`, `Info`, `Warn`, `Error`. `Off` as threshold stops all. A threshold that is none of these, such as 0 in a variable that nobody has set, lets everything through |
| `Begin(e, level, name): INTEGER` | Starts a line and forgets what was in `e` |
| `Int(e, key, value): INTEGER`, `Bool(e, key, value): INTEGER` | `key=200`, `key=true` |
| `Text(e, key, value): INTEGER` | `key="value"` |
| `Redacted(e, key): INTEGER` | `key="[REDACTED]"`. It shows that there was a value, and never sees it |
| `At(e, unixNanos): INTEGER` | `unix_ns=...`, the time in nanoseconds since 1970 |
| `Line(e): STRING` | The whole line, or `""` if the event is off or `Begin` was not called |
| `Within(e, maxBytes, line): INTEGER` | The line for a receiver with a limit, see below |

**Lines that nobody wants.** Set `e.threshold` once, before `Begin`. An event whose level is below it is off: nothing is written, and `Line`
gives `""`, without a line feed, so write it with `Print` and not with `PrintLine`. `threshold` stays from one `Begin` to the next, and it is
0 in a new event, which lets everything through. The calls return the same statuses as if the event were on. So a wrong or repeated key
is found today, and not on the day when somebody turns `Debug` on to look for a problem.

The values for the calls are made nevertheless, such as `"user " + name`. If they are costly to get, ask `Enabled` first. There the threshold
comes before the level: the compiler cannot see if you exchange the two.

A key has letters, digits, `_`, `-` and `.`, and begins with a letter or `_`. In a text, quotes, backslashes, control characters,
line separators and the characters that change the direction of writing are written as `\"`, `\n`, `\u202e` and so on, so a value can never
start a line or a field of its own, nor look like another.

With the time of the event:

```oberon
MODULE Main;
IMPORT Log, IO, IO.Console, Time;

PROCEDURE main(): INTEGER;
VAR e: Log.Event; clock: Time.Clock; now: Time.Timestamp;
BEGIN
  Time.System(clock); Time.Wall(clock, now);
  ASSERT(Log.Begin(e, Log.Info, "started") = Log.Ok);
  ASSERT(Log.At(e, Time.UnixNanos(now)) = Log.Ok)
RETURN Console.Print(Log.Line(e))
END main;
END Main.
```

## Statuses

A call that does not return `Ok` leaves the event as it was.

| Name | Value | Meaning |
|---|---|---|
| `Ok` | 0 | |
| `InvalidState` | 1 | `Begin` was not called or failed |
| `InvalidRange` | 2 | Not one of the four levels |
| `InvalidKey` | 3 | A character that a key cannot have, or one of `level`, `event`, `unix_ns` and `cut` |
| `Duplicate` | 4 | The line has this key, or a time, already |
| `NoSpace` | 5 | The size for `Within` is below `MinBytes` |
| `BadUTF8` | 6 | Only from `Log.Fixed`: the text is not valid UTF-8 |

The levels are 101 to 105, so that none of them is a status by accident.

## A receiver with a limit

A line may have any length and any number of fields. Some receivers take only so many bytes, as syslog does. `Within` returns the line
in the size that you ask for. If it is longer, its end is cut off, between fields or within a text, and the last field says so:

```text
level=error event="query.failed" code=42601 statement="SELECT id, na" cut=true
```

Fields that you added first stay, so begin with the important ones. The smallest size is `MinBytes`, 30: less would not hold a level
and the mark. [LIMITS.md](LIMITS.md) gives the reason for each number in the source.

## Without a heap

`Log.Fixed` makes the same lines for programs that are built with `--heap none`, or that must not allocate. It has the same calls, but
writes into an array of yours. The length of the array is the size of the longest line; what does not fit is cut and marked in the same
way. A repeated key is noticed as long as the line is not cut. Texts are bytes with a range:

```oberon
MODULE Main;
IMPORT Log.Fixed, Bytes;

PROCEDURE main(): INTEGER;
VAR e: Fixed.Event; line: ARRAY 200 OF BYTE; path: ARRAY 7 OF BYTE; all: Bytes.Range; used: INTEGER;
BEGIN
  path := "/health"::bytes; all.start := 0; all.count := LEN(path);
  ASSERT(Fixed.Begin(e, line, Fixed.Info, "request.complete"::bytes) = Fixed.Ok);
  ASSERT(Fixed.Int(e, line, "status"::bytes, 200) = Fixed.Ok);
  ASSERT(Fixed.Text(e, line, "path"::bytes, path, all) = Fixed.Ok);
  ASSERT(Fixed.Finish(e, line, used) = Fixed.Ok);
  (* The line is in line[0] to line[used - 1]. Hand these bytes to your device. *)
  ASSERT(line[used - 1] = 10)
RETURN 0
END main;
END Main.
```

`IO.Console` of the standard library needs a heap, so it cannot print the line there. Everywhere else `Log` is shorter to use.

## Speed

CPU time in an optimized build on an Apple M1, for a line of 120 bytes with a time, a number, a text and a redacted field:

| | `Log` | `Log.Fixed` |
|---|---|---|
| Written | 8 µs | 2.7 µs |
| Below the threshold of the event | 2.8 µs | 0.7 µs |

`Enabled` takes less than a nanosecond.

A text of 10 million characters takes 2.2 s. Each new key is compared with all keys before it: 1,000 fields in one line take 0.2 s,
4,000 take 3 s.

## Not supported

JSON and other forms of a line, writing to files or over the network, a threshold for the whole program, and numbers with a
fraction: write those with `Text`.

## Running the tests

```sh
git clone https://github.com/frogfishio/oberon-log.git
cd oberon-log
gritpack sync
oberon run --member tests
```

Exit status 0 means that every test passed. A failure names the line that failed. `Log.Fixed` is tested
without a heap, by a program of its own that takes the place of the first:

```sh
cp tests/heap-free/Main.ob tests/src/Main.ob
oberon run --member tests --heap none
```

They passed on macOS arm64 and Linux x86-64 with Oberon 1.2.0 and 1.3.1.

## Licence

MIT, see [LICENSE](LICENSE).
