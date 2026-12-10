# Contributing

Bug reports and ideas are welcome: open an issue with what you did, what you expected, what happened, and the output of `northling diag` (skim it for personal data before pasting).

Pull requests:

1. Keep changes small and focused; explain the user-visible effect in the description.
2. Run `bash tests/run-mock-tests.sh` before sending.
3. QML changes: check them in a real session if you can (`northling shell log` shows errors).
4. Strings that users see go through `Tr.tr(...)` in upstream parts of the shell; north.OS-specific modules currently use Russian literals.
5. Licences: `shell/` is GPL-3.0, the rest MIT. Credit upstream authors when porting ideas.
