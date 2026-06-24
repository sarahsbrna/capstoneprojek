import 'package:flutter/material.dart';

class TipsScreen extends StatelessWidget {
  const TipsScreen({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF7F5F2),
      appBar: AppBar(
        title: const Text("Tips Pengasuhan", style: TextStyle(fontWeight: FontWeight.bold)),
        backgroundColor: Colors.transparent,
        elevation: 0,
        centerTitle: true,
        foregroundColor: Colors.black,
      ),
      body: ListView(
        padding: const EdgeInsets.all(24),
        children: [
          _buildTipsCard("Cara Menangani Bayi Lelah", "Redupkan lampu dan berikan ayunan lembut agar bayi tenang.", Colors.blue),
          _buildTipsCard("Mengatasi Bayi Tidak Nyaman", "Cek popok dan suhu ruangan secara berkala.", Colors.orange),
          _buildTipsCard("Pertolongan Pertama Bayi Sakit", "Segera hubungi dokter jika tangisan bernada tinggi terus menerus.", Colors.red),
        ],
      ),
    );
  }

  Widget _buildTipsCard(String title, String desc, Color color) {
    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(20)),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(Icons.lightbulb, color: color, size: 20),
              const SizedBox(width: 10),
              Text(title, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
            ],
          ),
          const SizedBox(height: 10),
          Text(desc, style: const TextStyle(color: Colors.grey, fontSize: 13, height: 1.5)),
        ],
      ),
    );
  }
}