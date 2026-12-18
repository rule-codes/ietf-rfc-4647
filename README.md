# ietf-rfc-4647

Use this package when you must choose among language tags the way RFC 4647 says: to pick the one supported language that best fits a person's wanted languages (`IETF.RFC.`4647`.Lookup`), or to list every supported tag a wanted range covers (`IETF.RFC.`4647`.Filtering`, basic or extended). Wanted ranges are `IETF.RFC.`4647`.Range` values; supported tags are `IETF.BCP.`47`.Tag` values from ietf-bcp-47. To check or build a single tag, use ietf-bcp-47.

## Laws

- A range is `*` or subtags of 1 to 8 letters or digits joined by `-`, where `*` may also stand for one subtag. The first subtag is letters only. Anything else is refused.
- Case is never compared. Results are tags as given, never rewritten.
- Lookup tries ranges in order, shortens each from the right one subtag at a time (dropping a single-character subtag left at the end), and gives the first supported tag it meets, or none. The range `*` is skipped, so the caller's default applies.
- Basic filtering matches a tag that equals a range or continues it at a subtag boundary. `*` matches every tag. A range with an inner `*` matches nothing in basic filtering.
- Extended filtering lets `*` stand for any run of subtags, and stops at a single-character subtag of the tag unless the range names it.
- Filtering gives matching tags in the order of the supported list, each once.
