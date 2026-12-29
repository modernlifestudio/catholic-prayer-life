# Novena catalogue

Prayer Life includes 34 novenas in addition to the original nine-day novena and Lent. Each uses the existing journey screen, progress storage and daily reminders. The Pray tab opens the catalogue, where novenas can be browsed by intention or by feast. Active catalogue novenas also appear in the Pray tab, and the most recently used journey appears on Today.

The suggested start is nine calendar days before the feast. Users can also begin at another time. Optional feast reminders are scheduled for 9:00 on the suggested start day. Novenas that begin on the same day share one notification, which opens the catalogue.

## Reminder identifiers

| Use | Identifiers |
| --- | --- |
| Original nine-day novena | 9900–9919 |
| Feast-start reminders | Unused identifiers in 9900–9919, then 13000–13099 |
| Lent | 9920–9959 |
| Test reminder | 9999 |
| Saintle | 12000–12099, reserved |
| Daily reminders for catalogue novenas | 13100–13199, shared |

The original novena receives its identifiers first, so its scheduling is unchanged. Feast-start reminders are off until the user enables them, and turning off all reminders disables them.

## Deep links

- `journeys/novena` and `journeys/lent`: existing journeys.
- `journeys/catalogue`: novena catalogue.
- `journeys/novena-<name>`: a catalogue novena, for example `journeys/novena-divine-mercy`.
