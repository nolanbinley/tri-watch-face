# Ramp

Connect IQ watch face for the Garmin Forerunner 970 (`fr970`, 454 x 454 round AMOLED), in Monkey C.
The owner is not a developer: explain steps in plain English and do the build for him.

## Status
The code has never been compiled with Garmin's compiler. It was run through a Monkey C parser and a
drawing emulator with made-up data (ramp math, weekly totals, settings menu, every screen state,
always-on burn-in limits). Expect to fix small compile errors on the first build.

## Build
- Mac: `./build.sh` writes `bin/Ramp.prg`. It creates `developer_key.der` once; never replace or share it.
- Windows: the SDK path is in `%APPDATA%\Garmin\ConnectIQ\current-sdk.cfg`. Run the same `monkeyc` command as build.sh.
- Simulator: start `connectiq`, then `monkeydo bin/Ramp.prg fr970`. Check the face, the settings menu and
  always-on mode (with the simulator's burn-in tool) before copying to the watch.

## Layout
- `FaceView.mc` draws the face and always-on mode. Coordinates are for the 454 px screen.
- `Prefs.mc` on-watch settings (Menu2 list, each line opens a list of choices).
  `Prefs.MODE` switches between the ramp plan and fixed weekly goals. In fixed mode the ramp-only lines are
  hidden and `RIDE_PEAK` / `SWIM_PEAK` are shown as "Ride goal" / "Swim goal".
- `Plan.mc` the ramp: weekly targets, deload weeks, which plan week it is.
- `Week.mc` this week's totals from the workout history, and the ride total from a Garmin complication.
- `Today.mc` steps, heart rate, battery, weather. `Icons.mc` pictures drawn from shapes. `Draw.mc` fonts and text.
- Fonts are bitmap files whose digits and capitals sit exactly mid-line, so TEXT_JUSTIFY_VCENTER centers them.
  `tools/make_fonts.py` regenerates them. Each font holds only the characters it needs: add any new ones there.

## Building in a cloud session (no computer)
Not yet tried. What is known:
- Cloud sessions have Java. Garmin's hosts are not on the default network allowlist: the owner must add
  `*.garmin.com` to the environment's allowed domains (or choose Full access) before the SDK can download.
- The SDK and the fr970 device files can be fetched from the command line with the community tool
  `lindell/connect-iq-sdk-manager-cli`. It needs the owner's Garmin login in `GARMIN_USERNAME` and
  `GARMIN_PASSWORD`. Ask him to set those himself as environment variables on his cloud environment.
  Never ask for the password in chat and never write it to a file or commit it.
  Steps from that tool's README: `connect-iq-sdk-manager agreement accept` (if needed), `login`,
  `sdk set <version>`, add `connect-iq-sdk-manager sdk current-path --bin` to PATH,
  `device download --manifest=manifest.xml`, then build.
- Build both files: `monkeyc -f monkey.jungle -d fr970 -o bin/Ramp.prg -y developer_key.der -l 0 -r` for a USB copy,
  and `monkeyc -f monkey.jungle -e -o bin/Ramp.iq -y developer_key.der -l 0 -r` for a store upload.
- The developer key must stay the same for every build. Do not commit it to a public repo. In a private repo,
  ask the owner where he wants it kept before committing it.

## Getting it onto the watch
- Reliable: copy `Ramp.prg` to `GARMIN/APPS` over USB from a Mac or PC (an iPad cannot do this).
- Without a computer: upload `Ramp.iq` as a beta app at Garmin's developer dashboard, then open the app's
  link on the phone so it opens in the Connect IQ Store app. Developers report this is unreliable since
  Garmin removed installs from the website. Tell the owner plainly if it fails.

## Check on the real watch
1. Ride total: `Complications.COMPLICATION_TYPE_WEEKLY_BIKE_DISTANCE`. Confirm whether it resets on the
   week-start day or is a rolling 7 days. The plan assumes calendar weeks. If it is rolling, tell the owner
   and offer the "This watch only" setting or a different approach.
2. Lifts: counted as `Activity.SPORT_TRAINING` sessions of 10 minutes or more (`Week.MIN_LIFT`), because the
   workout history has no sub-sport. Confirm a Strength workout shows up with that type.
3. `UserProfile.getUserActivityHistory` is slow on the 970, about 10 ms a record (Garmin bug CIQQA-4279).
   `Week.step()` reads 25 records per refresh while awake and 60 on the once-a-minute refresh. Lower those
   two numbers in `FaceView.onUpdate` if the face stutters or the watchdog trips.
4. Some firmware gives workout start times counted from 1989. `Week.add()` corrects this.
5. Always-on mode: keep under 10% of pixels lit, and no pixel lit for more than 3 minutes.
6. `ComplicationSubscriber` permission must stay in the manifest for the ride total.

## Limits to keep
- `fillPolygon` takes at most 64 points.
- Watch faces cannot read Garmin Connect directly. Everything comes from what the watch holds.
