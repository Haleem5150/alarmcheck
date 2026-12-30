# AlarmCheck

A MATLAB tool that measures the characteristics of medical alarm signals
(audio and visual) and reports them against limits supplied by the user.
Built as a pre-compliance aid for work related to IEC 60601-1-8.

## Important limitations

- This tool **does not contain the normative limits** of IEC 60601-1-8.
  `limits.json` ships empty, and results read "NOT CONFIGURED" until
  someone fills it in from a licensed copy of the standard.
- It **does not certify compliance**. It measures signal characteristics
  from recordings and compares them with whatever limits are configured.
- Sound pressure level is not measured. It depends on calibrated
  equipment and test setup.
- Colour is classified by rough hue bins, not by the chromaticity
  definitions in the standard.
- The audio "f0" is the dominant spectral peak, reported as
  *Dominant frequency*. For multi-tone or inharmonic sounds it is not a
  true fundamental.

## What it measures

| Signal | Measured |
|---|---|
| Audio | pulses per burst, pulse duration, dominant frequency |
| Light | flash rate, duty cycle, colour class |
| Mapping | whether burst patterns and flash behaviour differ across priorities; colour vs. configured expectation |

## Folder layout

```
src/       analysis functions, report generator, app
tests/     synthetic signal generators and tests
data/      recordings and light traces (not tracked)
reports/   generated HTML reports (not tracked)
limits.json  limits template (empty)
```

## How to run

1. Open the MATLAB project and run `startup` (or add `src` and `tests`
   to the project path).
2. Run `testAll`. It should print "All tests passed".
3. Run `makeTestFiles` to create synthetic recordings in `data/`.
4. Run `alarmcheckApp`, load an audio file and an RGB light trace
   (CSV, columns R G B) for each priority, and click Run analysis.
5. Export the report as HTML.

## Limits file

All limits live in `limits.json`. A value of `null` means "not
configured". A single number means an exact match, and `[min, max]`
means a range. The `_status` field is printed at the top of every
report. Set `requireDistinct` to `true` or `false` to enable the
distinctness checks.

## Validation so far

| Test | Setup | Result |
|---|---|---|
| Synthetic signals, 3 priorities | known pulse counts, frequencies, flash rates, 30 dB SNR | all parameters recovered (`testAll`) |
| Mapping checks | distinct / identical / empty-limits cases | pass, fail, not configured as intended |
| Real clip (downloaded) | beep_alarm.wav, 10 beeps, min burst gap 0.5 s | 10 pulses detected, 1 burst; dominant peak 266.5 Hz confirmed by spectrum; sound is multi-tone |
| Loopback recordings | [to do: synthetic tones replayed and recorded at about 1 m] | [results] |

### Known behaviour

- Pulse detection uses a fixed amplitude threshold (20% of peak), so
  strong noise or reverberation can merge or split pulses.
- Bursts are separated by a user-set minimum gap, which must suit each
  device.
- [add anything you find in further testing]

## Requirements

MATLAB R2026a (developed on it). No toolboxes are required for the
analysis functions. The app uses MATLAB's UI components.