# Apple Watch face complications (1.2.3 build 23)

Tom's request: "Need to be able to add a widget to my watch face rather than opening an app on watch."

## What was added
- New target **PrayerLifeComplications** (watchOS WidgetKit app extension, watchOS 10.0+, Swift 5),
  embedded in **PrayerLifeWatch.app/PlugIns/** through the Watch target's *Embed Foundation Extensions* phase.
- Bundle ID: **com.modernlife.catholicPrayer.watchkitapp.complications** (prefixed by the Watch app ID, as Apple requires).
- Families: accessoryCircular (gold cross in a liturgical-colour ring), accessoryCorner (cross + curved feast/season),
  accessoryRectangular (feast or season and week / prayer for this hour / prayer of the day or today's Rosary mysteries),
  accessoryInline ("✝ Gaudete Sunday", "✝ Advent").
- Content is computed on the watch (ios/PrayerLifeComplications/LiturgicalDay.swift): Easter computus, Advent, Christmas to
  the Baptism of the Lord, Lent (Laetare, Holy Week), Paschal Triduum, Easter season to Pentecost, Ordinary Time weeks 1-34,
  about 33 major feasts (transfer rules for 8 Dec, St Joseph, the Annunciation, Advent/Lent Sundays). Five languages (en, es, fr, pt, it).
- Prayer for the hour: Morning Offering 05-12, Angelus (Regina Caeli in Eastertide) 12-15, Divine Mercy Chaplet 15-18,
  Evening Offering 18-22, Night Prayer 22-05. Timeline entries at each change for 48 h, refresh just after midnight.
- The Watch app reloads the complication timelines when it becomes active and whenever the iPhone sends new data.
- Tapping any complication opens the Watch app on Today (widgetURL prayerlifewatch://today + onOpenURL).

## CI: one new profile secret (required before the next build)
1. Apple Developer > Identifiers: register App ID **com.modernlife.catholicPrayer.watchkitapp.complications**
   (team S9T6GF59C6, no capabilities needed).
2. Profiles: App Store distribution profile for it with the existing Apple Distribution certificate, named exactly
   **GHA Prayer Life Watch Complications AppStore**.
3. GitHub repo secret **PROFILE_WATCH_WIDGET_B64** = base64 of that .mobileprovision.
4. Run *iOS release (App Store Connect)*. The workflow stops with a clear error if the secret is missing,
   and the export step prints "watch complications present".

## Optional: App Group (prayer of the day on the face)
Without it the complication is still complete (feast, season, prayer for the hour, Rosary mysteries).
To also show the phone's prayer of the day: create App Group **group.com.modernlife.catholicPrayer**, enable it on
com.modernlife.catholicPrayer.watchkitapp and ...watchkitapp.complications, regenerate both watch profiles, update
PROFILE_WATCH_B64 and PROFILE_WATCH_WIDGET_B64. ci/set_release_signing.rb detects the group in both installed profiles and
then signs PrayerLifeWatch and PrayerLifeComplications with their .entitlements files; otherwise it leaves them out.
