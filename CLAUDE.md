# Ramp

Connect IQ watch face for the Garmin Forerunner 970 (`fr970`, 454 x 454 round AMOLED), in Monkey C.
The owner is not a developer: explain steps in plain English and do the build for him.

## Status
Compiles with SDK 9.3.1 with no errors or warnings at `-l 0`, both as `.prg` and `.iq`, and needed no code fixes.
That check used a hand-written stand-in for the fr970 device files, so no installable build exists yet: it needs
Garmin's real device files. Not yet run in the simulator or on a watch. Before that it was only run through a
Monkey C parser and a drawing emulator with made-up data.
Stricter type checking (`-l 2`) reports errors in `Week.mc` (`saved[...]`) and many warnings. They come from the
code being untyped, not from known bugs. Keep `-l 0`.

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
Tried once: SDK install and compiling work. Garmin login and the device download are not yet tried.
- Allowed domains needed: `developer.garmin.com`, `sso.garmin.com`, `services.garmin.com`, `api.gcs.garmin.com`.
  They were added to the owner's Default environment.
- Install the community tool (Java and Go are already there):
  `go install github.com/lindell/connect-iq-sdk-manager-cli@latest`. The binary is named
  `connect-iq-sdk-manager-cli`, in `$(go env GOPATH)/bin`.
- `agreement view` prints a link and a hash; `agreement accept --agreement-hash=<hash>` accepts. This binds the
  owner to Garmin's agreement, so get his approval first.
- `sdk set 9.3.1` downloads the SDK without a login. `sdk current-path --bin` prints the folder holding `monkeyc`.
- The fr970 device files need a Garmin login: `login`, then `device download --manifest=manifest.xml`. Without them
  `monkeyc` says "Invalid device id specified: 'fr970'". `login` reads `GARMIN_USERNAME` and `GARMIN_PASSWORD`.
  Ask the owner to set those himself as environment variables on his cloud environment, start a new session, and
  delete them after the build (they are stored as plain text). Two-step verification may break this login.
  Never ask for the password in chat and never write it to a file or commit it.
- The machine is temporary: the SDK, device files and any new key are lost when the session ends.
- Build both files: `monkeyc -f monkey.jungle -d fr970 -o bin/Ramp.prg -y developer_key.der -l 0 -r` for a USB copy,
  and `monkeyc -f monkey.jungle -e -o bin/Ramp.iq -y developer_key.der -l 0 -r` for a store upload.
- The developer key must stay the same for every build. This repo is public, so never commit it. No real key
  exists yet: ask the owner whether he has one before creating it, then send it to him as a file to keep privately.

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
