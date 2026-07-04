# Data

This folder separates original radar captures from processed model inputs.

## `raw/`

Large files captured from the radar or saved during experiments are published as:

- `raw/micro-doppler-raw-data.zip`: compressed archive containing the main `.dat` FMCW radar recordings, `.npy` arrays, ZIP archives, MATLAB `.fig` files, and early test captures.

The unpacked `raw/radar-captures/` and `raw/test-captures/` folders are kept locally for MATLAB experiments but ignored by Git. The ZIP archive should be handled with Git LFS before pushing to GitHub.

## `processed/spectrograms/`

PNG spectrograms generated from the raw radar captures and arranged for classification:

- `training/normal_breathing/`
- `training/simulated_apnea/`
- `test/normal_breathing/`
- `test/simulated_apnea/`

The spectrograms are the main image inputs for the classification experiments.
