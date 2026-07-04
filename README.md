# Micro-Doppler Signature of Sleep Apnea Classification

Third-year individual project at UCL EEE investigating whether a 24 GHz FMCW radar can distinguish normal breathing from simulated obstructive sleep apnea using micro-Doppler spectrograms.

**Author:** Zheyang Zheng  
**Supervisor:** Dr Matt Ritchie  
**Department:** Electronic & Electrical Engineering, UCL

![Normal breathing spectrogram](assets/figures/breathnormALL.png)

## Project Overview

Obstructive sleep apnea is usually assessed with contact sensors or overnight polysomnography. This project explores a non-contact alternative: using a K-band FMCW radar to capture subtle chest-wall motion, convert the raw I/Q radar returns into time-frequency spectrograms, and classify the resulting micro-Doppler signatures.

The core idea is that normal breathing tends to produce a smoother, narrower Doppler pattern around 0 Hz, while simulated apnea produces broader, more irregular Doppler bursts caused by stronger respiratory effort against an obstruction.

## Workflow

```mermaid
flowchart LR
    A["24 GHz FMCW radar"] --> B["Raw I/Q .dat capture"]
    B --> C["Reshape into chirps"]
    C --> D["Range FFT"]
    D --> E["MTI high-pass filtering"]
    E --> F["Select thorax range bin"]
    F --> G["STFT over slow time"]
    G --> H["Micro-Doppler spectrogram"]
    H --> I["Classifier: MobileNetV2 / SVM / ResNet / ViT"]
```

## Experiment

- Radar: Ancortek SDR-KIT 2400 series FMCW radar.
- Center frequency: 24 GHz.
- Sweep time: 1 ms.
- Fast-time samples per sweep: 128.
- Bandwidth: 750 MHz.
- Participant distance: approximately 30-50 cm from the radar.
- Recording length: 10 seconds per trial.
- Conditions: normal breathing, simulated apnea, pendulum verification, and still-background baseline.

## Signal Processing

The MATLAB pipeline reads raw radar `.dat` files, extracts FMCW parameters from the file header, reshapes interleaved I/Q samples into fast-time and slow-time dimensions, performs a range FFT, suppresses stationary clutter with MTI filtering, selects the range bin containing the subject's chest, and applies STFT to generate Doppler-time spectrograms.

Key scripts are in [`src/matlab`](src/matlab/):

- `generate_spectrogram.m`: end-to-end range and micro-Doppler spectrogram generation.
- `export_spectrogram_slice.m`: exports clean grayscale spectrogram images for model input.
- `compare_normal_spectrograms.m`: compares several normal-breathing captures.
- `plot_snr_accuracy.m`: plots classification accuracy against SNR.
- `plot_iq_phase.m` and `analyze_iq_phase_fft.m`: exploratory I/Q phase analysis.

## Results

The project compared spectrogram-based classifiers on a small dataset of 90 grayscale spectrogram samples from 3 participants, split into 45 training and 45 testing samples.

| Model | Feature/Input | Test Accuracy |
|---|---:|---:|
| MobileNetV2 | Spectrogram image, transfer learning | ~90% |
| ResNet | Spectrogram image, transfer learning | 68.89% |
| Vision Transformer | Spectrogram patches | 75.56% |
| SVM + PCA | PCA-reduced spectrogram vector | 88.89% |

MobileNetV2 and SVM performed best on the limited dataset. ResNet and ViT showed stronger overfitting, suggesting that larger architectures need substantially more radar samples or stronger regularization.

The SNR study showed that accuracy drops sharply below 30 dB, while performance plateaus above 40 dB. This indicates that radar signal quality is a major constraint for robust apnea classification.

![Simulated apnea spectrogram](assets/figures/apneafull.png)

## Repository Structure

```text
.
├── assets/                  # Figures used in the report, README, and demo
├── data/
│   ├── raw/                 # Large radar captures (.dat, .npy, .zip)
│   └── processed/           # Spectrogram image dataset
├── docs/                    # Final report, demo slides, interim report, references
├── src/
│   ├── matlab/              # Radar signal-processing scripts
│   └── python/              # Lightweight classification baseline
└── archive/                 # Legacy temporary working files, not needed for the repo
```

## Reproducing The Baseline

The processed image dataset is already organized under:

```text
data/processed/spectrograms/
├── training/
│   ├── normal_breathing/
│   └── simulated_apnea/
└── test/
    ├── normal_breathing/
    └── simulated_apnea/
```

To run the lightweight SVM + PCA baseline:

```bash
pip install -r requirements.txt
python src/python/train_svm_pca.py
```

For the full MATLAB signal-processing workflow, place raw radar captures in `data/raw/radar-captures/` and run the scripts in `src/matlab/` from MATLAB.

## Documents

- [Final report](docs/final-report.pdf)
- [Project demo slides](docs/project-demo.pptx)
- [Interim report](docs/interim-report/interim_report_template.pdf)

## Limitations And Future Work

- The dataset is small and based on simulated apnea rather than clinical recordings from diagnosed OSA patients.
- The current workflow is offline MATLAB/Python processing, not real-time embedded inference.
- Performance is sensitive to signal quality; below 30 dB SNR, classification becomes unreliable.
- Future work should expand subject diversity, collect clinical sleep recordings, improve noise/interference rejection, and develop a real-time low-power implementation.

## Data Note

The raw radar captures are large. Use Git LFS when pushing `.dat`, `.npy`, `.zip`, and MATLAB `.fig` files to GitHub.
