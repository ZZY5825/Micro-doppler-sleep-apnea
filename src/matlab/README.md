# MATLAB Signal Processing

These scripts convert raw FMCW radar I/Q captures into micro-Doppler spectrograms.

## Pipeline

1. Read the `.dat` radar capture and extract header parameters.
2. Reshape I/Q samples into fast-time and slow-time chirp matrices.
3. Apply FFT over fast time to obtain range profiles.
4. Apply MTI high-pass filtering to suppress static clutter.
5. Select the range bin containing the chest-wall return.
6. Apply STFT over slow time to generate Doppler-time spectrograms.
7. Export spectrogram images for classification.

## Scripts

- `generate_spectrogram.m`: main spectrogram generation script.
- `export_spectrogram_slice.m`: exports cropped/clean grayscale spectrogram PNG files.
- `corrected_doppler_spectrogram.m`: spectrogram script with corrected frequency and velocity scaling.
- `add_noise_spectrogram_demo.m`: adds AWGN for SNR robustness experiments.
- `compare_normal_spectrograms.m`: compares multiple normal-breathing spectrograms.
- `plot_snr_accuracy.m`: plots accuracy versus SNR.
- `plot_iq_phase.m`: plots I/Q phase variation over time.
- `analyze_iq_phase_fft.m`: performs FFT analysis on I/Q phase signals.

Run scripts from MATLAB. The paths are relative to the repository root and expect raw data under `data/raw/radar-captures/`.
