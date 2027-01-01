# Limits

## legacy-event

- Value: 4096, 32
- Why: The compatibility `Event` embeds 4096 bytes and 32 field slots, and accepts keys up to 32 bytes. These limits preserve the original fixed record and API for existing clients. New clients choose their own byte and field storage with `State` and `Field`, and their key size is limited only by their arrays and available output storage.
- At the limit: Begin rejects budgets above the compatibility capacities, field insertion returns TooManyFields when slots fill, and longer legacy keys return InvalidKey. A caller-owned event can use larger arrays.

## integer-decimal

- Value: 19
- Why: The 64-bit signed INTEGER representation needs at most 19 decimal magnitude digits; the sign is emitted separately. The minimum INTEGER is written separately because its positive magnitude cannot be represented.
- At the limit: Every INTEGER is encoded without truncation; output storage still belongs to the caller.

## literal-scratch

- Value: 8, 21, 6, 11, 10
- Why: These fixed CHAR arrays contain only format literals plus their terminating NUL: the longest level prefix or reserved name needs 8 characters, the minimum signed INTEGER spelling needs 21, the Boolean words need 6, the redaction marker needs 11, and the timestamp prefix needs 10. They do not limit caller-supplied text or keys.
- At the limit: Each fixed word fits exactly including its terminator. Longer event names, keys, and text use caller storage.
