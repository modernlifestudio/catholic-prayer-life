# Saintle

Saintle is a free daily puzzle. Everyone receives the same saint for a given UTC day. The puzzle changes at 00:00 UTC. Clues are revealed in this order: century, region, patronage, symbol, feast month, and a fact about the saint's life. Solving the puzzle with fewer clues gives a higher score.

The puzzle cycles through a shuffled order of the saints in assets/data/saintle.json. Each saint appears once per cycle.

## Reminder notification IDs

| Purpose | Notification IDs |
| --- | --- |
| Existing morning, prayer, feast and other reminders | Below 9900 |
| Journeys, including novenas and Lent | 9900–9998 |
| Test reminder | 9999 |
| Saintle | 12000–12099 reserved |

Saintle reminders are off by default. When enabled, the existing rolling reminder planner schedules at most 15 reminders, using IDs 12000–12014. It respects quiet hours, pausing, the daily notification limits and turning all reminders off. Completing a puzzle removes further reminders for that UTC day. The notification opens open:saintle.

## Game Center

The daily recurring Game Center leaderboard ID is saintle_daily.
