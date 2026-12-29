## Unreleased

- Before retrying a test on an Android emulator, verify that it has finished
  booting. If boot cannot be verified, stop and preserve the failed attempt's
  exit code.

## 1.1.8

- The README comparison with `RegExp` is now a decision table. It says when each
  engine is the better choice, including the cases where `RegExp` is.
- The README no longer makes claims about another package's documentation. The
  comparison now says only what `re2` does: it rejects backreferences and
  lookaround when the pattern is compiled.
- The `Re2Set` section no longer says its cost is independent of the number of
  patterns. It now says what grows with the match count and the pattern count.
- The platforms section reports only what CI runs. A generated Flutter app
  matches a pattern on Linux, on Android emulators at API 24 and 36, and on an
  iOS simulator. The section no longer reports Flutter apps on macOS and
  Windows as verified.
- The pubspec declares `platforms:` (Android, iOS, Linux, macOS, Windows), the
  same five that pub.dev derived for 1.1.7. Web is not listed.
- The README names `tool/redos_figure.dart`, not `tool/redos_chart.dart`, as the
  script that draws the first chart. It also says that `example/redos.dart`
  prints the quoted sizes, and the `Re2Set` API docs no longer claim a cost
  independent of the pattern count.
- The package resolves again in apps on Flutter 3.38 to 3.44. The
  `code_assets` constraint is now `>=1.2.1 <3.0.0`. Version 2 of `code_assets`
  needs a newer `meta` than those Flutter releases pin.
- The `test` dev dependency is now `^1.27.0`, and `frontend_server_client`
  `^4.0.0` is a new dev dependency. With the old bounds `dart pub downgrade`
  resolved versions that do not build or run on Dart 3.10. CI now tests the
  lowest versions on Dart 3.10.0.
- `matchAsPrefix`, and `String.startsWith` with a `Re2`, now make one native
  match call at the given start. Before, they collected every match from that
  start to the end of the input. The result is the same.

## 1.1.7

- The build hook returns early when a build does not request code assets.
  It read the target OS for the RE2 build first, and that setting exists only
  in code-asset builds; any other build failed inside the hook. A new test
  runs the hook with no asset types requested.

## 1.1.6

- `code_assets` moved to `^2.0.0`. The 1.x constraint would have cost this
  package a pub.dev scorecard point once the grace period on the 2.0.0 release
  expires. The native build produces the same library; the test suite runs
  against a freshly compiled one.

## 1.1.5

- `bench/compare.dart` runs both directions of the comparison in one command:
  four catastrophic patterns against `dart:core` in a timed-out worker isolate,
  and three ordinary patterns where `RegExp` is the faster choice. The
  catastrophic set now includes the URL validator from dart-lang/sdk#61284 and
  the pattern behind Cloudflare's July 2019 outage.

## 1.1.4

- The screenshot description for `doc/redos.png` was 184 characters.
  pub.dev requires those under 160, and it was withholding 10 of the
  package's 160 pub points for it. It is now 147 characters. The two
  measurements it reports are unchanged: 2.9 seconds for `dart:core` at 28
  characters, 27 microseconds for re2.

## 1.1.3

- A log-scale chart of the ReDoS measurement. The terminal recording already
  had the numbers; the chart has the shape, and the shape is the argument — a
  straight line on a log axis is exponential growth, so the gap between the two
  engines widens forever rather than being a constant factor. Plotted by
  `tool/redos_figure.dart` from its own run, with each line labelled by how it
  was timed.

## 1.1.2

- The section on why to reach for this rather than the alternative now sits
  directly under the recording, instead of below a long explanation. Someone
  deciding whether to install it reads the choice before the mechanics, and
  the section was landing past the fold where it answered nobody.

## 1.1.1

- The README opens with a recording of the package running, rendered from a
  real execution rather than drawn: the command is run, its exit code checked,
  and the frames built from the bytes it printed. `tools/term-trailer.sh` in
  the portfolio repository makes it, so it can be regenerated when the numbers
  move.

## 1.1.0

- The README now answers, in its first screen, why to reach for this rather
  than the zero-dependency route or the package that already owns the
  category. Both answers carry the file and line, or the issue number, that
  a reader can check. A "reach for it when" list and a sentence on when to
  skip it follow, because a page that only argues for itself is not useful
  for deciding.

## 1.0.5

- The README opens on the curve now. `tool/redos_chart.dart` times both engines
  on `(a+)+$` as it runs and draws `doc/redos.png` from what it measured. The
  picture carries this machine's numbers rather than a claim. On the run
  that produced the committed file, `dart:core` went from 6 ms at 18 characters
  to 2.9 s at 28, doubling every two characters, while re2 sat near 27
  microseconds across the same range and finished 100,000 characters in 5.1 ms.
- The caption names the dip at the left of the re2 line rather than smoothing
  it away. That point is the first `hasMatch` in the process paying for the
  native call once, and every point after it is the steady cost.
- Documentation and tooling only. No API, behaviour or native change.

## 1.0.4

Documentation only. No API, behaviour or native change.

- The platform table said Flutter mobile was not tested yet. It is tested now,
  and it works. A Flutter app that constructs a `Re2` at startup and prints the
  result reports `hasMatch=true` on an iPhone 17 Pro simulator running iOS 26.5
  and on an Android 15 arm64 emulator (API 35). The row reads yes.
- The Platforms section says how that was checked. Running the match inside the
  app process is the evidence that matters here, because a build can go green
  while the library fails to load: that is what 1.0.1 shipped on Android, where
  the first `Re2(...)` threw `dlopen failed`.

## 1.0.3

Documentation only. The README quoted several measurements more precisely than
anything in the repository could reproduce, and one claim had no committed
artifact behind it at all.

- Quote the FFI overhead as a measured band rather than one figure. The README
  read "193 microseconds for each of the three patterns". Three runs of
  `bench/ffi_overhead.dart` on the 64 KB row produced 186 to 191, and no run
  produced 193 on all three at once. It now reads about 190 and gives the
  spread. The `RegExp` range in the same sentence read 7 to 275; measured, it
  is under 7 to about 270.
- Say that the ratio table is a single run. Its cells move by a few percent
  between runs. Across three runs the smallest literal-alternation cell at the
  four sizes the table shows is 20.17x, at 16 B, where both engines print near
  the resolution of the figure. The sentence reading off that column now says
  over 20x where it used to say at least 22x.
- Correct the compiled-build row and drop an unmeasured claim about Flutter.
  The 64 KB row quoted from `dart build cli` is one printed row rather than three
  figures gathered from different runs: 0.20x, 0.35x and 15.70x. `RegExp` slows
  by 2.6x to 5.3x against re2's 1.5x to 1.8x. The
  README also said a Flutter release build made that row the relevant one for
  anyone shipping a Flutter app. It is a different toolchain and nothing here
  has measured it. The README now says to run the benchmark in the mode you
  ship.
- Add `test/syntax_table_test.dart`. The "Supported syntax" table said every
  row had been checked by constructing the pattern on both engines, and no
  committed code did that, which left the table free to go stale if either
  engine changed. Fourteen cases now do it: each pattern is constructed on
  `dart:core` and on `re2`, run wherever both accept it, and the one difference
  that does not throw is covered as well, a default `RegExp(r'\p{L}+')`
  matching the literal text `p{L}` where `re2` matches letters.

No API or behaviour change.

## 1.0.2

- **Fix the Android build loading nothing on a device.** The shim is C++, and
  the toolchain links the C++ standard library dynamically there by default,
  so it shipped with a `DT_NEEDED` on `libc++_shared.so` that nothing puts in
  the APK. The build stayed green and the first `Re2(...)` threw
  `dlopen failed: library "libc++_shared.so" not found`. It is linked
  statically now.

  Fixing that uncovered a second one underneath: RE2's DFA budgeting calls
  `log`, Android keeps math in a separate libm, and its linker will not
  resolve a symbol from a library absent from `DT_NEEDED`. While the shared
  C++ runtime was there it pulled libm in transitively and hid the omission;
  with static linking the device failed on `cannot locate symbol "log"`.
  libm is now linked explicitly on Android and Linux.

  Verified end to end rather than by inspection: on an arm64 Android 15 image
  with SELinux enforcing, and on an iOS 26 simulator, a compile-and-match
  round trip now succeeds. `DT_NEEDED` reads libm, libdl, libc.

## 1.0.1

- Correct the 1,000,000-character figure in the README. It read 1.9
  milliseconds, and no committed artifact produced that number:
  `bench/bench.dart` stopped at 100,000 characters, and the
  1,000,000-character test asserts a time bound without printing a time. The
  benchmark now runs the 1,000,000-character case as its last ReDoS row, and
  the README quotes what it prints, about 6 milliseconds. No API or behaviour
  change. (That row is a single shot and lands between 5.2 and 6.5
  milliseconds across runs here, which is why it is quoted to the nearest
  millisecond rather than the 5.9 this entry first claimed.)
- Correct the `re2` figure for the 28-character case in the README. It read 2
  microseconds, and nothing measurable produced it. The row `bench/bench.dart`
  printed is the first `hasMatch` in the process, which costs a few hundred
  microseconds because it pays a one-time warm-up; a call in steady state
  costs about 0.17 microseconds. The 2 came from `doc/benchmark.png` and sat
  between the two, matching neither. The benchmark now prints both, labelled
  `re2 (first call)` and `re2 (warm loop)`, the warm one measured with the same
  loop-and-divide the benign section already used, and the README quotes both
  and names the reason for the gap. The warm loop runs after the single-shot
  rows: run earlier it warms them, and the 100,000- and 1,000,000-character
  rows then measure something else. The warm-up is not the dynamic library,
  which is loaded, and the pattern compiled, by the untimed constructor.
- Correct the `dart:core` figure in the same sentence. It read 2.75 seconds,
  which came from the chart and not from the benchmark; `bench/bench.dart`
  prints about 3 seconds for that row.
- Remove `doc/benchmark.png` and its pub.dev screenshot entry. The chart drew
  seven values of `n` and called every point a real median measurement, but no
  committed code produced any of them, and no such code has ever been in this
  repository. Its flat "2 us" line matched nothing measurable, its "1.3 million
  times faster" followed from that line, and its caption still carried the 1.9
  milliseconds the first entry above retracts. A chart this repository cannot
  regenerate is the same defect as a number it cannot. It is gone rather
  than redrawn into figures that would drift again. What it showed is in
  `bench/bench.dart`, which anyone can run.
- Quote the benign FFI overhead as a bit under 2x rather than roughly 2x. It
  measures 1.7x to 1.8x now that the ReDoS section warms the shared match path
  before the benign loop runs.

## 1.0.0

First stable release. From here the public API follows semantic versioning: a
breaking change will not land without a major-version bump.

- Make `Re2Match`'s constructor private. It took the match's internal
  representation as positional arguments (parallel start and end lists plus a
  name-to-index map), so leaving it public would have frozen that representation
  into the API and let outside code build a match with arbitrary internal state.
  Nothing outside the package ever constructed one: `Re2.firstMatch` and
  `Re2.allMatches` still build every `Re2Match`, and its methods and getters
  (`group`, `namedGroup`, `groupNames`, `operator []`, `start`, `end` and the
  rest) are unchanged.
- Narrow `Re2Match.pattern` from `Pattern` to `Re2`. The value there is always
  the `Re2` that produced the match, so callers reach its members without a
  cast. This mirrors `RegExpMatch`, which narrows its own `pattern` to `RegExp`.
  Narrowing a getter's return type is a breaking change, which is why it is
  done now rather than after the freeze.
- Correct an overstated parity claim in the docs. The README and the 0.3.0
  changelog entry said results "match `dart:core`'s `RegExp` exactly, including
  UTF-16 offsets outside the Basic Multilingual Plane", and the `allMatches`
  doc comment claimed the same for its results. The offset half holds: offsets
  are UTF-16 indices, astral characters count as two units, and
  `substring(match.start, match.end)` is always the matched text. The parity
  half was too strong. RE2 matches whole Unicode code points, the way
  `RegExp(unicode: true)` does, so on non-BMP input a single-character construct
  like `.` matches a whole astral code point where a default `RegExp` matches
  one UTF-16 code unit. On ASCII and BMP input the two agree. The README now
  states the difference, and the `allMatches` doc comment no longer claims exact
  parity.

## 0.5.2

- Rework the README around how RE2 actually works: a log-scale benchmark of
  `(a+)+$` where the backtracking engine reaches 2.75 s at 28 characters while
  re2 stays near 2 microseconds, and a diagram of why (a backtracking engine
  searches every way to split the input, RE2 walks a state machine once). No
  code change.

## 0.5.1

- Fix a silent encoding bug: every FFI call site in `Re2` and `Re2Set` turned
  a Dart `String` into bytes with `utf8.encode`, which replaces an unpaired
  UTF-16 surrogate (a legal Dart string code unit on its own, for instance
  `String.fromCharCode(0xD800)`) with the UTF-8 bytes for U+FFFD before RE2
  ever saw the text. Two strings differing only in which lone surrogate they
  carried, or one with a lone surrogate against one with a literal U+FFFD,
  encoded to identical bytes and matched each other, and `Re2.escape` stopped
  being injective: `Re2.escape(s1) == Re2.escape(s2)` for two different
  `s1`/`s2`, and `Re2(Re2.escape(s1)).hasMatch(s2)` was `true`. Both are the
  kind of input that shows up in the untrusted-input case this package is for,
  such as a malformed `\uD800`-style JSON escape.
- Encoding now goes through a small WTF-8 codec instead
  (`lib/src/wtf8.dart`): a lone surrogate gets its own 3-byte sequence rather
  than being substituted, and the encoding is byte-for-byte identical to
  `utf8.encode` for every well-formed string. No public API change.
- Fix a NUL-truncation bug in compile-error diagnostics: `re2_error()` and
  `re2_set_add()`'s error output were read back as NUL-terminated C strings,
  but RE2's own diagnostic text can quote a slice of the original pattern and
  that slice can itself contain an embedded NUL (this package accepts
  patterns with embedded NULs). A `FormatException` message could silently
  cut off mid-sentence. The native shim now also reports the exact byte
  length (`re2_error_length()`, and an `errLength` out-param on
  `re2_set_add()`), and the Dart side reads exactly that many bytes instead of
  scanning for a terminator. No public API change.

## 0.5.0

- `Re2Set` matches many patterns against one input in a single linear pass.
  Compile a list of patterns with `Re2Set.compile([...])` and `matches(input)`
  returns the set of indices that fired, scanning the input once no matter how
  many patterns there are. This is the rule-engine shape, a firewall, a log
  classifier, a router, and it is exactly where a backtracking engine is worst:
  N `RegExp`s mean N passes, each able to blow up, so the ReDoS exposure grows
  with the ruleset, while a `Re2Set` stays linear and pattern-count independent.
  Backed by RE2's own `RE2::Set`.
- `example/ruleset.dart` runs a small WAF-style set and shows a request tripping
  two rules at once.

## 0.4.0

- `Re2.escape(String)` turns an arbitrary string into a pattern that matches it
  literally, letting a search term or filename be interpolated into a larger
  pattern without its metacharacters being interpreted. Until now the only
  escaper was `dart:core`'s `RegExp.escape`, which meant an untrusted fragment
  pulled the whole pattern back onto the backtracking engine, the one thing this
  package exists to avoid. Backed by RE2's `QuoteMeta`.
- The `Re2` constructor takes an optional `maxBytes`, a cap on the memory the
  compiled pattern may use. A pattern from an untrusted source can be built to
  compile into a large program even though it matches in linear time; with
  `maxBytes` it is rejected at construction with a `FormatException` instead of
  allocated. Null keeps RE2's own default (about 8 MB). Backed by
  `RE2::Options::set_max_mem`.
- Together these close the untrusted-*pattern* half of the story; linear match
  time already covered untrusted *input*. Verified: `escape` round-trips every
  sample and its output is inert as a pattern, cross-checked against
  `RegExp.escape`; a pathological pattern under a small `maxBytes` throws.

## 0.3.5

- Correct the README's platform claim. It said "Flutter support arrives when
  build hooks land in stable Flutter", which is stale: build hooks are stable,
  and re2 works in a Flutter app today. Verified end to end: it resolves,
  compiles, and runs a match inside `flutter test`, and `flutter build macos`
  produces a working app that links the native library. The README now carries
  an honest support matrix, including that web is unsupported by design: a
  `dart:core` fallback there would silently drop the linear-time guarantee the
  package exists to provide.

## 0.3.4

- Widen the native-toolchain constraints so the package can be installed in a
  Flutter app at all. `hooks` 2.1.0 and `native_toolchain_c` 0.19.3 raised their
  `meta` floor to ^1.19.0, and Flutter's SDK pins `meta` to 1.17.0, so
  `flutter pub add` failed at version solving with "flutter from sdk is
  incompatible". Allowing `hooks >=2.0.2` and `native_toolchain_c >=0.19.2`
  lets the solver pick a version that works with the pinned `meta`, while a
  pure-Dart project still resolves to the newest. No API or behaviour change.

## 0.3.3

- Shorten the screenshot description. pub.dev accepts up to 200 characters but
  scores only those under 160. The previous release published cleanly and
  quietly gave up the documentation points it was meant to earn.

## 0.3.2

- Declare the diagram in `pubspec.yaml` so pub.dev renders it on the package
  page. It was already in the repository and the README, but pub.dev shows only
  what the `screenshots:` field points at, leaving the page to open with prose
  where the picture should have been.

## 0.3.1

- `example/redos.dart` runs the comparison the README asserts, on your machine,
  with both engines given the same pattern and the same input. On the classic
  `(a+)+$` a 29-character input takes `dart:core` 2.77 s against re2's 30 us,
  and every two further characters multiply the left side by about four.
- It also times `^(\w+\s?)*$`, which is the kind of pattern written to
  validate a name or a list of tags rather than a contrived one, and which is
  no safer: 31 characters take 5.15 s.
- `example/README.md` records something the usual advice gets wrong. Not every
  nested quantifier is exploitable: the widely copied email pattern stays fast
  on a long almost-matching address, because the literal dot between its loops
  fixes where each repetition ends. The danger is ambiguity, two loops that can
  claim the same characters, which is exactly what is hard to eyeball.

## 0.3.0

- `Re2` now implements `Pattern` and `Re2Match` implements `Match`, so a `Re2`
  drops straight into the `String` API in place of a `RegExp`: `String.split`,
  `String.replaceAll`, `String.replaceAllMapped`, `String.contains`,
  `String.startsWith`, `String.splitMapJoin` and the rest all accept it and run
  in RE2's guaranteed linear time. Results match `dart:core`'s `RegExp`
  exactly, including UTF-16 offsets outside the Basic Multilingual Plane. Adds
  `matchAsPrefix` to complete the `Pattern` contract. (`Re2Match` implements
  `Match` rather than `RegExpMatch`, whose `pattern` getter is typed as
  `RegExp`; `namedGroup` and `groupNames` remain available as methods.)

## 0.2.0

- Add `replaceAll` and `replaceFirst`, the linear-time counterparts to
  `String.replaceAll(RegExp(...), ...)`. Because RE2 cannot backtrack, running
  a substitution over untrusted input or with a user-supplied pattern cannot
  hang the isolate. The rewrite string can reference capture groups with
  `\1`..`\9`.

## 0.1.0

Initial release, vendoring RE2 (last revision before the Abseil
dependency).

- `Re2`: compile a pattern once, then `hasMatch`, `firstMatch`,
  `stringMatch`, and `allMatches`, with `caseSensitive`, `multiLine`,
  and `dotAll` flags.
- `Re2Match`: positional and named group access.
- Linear-time matching: catastrophic-backtracking patterns that hang
  `dart:core` `RegExp` stay linear here.
- Backreferences and lookaround throw `FormatException` at construction,
  since RE2 does not support them.
- Native code builds automatically via Dart build hooks (Dart 3.10+).
