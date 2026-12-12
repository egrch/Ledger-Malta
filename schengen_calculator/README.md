# Schengen 90/180 Calculator

A small command-line tool to track trips into the Schengen Area and check the
**90/180 day rule**: within any rolling 180-day period you may spend at most
90 days in the Schengen Area.

Written in Python 3 using only the standard library. No installation or
external dependencies required.

## Usage

All commands take an optional `--file PATH` (default `./trips.json`).

```bash
# Add trips (country, start YYYY-MM-DD, end YYYY-MM-DD)
python3 schengen.py add France 2026-01-15 2026-03-20
python3 schengen.py add Italy  2026-04-10 2026-06-15

# List stored trips
python3 schengen.py list

# Check compliance as of today, or a specific date
python3 schengen.py check
python3 schengen.py check --date 2026-08-31

# Check whether a planned trip would stay within the limit
python3 schengen.py plan 2026-09-01 2026-12-31

# Remove the trip at 1-based index 2
python3 schengen.py remove 2
```

The `--file` option must come before the subcommand, for example:

```bash
python3 schengen.py --file my_trips.json check --date 2026-08-31
```

## How it works

For a reference date `D`, the tool counts the distinct calendar days spent in
Schengen inside the window `[D - 179, D]` (180 days inclusive, counting both
the entry and exit days). It is compliant when that count is `<= 90`.

- Overlapping trips are merged, so a day is never counted twice.
- `check` reports days used, days remaining, and a per-trip breakdown.
- `plan` tests every day of a proposed stay against the rolling window and
  reports the first date on which the limit would be exceeded.

## Data format

`trips.json` is a JSON array:

```json
[
  { "country": "France", "startDate": "2026-01-15", "endDate": "2026-03-20" }
]
```

The loader also accepts `start`/`end` keys for compatibility.

## Notes

This is a planning aid, not legal advice. Border authorities apply the EU
rules and may count days differently; verify important travel plans against an
official calculator.
