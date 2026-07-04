# Python Classification

`train_svm_pca.py` is a lightweight reproducible baseline for the processed spectrogram dataset.

It loads grayscale spectrogram PNGs from `data/processed/spectrograms/`, resizes them to a fixed shape, reduces dimensionality with PCA, and trains an SVM classifier.

Run from the repository root:

```bash
pip install -r requirements.txt
python src/python/train_svm_pca.py
```

The final report also compares MobileNetV2, ResNet, and Vision Transformer models. Those deeper-model experiments are documented in the report and presentation.
