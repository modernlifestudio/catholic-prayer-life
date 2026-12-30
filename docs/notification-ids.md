# Notification identifiers

Reminder identifiers are defined in `lib/data/reminder_plan.dart` (`ReminderIds`). All reminders are local notifications.

| Purpose | Notification IDs |
| --- | --- |
| Morning | 1000–1099 |
| Legacy one-off reminders | 2000–2099 |
| One-off reminders | 2100–2199 |
| Evening | 3000–3099 |
| Feasts | 4000–4099 |
| Novenas | 5000–5099 |
| Midday | 6000–6099 |
| Meals | 7000–7099 |
| General intention reminder | 8000–8099 |
| Gentle reminders | 8500–8599 |
| Personal spiritual dates | 8800–8899 |
| Trial | 8900–8999 |
| Daily prayer | 9000–9099 |
| Scripture | 9100–9199 |
| Saint | 9200–9299 |
| Guided programmes | 9300–9399 |
| Sunday | 9400–9499 |
| Advent | 9500–9549 |
| Lent (earlier seasonal reminder) | 9550–9599 |
| Easter | 9600–9649 |
| Devotional | 9650–9699 |
| Individual intention reminders (Prayer Life Complete) | 9700–9799 |
| Return reminders | 9800–9899 |
| Original nine-day novena and first feast-start reminders | 9900–9919 |
| Lent journey | 9920–9959 |
| Other journeys | 9960–9998 |
| Test reminder | 9999 |
| Saintle | 12000–12099 |
| Additional feast-start reminders | 13000–13099 |
| Daily reminders for catalogue novenas | 13100–13199 |
| Nightly Examen bedtime reminder (1.5.0) | **14000–14099** |
| Learn prayers by heart practice reminder (1.6.0) | 15000–15099 |
| Custom prayer routine reminders (1.6.0) | 16000–16099 |
| Lent Friday abstinence and Stations of the Cross reminders (1.7.1) | 18000–18099 |

The bedtime reminder is off until the user turns it on in Pray → Nightly Examen. The fourteen-day rolling planner uses 14000–14014. Finishing the Examen removes that day's bedtime reminder. Tapping the notification opens `open:examen`. The master reminder switch, pauses and the existing notification limits still apply. Because the user chooses this bedtime specifically, quiet hours do not move or skip it.

Individual intention reminders stop when the intention is answered or deleted, and when Prayer Life Complete access ends. The saved choice is kept if access ends, so the reminder returns if access is restored.

The practice reminder for Pray → Learn prayers by heart is off until the user turns it on. The rolling planner uses 15000–15014. Practising removes that day's reminder. Tapping the notification opens `open:learn-by-heart`. The master switch, pauses, quiet hours and notification limits apply.

Each custom prayer routine can have an optional reminder, off until the user turns it on. These reminders require Prayer Life Complete and use 16000–16099 within the existing notification limits, quiet hours, master switch and pauses. Finishing a routine removes that day's reminder for it. Tapping the notification opens `open:my-routines/<id>`. The lock screen shows a generic message rather than the routine's name.

The Lent Friday reminders are off until the user turns them on in Settings. On the Fridays of Lent they remind the user at 08:00 about abstinence and at 15:00 about the Stations of the Cross. The abstinence reminder is skipped on a solemnity. Tapping either notification opens open:journeys/lent. The master switch, pauses, quiet hours and notification limits apply.
