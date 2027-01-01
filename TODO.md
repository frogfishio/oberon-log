# Log

Sink delivery and clocks belong to the caller.

## Oberon Patterns review

The bytes handbook's preflight and commit pattern informs the two-pass builder: validate and count first, then commit. Refusals leave event state and backing storage unchanged, so clients can retry. The storage client checks long keys, caller-selected capacities and failed insertion. No new handbook entry is proposed.
