# Data Exchange Formats for RMU

[![Validate](https://github.com/nashidau/RMU-Interchange/actions/workflows/validate.yml/badge.svg)](https://github.com/nashidau/RMU-Interchange/actions/workflows/validate.yml)

This repo shows examples of data for interchange of data between software for Rolemaster Unified.

This is all unoffical; although many of the tools may be official

## Supported Software

Creatures
- Roll20


## Validating a file

`validate/rmu-validate.lua` checks a single file against these formats:

```sh
lua validate/rmu-validate.lua <type> <file>
```

`type` is one of `creature`, `culture`, `profession`, `race` or `spelllist`
(run with `--help`, or no arguments, to list them).
The file is JSON (or a Lua file returning a table). Any problems are printed
as warnings. The exit status is 0 if the file is clean and 1 otherwise, so it
can be used in scripts and CI:

```sh
$ lua validate/rmu-validate.lua race example/race/laan.json
example/race/laan.json: race 'Laan' is clean
```

It can be run from any directory. Tested with Lua 5.5.

To check every file in `example/` (this is what CI runs on each push):

```sh
sh validate/validate-examples.sh
```
