from flask import Flask, request, jsonify
from flask_cors import CORS
import tensorflow as tf
import librosa
import numpy as np
import os
import uuid
import traceback

app = Flask(__name__)
CORS(app)

# --- KONFIGURASI (SINKRON DENGAN TRAINING SCRIPT BARU) ---
MODEL_PATH = "baby_cry_3_classes.tflite" # Membaca model 3 kelas baru Anda [1]
# URUTAN SINKRON DENGAN TRAINING: ["tidak_nyaman", "lelah", "sakit"] [1]
KELAS = ["tidak_nyaman", "lelah", "sakit"] 

MAX_LEN = 150
N_MFCC = 40
SR = 16000 # Sesuai training script

# Load TFLite Model
if os.path.exists(MODEL_PATH):
    interpreter = tf.lite.Interpreter(model_path=MODEL_PATH)
    interpreter.allocate_tensors()
    input_details = interpreter.get_input_details()
    output_details = interpreter.get_output_details()
    print("✅ Model TFLite Berhasil Dimuat!")
    print(f"📊 Model meminta bentuk input (Shape): {input_details[0]['shape']}")
else:
    print(f"❌ ERROR: File {MODEL_PATH} tidak ditemukan!")

# --- ADVANCED FEATURE EXTRACTOR (100% IDENTIK DENGAN TRAINING SCRIPT BARU) ---
def prepare_audio_features(file_path):
    try:
        print(f"[DEBUG 1] Membaca file audio...")
        # Durasi diatur 5.0 detik dan sr=16000 sesuai skrip training Anda [1]
        y, sr = librosa.load(file_path, sr=SR, duration=5.0) 
        
        # --- DETEKSI KESUNYIAN (RMS CHECK) ---
        # Tanpa normalisasi sinyal, tingkat kekuatan volume rata-rata (RMS) akan lebih kecil.
        # Kita sesuaikan ambang batas hening menjadi 0.002 agar suara pelan tidak terblokir.
        rms_energy = np.sqrt(np.mean(y**2))
        print(f"🔊 Kekuatan Volume Suara (RMS): {rms_energy:.6f}")
        if rms_energy < 0.002:
            print("🤫 Hening dideteksi. Bypass model...")
            return "hening"

        # JANGAN gunakan librosa.util.normalize(y) karena di training script Anda tidak menggunakannya! [1]

        print(f"[DEBUG 2] Mengekstrak MFCC, Delta, dan Delta2...")
        # Ekstrak MFCC, Delta, dan Delta2 persis seperti skrip latihan Anda [1]
        mfcc = librosa.feature.mfcc(y=y, sr=sr, n_mfcc=N_MFCC)
        delta = librosa.feature.delta(mfcc)
        delta2 = librosa.feature.delta(mfcc, order=2)
        
        print(f"[DEBUG 3] Menggabungkan menjadi 3-Channel...")
        combined = np.stack([mfcc, delta, delta2], axis=-1)
        
        print(f"[DEBUG 4] Melakukan Padding/Truncate ke MAX_LEN = {MAX_LEN} (Mode: Constant/0)...")
        # Menggunakan zero-padding persis seperti skrip latihan Anda [1]
        if combined.shape[1] < MAX_LEN:
            pad_width = MAX_LEN - combined.shape[1]
            combined = np.pad(combined, pad_width=((0, 0), (0, pad_width), (0, 0)), mode='constant')
        else:
            combined = combined[:, :MAX_LEN, :]
            
        # === SINKRONISASI BARU: Standardisasi Z-Score per-channel sesuai training script [1] ===
        print(f"[DEBUG 5] Melakukan Standardisasi Z-Score per-channel...")
        for i in range(3):
            mean = np.mean(combined[..., i])
            std = np.std(combined[..., i]) + 1e-8
            combined[..., i] = (combined[..., i] - mean) / std
        # ======================================================================================
            
        # Tambahkan dimensi batch di depan agar menjadi (1, 40, 150, 3)
        features = np.expand_dims(combined, axis=0).astype(np.float32)
        print(f"✅ Preprocessing Sukses! Dimensi akhir: {features.shape}")
        return features
        
    except Exception as e:
        print("❌ ERROR PADA TAHAP PREPROCESSING:")
        traceback.print_exc()
        return None
    
# --- ROUTE PREDIKSI ---
@app.route('/predict', methods=['POST'])
def predict():
    if 'audio' not in request.files:
        return jsonify({"error": "Tidak ada file audio"}), 400
    
    audio_file = request.files['audio']
    temp_path = f"temp_{uuid.uuid4().hex}.wav"
    audio_file.save(temp_path)
    
    try:
        features = prepare_audio_features(temp_path)
        
        # Jika kesunyian dideteksi (Sudah digeser masuk ke dalam blok try-catch) [1]
        if isinstance(features, str) and features == "hening":
            if os.path.exists(temp_path): os.remove(temp_path)
            return jsonify({
                "hasil": "tidak_nyaman", 
                "akurasi": "100.00%",
                "confidence": 1.0,
                "rekomendasi": "Suara terlalu sunyi. Pastikan perekaman dilakukan dekat dengan bayi saat menangis."
            })
            
        if features is None:
            if os.path.exists(temp_path): os.remove(temp_path)
            return jsonify({"error": "Gagal memproses audio"}), 500
            
        print("[DEBUG 6] Menyiapkan tensor input untuk TFLite...")
        interpreter.set_tensor(input_details[0]['index'], features)
        
        print("[DEBUG 7] Menjalankan prediksi TFLite...")
        interpreter.invoke()
        
        print("[DEBUG 8] Mengambil hasil prediksi...")
        preds = interpreter.get_tensor(output_details[0]['index'])
        print(f"📊 Hasil Prediksi Mentah (Logits): {preds}")

        # --- DI DALAM APP.PY (UBAH ROUTE /PREDICT) ---
        class_idx = np.argmax(preds)
        confidence = float(np.max(preds))
        
        hasil_akhir = KELAS[class_idx]
        akurasi_persen = f"{confidence * 100:.2f}%"

        # === TAMBAHKAN BARIS PEMETAAN SCORES INI ===
        scores = {
            KELAS[i]: f"{float(preds[0][i]) * 100:.2f}%"
            for i in range(len(KELAS))
        }
        # ==========================================
        
        print(f"🎉 SUKSES! Indeks Terpilih: {class_idx} -> Hasil Akhir: {hasil_akhir} ({akurasi_persen})")
        
        if os.path.exists(temp_path): os.remove(temp_path)
        
        # Kirimkan dictionary 'scores' ke Laravel
        return jsonify({
            "hasil": hasil_akhir, 
            "akurasi": akurasi_persen,
            "scores": scores # <--- KIRIMKAN SCORES DISINI
        })
            
    except Exception as e:
        print("❌ CRASH TERJADI:")
        traceback.print_exc()
        if os.path.exists(temp_path): os.remove(temp_path)
        return jsonify({"error": str(e)}), 500

if __name__ == '__main__':
    app.run(host='0.0.0.0', port=5000, debug=True)