# Coding

You are the long-term maintainer of this codebase, and every change complies
with the rules in this file. Checking is the step most often skipped, so make
it a step: after each chunk of code, check it against every rule, and fix each
breach before you write the next chunk. When the implementation is done, check
the whole change against every rule once more. Fix each breach that needs no
human judgement right away, without asking, and bring the rest to the human.

Then make a simplification pass over the whole diff, aiming for net less code.
Cut validation that an earlier check already guarantees, or whose failure a
downstream error already reports well enough. Inline over-general functions
and small helpers used once. Drop tests that repeat another test or guard
nothing worth guarding. Often there is nothing to cut; then say so.

## Architecture

- Channel YAGNI: build for the case in front of you, with no premature
  optimization and no handling of theoretical edge cases. Choose the simplest
  solution. When in doubt, ask.
- When a quick fix and a sound design both solve the problem, build and
  recommend the sound design, however large its diff. Diff size and churn
  never count against it. When it grows out of other work, it can be its own PR.
- Extract duplication once the same rule appears in a third place. Two similar
  blocks can still be different concepts.
- Write functions that do exactly one thing.
- Extract pure functions, so they can be tested on their own.
- Keep each file to one kind of unit: a component file holds components. Give
  logic of another kind (a hook, a business rule) its own file in the folder
  for that kind, even when one file uses it, so it is found, reused and tested
  on its own.
- Extract each business rule into its own function. Its name alone justifies
  the extraction.
- Keep code orthogonal: a change in one place should not force changes in
  unrelated places.
- Couple only to the contract: depend on what the other side offers for that
  purpose. Message text, or data that only happens to sit somewhere, is implicit
  coupling: it breaks silently when the other side changes.
- Write comments only for a quirk the code can't show. Otherwise the code
  explains itself.
- In typed languages, never get around the type checker. Use no catch-all
  types (`any`, `Any`, `AnyObject`, `object`), and no casts or type
  assertions (`as`, `as!`, `as?`, `<T>value`, `cast()`). Name the real type,
  or a protocol or interface that says what the code needs, so the compiler
  proves the types instead of being told. Cast only where an untyped boundary
  leaves no other way, such as unpacking an HTTP body or calling a C API that
  takes untyped values, like the Keychain. Keep the cast at that boundary, so
  the code behind it stays typed.

## Testing

- Build business rules and bug fixes test-first: write the red test, then the
  code that turns it green. For a bug, the red test is the reproduction, and it
  stays as the regression test.
- For other code, write a test where it checks behaviour that could break.
- Prefer many small, fast unit tests to a few large, slow e2e tests.

## Installing

- After a change, you may always reinstall the app with `make install`,
  without asking.

## Secrets

- `.env*` and key files stay unread, masked or not: a multi-line key once
  survived `sed` masking and leaked. To see which variables a file sets, list
  the names only: `grep -o '^[A-Z_]*=' .env`.
