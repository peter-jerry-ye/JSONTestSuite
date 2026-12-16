# JSON Parsing Test Suite
A comprehensive test suite for RFC 8259 compliant JSON parsers

This repository was created as an appendix to the article [Parsing JSON is a Minefield 💣](http://seriot.ch/parsing_json.php).

**/parsers/**

This directory contains several parsers and tiny wrappers to turn the parsers into JSON validators, by returning a specific value.

- `0` the parser did accept the content
- `1` the parser did reject the content
- `>1` the process did crash
- `timeout` happens after 5 seconds

**/test\_parsing/**

The name of these files tell if their contents should be accepted or rejected.

- `y_` content must be accepted by parsers
- `n_` content must be rejected by parsers
- `i_` parsers are free to accept or reject content

**/test\_transform/**

These files contain weird structures and characters that parsers may understand differently, eg:

- huge numbers
- dictionaries with similar keys
- NULL characters
- escaped invalid strings

These files were used to produce `results/transform.html`.

## MoonBit comparison

From the repository root, run just the two MoonBit adapters, without
running unrelated parsers or rewriting the historical `results/` reports:

```sh
moon run run_moonbit.mbtx js
moon run run_moonbit.mbtx native wasm wasm-gc
moon run run_moonbit.mbtx llvm  # optional: experimental nightly backend
```

The runner defaults to JS (Node.js). Wasm targets use `moonrun`. Each
release build has a 120-second limit; each file runs in a separate process
with a five-second limit. A crash, timeout or unexpected `y_`/`n_` outcome
fails the run. `i_` outcomes are reported but not scored. Both adapters take
one path, return 2 on usage or read errors, and use lossy UTF-8 decoding
without stripping a BOM, matching the original Node input policy. This is
not a test of strict UTF-8 validation.

**What is compared:** `MoonBit Core` invokes the toolchain's JSON parser
with default options. `MoonBit` is now a [recognition-only grammar port](parsers/test_moonbit_JSON/grammar.mbt),
not a build of the historical package. The original Mooncakes modules
`peter-jerry-ye/json@0.3.1` and `peter-jerry-ye/parser-combinator@0.8.1`
(both Apache-2.0) use legacy manifests; even `json@0.4.0` cannot be
loaded by this toolchain. The independent implementation follows their
grammar, including full consumption, four-hex-digit escapes without
surrogate pairing, and the distinction between `[]` and `[ ]` (likewise
`{}` and `{ }`). It skips value construction and numeric conversion and
limits nesting to 128 containers to fit the debug Wasm stack. Do not
interpret these counts as measurements of the historical binaries.

**2026-12-16 baseline:** moon 0.1.20261214, moonc
v1.0.0-rc2+763180d26-nightly, Node v26.5.0. Each of the five targets above
gave these counts on the 318 `test_parsing/` files at `1663400`:

| Adapter | y accept/reject | n accept/reject | i accept/reject | Crashes | Timeouts |
| --- | ---: | ---: | ---: | ---: | ---: |
| MoonBit (grammar port) | 95/0 | 0/188 | 30/5 | 0 | 0 |
| MoonBit Core | 95/0 | 0/188 | 21/14 | 0 | 0 |

For adapter unit tests, run `moon test --target all --deny-warn` inside
each of `parsers/test_moonbit_JSON` and `parsers/test_moonbit_core`.
The existing `moonbit.json` filter selects the JS builds in the general
runner below, which **does** overwrite results.

**/run_tests.py**

Run all parsers with all files:

    $ python3 run_tests.py

Run all parsers with a specific file:

    $ python3 run_tests.py file.json

Run specific parsers with all files:

    $ echo '["Python 2.7.10", "Python 3.5.2"]' > python_only.json
    $ python3 run_tests.py --filter=python_only.json

The script writes logs in `results/logs.txt`.

The script then reads `logs.txt` and generates `results/parsing.html`.

**/results/**

<img src="results/pruned_results.png" alt="JSON Parsing Tests" />
