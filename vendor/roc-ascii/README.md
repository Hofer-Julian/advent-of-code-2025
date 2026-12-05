# roc-ascii (vendored)

ASCII string (`Ascii`) and character (`Char`) types for Roc.

- Source: https://github.com/hasnep/roc-ascii
- Commit: `2fdf57faf64285d38a74468ada61f2fc398b33d6` (files from `src/`)
- Licence: Universal Permissive License 1.0, see `LICENCE`

## Local changes

- `Ascii.roc`: `import Char exposing [Char]` → `import Char`.
  Roc 0.1.0 rejects the redundant `exposing` clause.

## Usage

Declare it as a path dependency in the app header:

```roc
app [main!] {
	ascii: "../vendor/roc-ascii/main.roc",
}

import ascii.Ascii
import ascii.Char
```
