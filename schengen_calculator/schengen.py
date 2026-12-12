#!/usr/bin/env python3
"""Schengen 90/180 day rule calculator (CLI, standard library only).

The Schengen rule: in any rolling 180-day period you may spend at most
90 days inside the Schengen Area. Equivalently, a travel date is compliant
if the number of Schengen days in the 180-day window ending on that date is
<= 90. Days are counted once even when trips overlap.

Trips are stored in a JSON file (default ./trips.json) as a list of objects:

    [{"country": "France", "startDate": "2026-01-15", "endDate": "2026-01-29"}]

Commands
    add COUNTRY START END     Add a trip (dates as YYYY-MM-DD)
    list                      List stored trips
    remove INDEX              Remove the trip at 1-based INDEX
    check [--date DATE]       Check compliance as of DATE (default: today)
    plan START END            Check whether a planned trip is allowed

Examples
    python3 schengen.py add France 2026-01-15 2026-01-29
    python3 schengen.py check
    python3 schengen.py check --date 2026-06-01
    python3 schengen.py plan 2026-06-01 2026-06-20
"""

from __future__ import annotations

import argparse
import json
import sys
from datetime import date, timedelta
from pathlib import Path

WINDOW_DAYS = 180
MAX_SCHENGEN_DAYS = 90
DEFAULT_FILE = "trips.json"


# ---------------------------------------------------------------------------
# Data handling
# ---------------------------------------------------------------------------

def parse_date(value: str) -> date:
    try:
        return date.fromisoformat(value)
    except ValueError:
        raise argparse.ArgumentTypeError(
            f"invalid date {value!r}; expected YYYY-MM-DD"
        )


def load_trips(path: Path) -> list[dict]:
    """Load trips from JSON, normalising field names to start/end dates."""
    if not path.exists():
        return []
    raw = path.read_text(encoding="utf-8").strip()
    if not raw:
        return []
    try:
        data = json.loads(raw)
    except json.JSONDecodeError as exc:
        sys.exit(f"error: {path} is not valid JSON: {exc}")
    if not isinstance(data, list):
        sys.exit(f"error: {path} must contain a JSON array of trips")

    trips: list[dict] = []
    for i, item in enumerate(data, start=1):
        try:
            country = str(item["country"])
            start = parse_date(str(item.get("startDate", item.get("start"))))
            end = parse_date(str(item.get("endDate", item.get("end"))))
        except (KeyError, TypeError, argparse.ArgumentTypeError) as exc:
            sys.exit(f"error: trip #{i} in {path} is invalid: {exc}")
        if end < start:
            sys.exit(f"error: trip #{i} in {path} ends before it starts")
        trips.append({"country": country, "start": start, "end": end})
    return trips


def save_trips(path: Path, trips: list[dict]) -> None:
    payload = [
        {
            "country": t["country"],
            "startDate": t["start"].isoformat(),
            "endDate": t["end"].isoformat(),
        }
        for t in trips
    ]
    path.write_text(json.dumps(payload, indent=2) + "\n", encoding="utf-8")


# ---------------------------------------------------------------------------
# Core calculation
# ---------------------------------------------------------------------------

def used_schengen_days(trips: list[dict], reference: date, extra: dict | None = None) -> int:
    """Count distinct Schengen days in the 180-day window ending at reference.

    Overlapping trips are merged so a day is never counted twice.
    """
    window_start = reference - timedelta(days=WINDOW_DAYS - 1)

    intervals: list[tuple[date, date]] = []
    candidates = list(trips) + ([extra] if extra else [])
    for trip in candidates:
        start = max(trip["start"], window_start)
        end = min(trip["end"], reference)
        if start <= end:
            intervals.append((start, end))

    if not intervals:
        return 0

    intervals.sort()
    total = 0
    cur_start, cur_end = intervals[0]
    for start, end in intervals[1:]:
        if start <= cur_end + timedelta(days=1):
            cur_end = max(cur_end, end)
        else:
            total += (cur_end - cur_start).days + 1
            cur_start, cur_end = start, end
    total += (cur_end - cur_start).days + 1
    return total


def check_date(trips: list[dict], reference: date) -> dict:
    used = used_schengen_days(trips, reference)
    window_start = reference - timedelta(days=WINDOW_DAYS - 1)
    return {
        "reference": reference,
        "window_start": window_start,
        "used": used,
        "remaining": MAX_SCHENGEN_DAYS - used,
        "compliant": used <= MAX_SCHENGEN_DAYS,
    }


def plan_trip(trips: list[dict], start: date, end: date) -> dict:
    """Check a planned stay day by day against the rolling window."""
    planned = {"country": "", "start": start, "end": end}
    worst = 0
    first_violation: date | None = None
    day = start
    while day <= end:
        used = used_schengen_days(trips, day, extra=planned)
        worst = max(worst, used)
        if used > MAX_SCHENGEN_DAYS and first_violation is None:
            first_violation = day
        day += timedelta(days=1)

    used_at_end = used_schengen_days(trips, end, extra=planned)
    return {
        "start": start,
        "end": end,
        "worst_used": worst,
        "used_at_end": used_at_end,
        "remaining_after": MAX_SCHENGEN_DAYS - used_at_end,
        "compliant": first_violation is None,
        "first_violation": first_violation,
    }


# ---------------------------------------------------------------------------
# Output helpers
# ---------------------------------------------------------------------------

def fmt(d: date) -> str:
    return d.isoformat()


def print_trips(trips: list[dict]) -> None:
    if not trips:
        print("No trips stored.")
        return
    for i, t in enumerate(trips, start=1):
        nights = (t["end"] - t["start"]).days
        print(
            f"{i:>2}. {t['country']:<20} {fmt(t['start'])} -> {fmt(t['end'])}"
            f"  ({nights + 1} days)"
        )


def cmd_add(args) -> None:
    path = Path(args.file)
    trips = load_trips(path)
    if args.end < args.start:
        sys.exit("error: end date is before start date")
    trips.append({"country": args.country, "start": args.start, "end": args.end})
    save_trips(path, trips)
    print(f"Added {args.country}: {fmt(args.start)} -> {fmt(args.end)}")
    print(f"Saved {len(trips)} trip(s) to {path}")


def cmd_list(args) -> None:
    print_trips(load_trips(Path(args.file)))


def cmd_remove(args) -> None:
    path = Path(args.file)
    trips = load_trips(path)
    if not trips:
        sys.exit("error: no trips stored")
    if not 1 <= args.index <= len(trips):
        sys.exit(f"error: index must be between 1 and {len(trips)}")
    removed = trips.pop(args.index - 1)
    save_trips(path, trips)
    print(f"Removed {removed['country']}: {fmt(removed['start'])} -> {fmt(removed['end'])}")


def cmd_check(args) -> None:
    trips = load_trips(Path(args.file))
    reference = args.date or date.today()
    result = check_date(trips, reference)

    print("Schengen 90/180 compliance")
    print(f"  Reference date : {fmt(result['reference'])}")
    print(f"  180-day window : {fmt(result['window_start'])} .. {fmt(result['reference'])}")
    print(f"  Schengen days  : {result['used']} / {MAX_SCHENGEN_DAYS}")
    if result["compliant"]:
        print(f"  Status         : COMPLIANT ({result['remaining']} day(s) remaining)")
    else:
        over = -result["remaining"]
        print(f"  Status         : NOT COMPLIANT (over by {over} day(s))")

    if trips:
        print("\nTrips in window:")
        window_start = result["window_start"]
        for t in trips:
            start = max(t["start"], window_start)
            end = min(t["end"], reference)
            days = max(0, (end - start).days + 1) if start <= end else 0
            print(f"  {t['country']:<20} {days:>3} day(s)")
    else:
        print("\nNo trips stored; nothing counts against the limit.")


def cmd_plan(args) -> None:
    trips = load_trips(Path(args.file))
    if args.end < args.start:
        sys.exit("error: end date is before start date")
    result = plan_trip(trips, args.start, args.end)
    days = (result["end"] - result["start"]).days + 1

    print("Planned trip compliance")
    print(f"  Trip          : {fmt(result['start'])} -> {fmt(result['end'])} ({days} days)")
    print(f"  Peak used     : {result['worst_used']} / {MAX_SCHENGEN_DAYS} Schengen days")
    if result["compliant"]:
        print(
            f"  Status        : COMPLIANT "
            f"({result['remaining_after']} day(s) left on {fmt(result['end'])})"
        )
    else:
        print(
            f"  Status        : NOT COMPLIANT "
            f"(would exceed the limit on {fmt(result['first_violation'])})"
        )


# ---------------------------------------------------------------------------
# Entry point
# ---------------------------------------------------------------------------

def build_parser() -> argparse.ArgumentParser:
    parser = argparse.ArgumentParser(
        prog="schengen.py",
        description="Track Schengen travel and check the 90/180 day rule.",
    )
    parser.add_argument(
        "--file", default=DEFAULT_FILE, help=f"trip data file (default: {DEFAULT_FILE})"
    )
    sub = parser.add_subparsers(dest="command", required=True)

    add = sub.add_parser("add", help="add a trip")
    add.add_argument("country")
    add.add_argument("start", type=parse_date, metavar="START")
    add.add_argument("end", type=parse_date, metavar="END")
    add.set_defaults(func=cmd_add)

    lst = sub.add_parser("list", help="list stored trips")
    lst.set_defaults(func=cmd_list)

    rm = sub.add_parser("remove", help="remove a trip by 1-based index")
    rm.add_argument("index", type=int)
    rm.set_defaults(func=cmd_remove)

    chk = sub.add_parser("check", help="check compliance as of a date")
    chk.add_argument("--date", type=parse_date, default=None)
    chk.set_defaults(func=cmd_check)

    plan = sub.add_parser("plan", help="check a planned trip")
    plan.add_argument("start", type=parse_date, metavar="START")
    plan.add_argument("end", type=parse_date, metavar="END")
    plan.set_defaults(func=cmd_plan)

    return parser


def main(argv: list[str] | None = None) -> None:
    parser = build_parser()
    args = parser.parse_args(argv)
    args.func(args)


if __name__ == "__main__":
    main()
