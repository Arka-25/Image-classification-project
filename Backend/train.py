# backend/train.py
import tensorflow as tf
from tensorflow import keras
from tensorflow.keras import layers
import os

# Match repository folder name casing (Data) and keep path relative to Backend/
DATA_DIR = "../Data"
IMG_SIZE = (224, 224)  
BATCH_SIZE = 32
EPOCHS = 12
MODEL_DIR = "model"

def get_datasets():
    train_ds = tf.keras.preprocessing.image_dataset_from_directory(
        DATA_DIR,
        validation_split=0.2,
        subset="training",
        seed=123,
        image_size=IMG_SIZE,
        batch_size=BATCH_SIZE
    )
    val_ds = tf.keras.preprocessing.image_dataset_from_directory(
        DATA_DIR,
        validation_split=0.2,
        subset="validation",
        seed=123,
        image_size=IMG_SIZE,
        batch_size=BATCH_SIZE
    )
    class_names = train_ds.class_names
    return train_ds, val_ds, class_names

def build_model(num_classes):
    inputs = keras.Input(shape=(*IMG_SIZE, 3))
    x = layers.Rescaling(1./255)(inputs)
    x = layers.Conv2D(32, 3, activation="relu")(x)
    x = layers.MaxPool2D()(x)
    x = layers.Conv2D(64, 3, activation="relu")(x)
    x = layers.MaxPool2D()(x)
    x = layers.Conv2D(128, 3, activation="relu")(x)
    x = layers.GlobalAveragePooling2D()(x)
    x = layers.Dropout(0.3)(x)
    outputs = layers.Dense(num_classes, activation="softmax")(x)
    model = keras.Model(inputs, outputs)
    model.compile(optimizer="adam",
                  loss="sparse_categorical_crossentropy",
                  metrics=["accuracy"])
    return model

def main():
    train_ds, val_ds, class_names = get_datasets()
    model = build_model(len(class_names))
    model.summary()
    # Ensure model directory exists before creating callbacks that may write checkpoints
    os.makedirs(MODEL_DIR, exist_ok=True)
    callbacks = [
        keras.callbacks.ModelCheckpoint(os.path.join(MODEL_DIR, "best_model.h5"), save_best_only=True),
        keras.callbacks.EarlyStopping(patience=4, restore_best_weights=True)
    ]
    model.fit(train_ds, validation_data=val_ds, epochs=EPOCHS, callbacks=callbacks)
    os.makedirs(MODEL_DIR, exist_ok=True)
    model.save(os.path.join(MODEL_DIR, "model.h5"))
    # Also save class names for later
    with open(os.path.join(MODEL_DIR, "classes.txt"), "w") as f:
        f.write("\n".join(class_names))

if __name__ == "__main__":
    main()
