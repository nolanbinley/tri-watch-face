# Ramp: a watch face for the Forerunner 970

Time, date, steps, heart rate, battery and weather, plus this week's swim,
ride and lifts against targets that ramp up week by week with deload weeks.

## Install

1. Download Garmin's free Connect IQ SDK Manager: https://developer.garmin.com/connect-iq/sdk/
   Sign in with your Garmin account, then download the latest SDK and, under Devices, the Forerunner 970.
2. Open this folder in Claude Code and say: "Build this and fix any compile errors."
   Or, on a Mac with Java installed, run `./build.sh` yourself.
3. Plug in the watch and copy `bin/Ramp.prg` to `Internal Storage/GARMIN/APPS`.
   A Mac needs a free file transfer app such as OpenMTP. Quit Garmin Express first.
4. Unplug. On the watch, hold UP, choose Watch Face, then Ramp.

Keep `developer_key.der`. Updates must be signed with the same key.

## Settings (on the watch)

Open the face's settings where you picked it. Choose a line, then choose a value.

| Setting | Starts at | What it does |
|---|---|---|
| Goals | Ramp plan | Ramp plan, or the same goals every week |
| This week is | Week 1 of 10 | Which plan week the current week is |
| Plan length | 10 weeks | 4 to 24 weeks |
| Deload | Every 4th week | Off, or every 3rd, 4th or 5th week |
| Deload size | 65% of the week before | 50% to 80% |
| Ride start, Ride peak | 40 mi, 100 mi | Miles or kilometers, following the watch |
| Swim start, Swim peak | 3,000 yd, 6,000 yd | In steps of 250 |
| Lifts a week | 3 | One fewer in a deload week |
| Swim units | Yards | Yards or meters |
| Ride data | Garmin weekly total | Or rides recorded on this watch only |

With the starting values, weekly ride targets run 40, 49, 57, 37, 66, 74, 83, 54, 91, 100.
After the last week the targets stay at the peak.

Choose "Same every week" under Goals for fixed targets with no plan. The list then shows only
Ride goal, Swim goal, Lifts a week, Swim units and Ride data.

## Where the numbers come from

- Steps, heart rate, battery, weather and ride distance are read fresh every time the
  watch redraws the face: every second for about ten seconds after you raise your wrist,
  and once a minute otherwise.
- When you reach the watch's daily step goal, the step count turns green. From 10,000 steps it is shortened, so 12,345 shows as 12.3k.
- Weather is what the watch has received from your phone. It shows "no weather yet" until then.
- Ride distance is Garmin's own weekly cycling total, which also counts rides recorded on a
  Garmin bike computer once Physio TrueUp is on (watch: System > Physio TrueUp).
- Swims, lifts, training time and sessions are added up from the workouts stored on this
  watch. They are read again when you return to the face after a workout, on a wrist raise
  if the last read is over two minutes old, and every ten minutes.
- A "lift" is any workout the watch files under training (strength, and also cardio or
  yoga) that lasts at least ten minutes.
- Weeks start on the day set as the first day of the week on your watch.

## Always-on mode

When the screen dims, the face shows only a thin time and the day, in a new position each
minute. That keeps the screen safe from burn-in and saves battery.

The fonts (Jost, Barlow Condensed) are free under the SIL Open Font License. See `licenses/`.
