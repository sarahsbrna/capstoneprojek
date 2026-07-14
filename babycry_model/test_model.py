# test_model.py
import tensorflow as tf
import librosa
import numpy as np
import os

MODEL_PATH = "baby_cry_3_classes.tflite"
# Urutan wajib sesuai training Anda
KELAS = ["tidak_nyaman", "lelah", "sakit", "tidak_diketahui"] 

# GANTI DENGAN NAMA FILE ASLI DARI DATASET LATIHAN ANDA
FILE_TES = "tidaknyaman3.wav" 

interpreter = tf.lite.Interpreter(model_path=MODEL_PATH)
interpreter.allocate_tensors()
input_details = interpreter.get_input_details()
output_details = interpreter.get_output_details()

def predict_test(file_path):
    y, sr = librosa.load(file_path, sr=16000, duration=5.0)
    mfcc = librosa.feature.mfcc(y=y, sr=sr, n_mfcc=40)
    delta = librosa.feature.delta(mfcc)
    delta2 = librosa.feature.delta(mfcc, order=2)
    combined = np.stack([mfcc, delta, delta2], axis=-1)
    
    MAX_LEN = 150
    if combined.shape[1] < MAX_LEN:
        pad_width = MAX_LEN - combined.shape[1]
        combined = np.pad(combined, pad_width=((0, 0), (0, pad_width), (0, 0)), mode='constant')
    else:
        combined = combined[:, :MAX_LEN, :]
        
    features = np.expand_dims(combined, axis=0).astype(np.float32)
    
    interpreter.set_tensor(input_details[0]['index'], features)
    interpreter.invoke()
    preds = interpreter.get_tensor(output_details[0]['index'])
    
    class_idx = np.argmax(preds)
    confidence = float(np.max(preds))
    
    print(f"\n📊 Logits Mentah: {preds}")
    print(f"🎉 Hasil Prediksi: {KELAS[class_idx]} ({confidence*100:.2f}%)")

if __name__ == "__main__":
    if os.path.exists(FILE_TES):
        predict_test(FILE_TES)
    else:
        print(f"❌ Silakan letakkan file '{FILE_TES}' asli dari dataset Anda di folder ini!")