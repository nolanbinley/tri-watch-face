# Ramp

Connect IQ watch face for the Garmin Forerunner 970 (`fr970`, 454 x 454 round AMOLED), in Monkey C.
The owner is not a developer: explain steps in plain English and do the build for him.

## Status
Built with SDK 9.3.1 against Garmin's real fr970 device files, no errors or warnings at `-l 0`, as `.prg` and `.iq`.
It runs on the owner's watch (installed 2026-12-29, then updated once with the larger layout).
In Garmin's simulator the face, the settings menu and always-on mode work. The 24-hour burn-in test passed
(peak 0.92% lit) on the first layout and was not re-run after the larger layout, which only enlarged the day label.
Not yet checked: real workout totals. See "Check on the real watch".
Stricter type checking (`-l 2`) reports errors in `Week.mc` (`saved[...]`) and many warnings. They come from the
code being untyped, not from known bugs. Keep `-l 0`.

## Build
- Mac: `./build.sh` writes `bin/Ramp.prg`. It makes a new `developer_key.der` if none is there, so put the
  owner's key in the project folder first. Never replace or share it.
- Windows: the SDK path is in `%APPDATA%\Garmin\ConnectIQ\current-sdk.cfg`. Run the same `monkeyc` command as build.sh.
- Simulator: start `connectiq` (`simulator` on Linux), then `monkeydo bin/Ramp.prg fr970`. Check the face, the settings menu and
  always-on mode (with the simulator's burn-in tool) before copying to the watch.

## Layout
- `FaceView.mc` draws the face and always-on mode. Coordinates are for the 454 px screen.
  Steps and heart rate sit to the right of the time, and the pair is centered together. The widest case is a
  five-character time with "12.3k" steps: keep that inside the round screen when changing sizes.
- `Prefs.mc` on-watch settings (Menu2 list, each line opens a list of choices).
  `Prefs.MODE` switches between the ramp plan and fixed weekly goals. In fixed mode the ramp-only lines are
  hidden and `RIDE_PEAK` / `SWIM_PEAK` are shown as "Ride goal" / "Swim goal".
- `Plan.mc` the ramp: weekly targets, deload weeks, which plan week it is.
- `Week.mc` this week's totals from the workout history, and the ride total from a Garmin complication.
- `Today.mc` steps, heart rate, battery, weather. `Draw.mc` fonts and text.
- `Icons.mc` pictures drawn from shapes. Each takes a size as its last argument (1 is about 24 px wide).
- Fonts are bitmap files whose digits and capitals sit exactly mid-line, so TEXT_JUSTIFY_VCENTER centers them.
  `tools/make_fonts.py` regenerates them. Each font holds only the characters it needs: add any new ones there.
  Sizes: F40 row numbers and weather, F32 date, steps, heart rate and targets, F26 battery and "THIS WEEK".
  Regenerating also rewrites `time.png` and `timethin.png` with tiny differences: restore those two with git.

## Building in a cloud session (no computer)
All of this worked on 2026-12-29. The machine is temporary: the SDK, device files and login are lost when the
session ends, so every session repeats these steps.
- Allowed domains, already on the owner's Default environment: `developer.garmin.com`, `sso.garmin.com`,
  `services.garmin.com`, `api.gcs.garmin.com`.
- Install the community tool (Java and Go are already there):
  `go install github.com/lindell/connect-iq-sdk-manager-cli@latest`. The binary is named
  `connect-iq-sdk-manager-cli`, in `$(go env GOPATH)/bin`.
- `agreement view` prints a link and a hash; `agreement accept --agreement-hash=<hash>` accepts. This binds the
  owner to Garmin's agreement. Auto mode blocks the command and shows the owner a permission prompt: that prompt
  is his approval. Nothing else works until it is accepted, including `login`.
- `sdk set 9.3.1` downloads the SDK without a login. `sdk current-path --bin` prints the folder holding `monkeyc`.
- The fr970 device files need a Garmin login. Without them `monkeyc` says "Invalid device id specified: 'fr970'".
  The owner sets `GARMIN_USERNAME` and `GARMIN_PASSWORD` himself as environment variables on his cloud
  environment, starts a new session, and deletes them after the build (they are stored as plain text).
  Never ask for the password in chat and never write it to a file or commit it.
- The owner's account has two-step verification: Garmin emails a 6-digit code at each sign-in. The tool's own
  `login` cannot enter it and fails with "could not login: unknown reason for login failure". Do not run it.
  Use `tools/garmin_login` instead, and make each attempt count, because repeated failures can lock the account:
  1. Build and start `main.go` in the background in an empty private folder. It prints WAITING once Garmin
     shows its "Enter security code" page (saved as `2.html`).
  2. Only then ask the owner for the code from the email Garmin just sent. A code from an earlier attempt does
     not work. A one-time code is fine in chat; the password never is.
  3. Write `req.json` in that folder: `{"URL": <contents of 2.html.url>, "Referer": <the same>, "Form": {...}}`.
     The form is every named input of the page's form (`embed`, `_csrf`, `fromPage`) plus `mfa-code`.
  4. When it prints DONE, `3.html` holds a one-time ticket. Build and run `ticket/main.go` as its comment says.
     It prints "logged in".
  5. `device download --manifest=manifest.xml --include-fonts`. Then delete `token.json` under
     `~/.Garmin/ConnectIQ` and the saved pages.
- Developer key: the owner has `developer_key.der` (made 2026-12-29, sent to him as a file). Every build must
  use that same key, or the watch and Garmin's store treat it as a different app. Ask him to attach it, put it
  in the project folder, and never commit it: this repo is public and `.gitignore` covers it. Never make a new one.
- Build both files: `monkeyc -f monkey.jungle -d fr970 -o bin/Ramp.prg -y developer_key.der -l 0 -r` for a USB copy,
  and `monkeyc -f monkey.jungle -e -o bin/Ramp.iq -y developer_key.der -l 0 -r` for the store upload.
  Send the owner the files; `bin/` is not committed.

## Simulator in a cloud session
- `apt-get install -y libwebkit2gtk-4.1-0 libsecret-1-0 xdotool imagemagick`, start `Xvfb :77 -screen 0 1000x1100x24`,
  then with `DISPLAY=:77` run `simulator` and `monkeydo <full path to .prg> fr970`. Screenshot with
  `import -window root`. The watch screen's center is at about (382, 443) in the window.
- Download the device with `--include-fonts`. Without Garmin's fonts the simulator closes when a menu opens.
- Settings menu: Settings > Trigger App Settings, the last item (open the menu, press Up, then click it).
- Burn-in: Ctrl+N opens the heat map window. "Toggle Power Mode" switches to always-on, "Start" runs 24 hours
  in about 80 seconds.
- The simulator has no workouts. For a picture with numbers, copy the project to a scratch folder, replace the
  values in `drawFace` with fixed ones, and build that copy. Never build fake numbers into `bin/`.

## Getting it onto the watch
- The owner has only an iPad, and this works from it (done twice on 2026-12-29): sign in at
  `https://apps.garmin.com/developer/upload` with the watch's Garmin account, upload `Ramp.iq` and tick
  "Beta App" (otherwise it is submitted for public release). The app is visible only to his account. Install it
  through the Connect IQ Store app, then sync. For an update, upload the new `Ramp.iq` as a new version of the
  same beta app.
- If a store link opens a web page instead of the app, developers report that the form
  `https://apps.garmin.com/en-US/apps/<app id>` works.
- With a Mac or PC: copy `Ramp.prg` to `GARMIN/APPS` over USB. Remove the beta copy first, since both have the
  same app id.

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
