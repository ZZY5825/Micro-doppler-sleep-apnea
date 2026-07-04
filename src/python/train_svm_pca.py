from pathlib import Path

import numpy as np
from PIL import Image
from sklearn.decomposition import PCA
from sklearn.metrics import accuracy_score, classification_report, confusion_matrix
from sklearn.pipeline import make_pipeline
from sklearn.preprocessing import StandardScaler
from sklearn.svm import SVC


PROJECT_ROOT = Path(__file__).resolve().parents[2]
DATA_ROOT = PROJECT_ROOT / "data" / "processed" / "spectrograms"
IMAGE_SIZE = (128, 128)
LABELS = {
    "normal_breathing": 0,
    "simulated_apnea": 1,
}


def load_split(split):
    images = []
    labels = []

    for label_name, label in LABELS.items():
        folder = DATA_ROOT / split / label_name
        for image_path in sorted(folder.glob("*.png")):
            image = Image.open(image_path).convert("L").resize(IMAGE_SIZE)
            images.append(np.asarray(image, dtype=np.float32).reshape(-1) / 255.0)
            labels.append(label)

    return np.vstack(images), np.asarray(labels)


def main():
    x_train, y_train = load_split("training")
    x_test, y_test = load_split("test")

    n_components = min(20, x_train.shape[0] - 1, x_train.shape[1])
    model = make_pipeline(
        StandardScaler(),
        PCA(n_components=n_components, random_state=42),
        SVC(kernel="rbf", C=10, gamma="scale", random_state=42),
    )

    model.fit(x_train, y_train)
    predictions = model.predict(x_test)

    print(f"Accuracy: {accuracy_score(y_test, predictions):.4f}")
    print("\nConfusion matrix:")
    print(confusion_matrix(y_test, predictions))
    print("\nClassification report:")
    print(classification_report(y_test, predictions, target_names=list(LABELS.keys())))


if __name__ == "__main__":
    main()
