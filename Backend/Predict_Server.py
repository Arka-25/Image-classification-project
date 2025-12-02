from fastapi import FastAPI, File, UploadFile
from fastapi.responses import JSONResponse
import tensorflow as tf
import numpy as np
from PIL import Image
import io
import os

app = FastAPI()
MODEL_PATH = "model/model.h5"

model = tf.keras.models.load_model(MODEL_PATH)

with open("model/classes.txt") as f:
    class_names = [line.strip() for line in f.readlines()]

@app.post("/predict")
async def predict(file: UploadFile = File(...)):
    image_bytes = await file.read()
    image = Image.open(io.BytesIO(image_bytes)).convert("RGB")
    image = image.resize((224, 224))
    image_array = np.expand_dims(np.array(image) / 255.0, axis=0)
    preds = model.predict(image_array)
    class_idx = int(np.argmax(preds[0]))
    return JSONResponse({"predicted_class": class_names[class_idx], "confidence": float(np.max(preds[0]))})
