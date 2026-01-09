// screens/detection_screen.dart

import 'package:flutter/material.dart';
import 'detection_result_screen.dart';
import 'package:image_picker/image_picker.dart';
import 'dart:io';

class DetectionScreen extends StatefulWidget {
  // Tambahkan parameter final di sini
  final bool isFoodDetectionMode;

  const DetectionScreen({super.key, this.isFoodDetectionMode = false});

  @override
  State<DetectionScreen> createState() => _DetectionScreenState();
}

class _DetectionScreenState extends State<DetectionScreen> {
  // --- CONTROLLERS DATA PERSONAL ---
  final _nameController = TextEditingController();
  final _ageController = TextEditingController();
  String _gender = 'Pria';
  // -------------------------------------------

  final _heightController = TextEditingController();
  final _weightController = TextEditingController();

  File? _image;
  bool _isFoodDetection = false;
  double _bmi = 0.0;
  String _category = '';

  final List<String> _genders = ['Pria', 'Wanita'];

  @override
  void initState() {
    super.initState();
    // Jika mode deteksi makanan aktif dari halaman lain, langsung panggil kamera
    if (widget.isFoodDetectionMode) {
      Future.delayed(Duration.zero, () {
        // Panggil pickImage dengan mode Deteksi Makanan (true)
        _pickImage(ImageSource.camera, true);
      });
    }
  }

  @override
  void dispose() {
    _nameController.dispose();
    _ageController.dispose();
    _heightController.dispose();
    _weightController.dispose();
    super.dispose();
  }

  // --- Simulasi Logic Camera/AI ---
  Future<void> _pickImage(ImageSource source, bool isFood) async {
    final picker = ImagePicker();
    // Gunakan source.camera untuk default di DetectionScreenMode
    final pickedFile = await picker.pickImage(source: source);

    if (pickedFile != null) {
      setState(() {
        _image = File(pickedFile.path);
        _isFoodDetection = isFood;
      });

      _simulateAIAnalysis();
    }
  }

  // ... (Fungsi _getBMICategory, _simulateAIAnalysis, _calculateBMI tetap sama)
  // ... (Tidak diulang di sini untuk efisiensi, pastikan Anda menggunakan versi sebelumnya yang benar)

  String _getBMICategory(double bmi) {
    if (bmi < 18.5) {
      return 'Kurus';
    } else if (bmi < 25) {
      return 'Normal';
    } else if (bmi < 30) {
      return 'Overweight';
    } else {
      return 'Obesitas';
    }
  }

  void _simulateAIAnalysis() {
    if (_isFoodDetection) {
      double simulatedResult = 350.0;
      String simulatedCategory = 'Nasi Ayam';
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            'Kalori Terdeteksi: ${simulatedResult.toStringAsFixed(0)} kcal dari $simulatedCategory',
          ),
        ),
      );
    } else {
      double heightInMeters = 1.70;
      double dummyWeight = 71.0;
      _bmi = dummyWeight / (heightInMeters * heightInMeters);
      _category = _getBMICategory(_bmi);

      Navigator.push(
        context,
        MaterialPageRoute(
          builder: (context) =>
              DetectionResultScreen(bmi: _bmi, kategori: _category),
        ),
      );
    }
  }

  void _calculateBMI() {
    if (_nameController.text.isEmpty || _ageController.text.isEmpty) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text('Mohon isi Nama dan Usia')));
      return;
    }

    double height = double.tryParse(_heightController.text) ?? 0;
    double weight = double.tryParse(_weightController.text) ?? 0;

    if (height > 0 && weight > 0) {
      height = height / 100;
      _bmi = weight / (height * height);
      _category = _getBMICategory(_bmi);

      Navigator.push(
        context,
        MaterialPageRoute(
          builder: (context) =>
              DetectionResultScreen(bmi: _bmi, kategori: _category),
        ),
      );
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Mohon isi tinggi dan berat badan yang valid'),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    // Tampilan khusus jika dipanggil untuk deteksi makanan (cepat)
    if (widget.isFoodDetectionMode) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const CircularProgressIndicator(color: Color(0xFF00BFA5)),
            const SizedBox(height: 20),
            Text(
              _image == null
                  ? 'Membuka Kamera untuk Deteksi Makanan...'
                  : 'Menganalisis Makanan...',
              style: const TextStyle(color: Colors.white),
            ),
            if (_image != null)
              Padding(
                padding: const EdgeInsets.all(20.0),
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(12),
                  child: Image.file(_image!, height: 100),
                ),
              ),
            const SizedBox(height: 30),
            ElevatedButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('Kembali ke Rekomendasi'),
            ),
          ],
        ),
      );
    }

    // Tampilan default (form input manual dan tombol deteksi)
    return SingleChildScrollView(
      padding: const EdgeInsets.all(16.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Deteksi Kesehatan',
            style: TextStyle(
              fontSize: 24,
              fontWeight: FontWeight.bold,
              color: Colors.white,
            ),
          ),
          const SizedBox(height: 20),

          // --- Detection Cards ---
          // ... (Card Deteksi Bentuk Tubuh)
          _buildDetectionCard(
            title: 'Deteksi Bentuk Tubuh (BMI)',
            icon: Icons.person_search,
            onTap: () => _pickImage(ImageSource.camera, false),
            onLongPress: () => _pickImage(ImageSource.gallery, false),
            subtitle:
                'Ambil foto tubuh Anda untuk perkiraan BMI (Tekan lama untuk Galeri)',
          ),
          const SizedBox(height: 16),
          // ... (Card Deteksi Kalori Makanan)
          _buildDetectionCard(
            title: 'Deteksi Kalori Makanan',
            icon: Icons.fastfood,
            onTap: () => _pickImage(ImageSource.camera, true),
            onLongPress: () => _pickImage(ImageSource.gallery, true),
            subtitle:
                'Ambil foto makanan Anda untuk perkiraan kalori (Tekan lama untuk Galeri)',
          ),
          const SizedBox(height: 20),

          // --- Blok untuk Menampilkan Gambar ---
          if (_image != null) ...[
            const SizedBox(height: 20),
            const Text(
              'Gambar Terdeteksi',
              style: TextStyle(
                fontSize: 18,
                color: Colors.white,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 10),
            Center(
              child: ClipRRect(
                borderRadius: BorderRadius.circular(12),
                child: Image.file(_image!, height: 200, fit: BoxFit.cover),
              ),
            ),
            const SizedBox(height: 20),
          ],

          // ------------------------------------
          const Text(
            'Atau Isi Data Manual',
            style: TextStyle(
              fontSize: 18,
              color: Colors.white,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 16),

          // --- Input Data Personal dan BMI ---
          TextField(
            controller: _nameController,
            decoration: const InputDecoration(
              labelText: 'Nama Lengkap',
              prefixIcon: Icon(Icons.person, color: Color(0xFF00BFA5)),
            ),
            keyboardType: TextInputType.text,
          ),
          const SizedBox(height: 16),
          // ... (rest of the input fields)
          TextField(
            controller: _ageController,
            decoration: const InputDecoration(
              labelText: 'Usia (tahun)',
              prefixIcon: Icon(Icons.cake, color: Color(0xFF00BFA5)),
            ),
            keyboardType: TextInputType.number,
          ),
          const SizedBox(height: 16),
          DropdownButtonFormField<String>(
            value: _gender,
            decoration: const InputDecoration(
              labelText: 'Jenis Kelamin',
              prefixIcon: Icon(Icons.wc, color: Color(0xFF00BFA5)),
            ),
            dropdownColor: const Color(0xFF1E1E1E),
            style: const TextStyle(color: Colors.white),
            items: _genders.map((String value) {
              return DropdownMenuItem<String>(value: value, child: Text(value));
            }).toList(),
            onChanged: (String? newValue) {
              setState(() {
                _gender = newValue!;
              });
            },
          ),
          const SizedBox(height: 16),
          TextField(
            controller: _heightController,
            decoration: const InputDecoration(
              labelText: 'Tinggi Badan (cm)',
              prefixIcon: Icon(Icons.height, color: Color(0xFF00BFA5)),
            ),
            keyboardType: TextInputType.number,
          ),
          const SizedBox(height: 16),
          TextField(
            controller: _weightController,
            decoration: const InputDecoration(
              labelText: 'Berat Badan (kg)',
              prefixIcon: Icon(Icons.monitor_weight, color: Color(0xFF00BFA5)),
            ),
            keyboardType: TextInputType.number,
          ),

          const SizedBox(height: 30),
          SizedBox(
            width: double.infinity,
            child: ElevatedButton(
              onPressed: _calculateBMI,
              child: const Text('Hitung BMI'),
            ),
          ),
          const SizedBox(height: 30),
        ],
      ),
    );
  }

  Widget _buildDetectionCard({
    required String title,
    required IconData icon,
    required VoidCallback onTap,
    required VoidCallback onLongPress,
    required String subtitle,
  }) {
    return Card(
      color: Colors.grey[900],
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: InkWell(
        onTap: onTap,
        onLongPress: onLongPress,
        borderRadius: BorderRadius.circular(12),
        child: Padding(
          padding: const EdgeInsets.all(16.0),
          child: Row(
            children: [
              Icon(icon, color: const Color(0xFF00BFA5), size: 40),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      style: const TextStyle(
                        fontSize: 18,
                        color: Colors.white,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    Text(
                      subtitle,
                      style: const TextStyle(fontSize: 12, color: Colors.grey),
                    ),
                  ],
                ),
              ),
              const Icon(Icons.camera_alt, color: Colors.grey),
            ],
          ),
        ),
      ),
    );
  }
}
