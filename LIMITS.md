# Limits

A line, a field and the number of fields may be of any size. A line is cut only to a size that the caller asks for.

## smallest-line
- Value: 30
- Why: So much is needed for the longest level, an empty name and the mark ` cut=true`: `level=error event="" cut=true` has 29 bytes,
  and the line feed is one more. With less, a line that was cut could not say so.
- At the limit: `Within` and `Begin` of `Log.Fixed` return `NoSpace` for a smaller size, and nothing is written.

## mark-of-a-cut
- Value: 10, 9, 8
- Why: ` cut=true` has 9 bytes, numbered 0 to 8, and with the line feed 10. So much is kept free in every line that has a size.
- At the limit: a field that would reach into them is cut or left out, and the line ends with the mark.

## digits
- Value: 20, 16
- Why: The longest `INTEGER` has 19 digits, and one place is spare. There are 16 digits in the notation for control characters, such as
  `\u0007`.
- At the limit: no number needs more, so nothing happens.
