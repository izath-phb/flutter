// screens/detection_result_screen.dart
import 'package:flutter/material.dart';
import 'package:percent_indicator/circular_percent_indicator.dart';

class DetectionResultScreen extends StatefulWidget {
  final double bmi;
  final String kategori;

  const DetectionResultScreen({
    super.key,
    required this.bmi,
    required this.kategori,
  });

  @override
  State<DetectionResultScreen> createState() => _DetectionResultScreenState();
}

class _DetectionResultScreenState extends State<DetectionResultScreen>
    with SingleTickerProviderStateMixin {
  late AnimationController _animationController;
  late Animation<double> _fadeAnimation;

  @override
  void initState() {
    super.initState();
    _animationController = AnimationController(
      duration: const Duration(milliseconds: 800),
      vsync: this,
    );
    _fadeAnimation = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(parent: _animationController, curve: Curves.easeInOut),
    );
    _animationController.forward();
  }

  @override
  void dispose() {
    _animationController.dispose();
    super.dispose();
  }

  Color _getCategoryColor() {
    switch (widget.kategori.toLowerCase()) {
      case 'kurus':
        return const Color(0xFF03A9F4);
      case 'normal':
        return const Color(0xFF00BFA5);
      case 'overweight':
        return const Color(0xFFFFC107);
      case 'obesitas':
        return const Color(0xFFF44336);
      default:
        return const Color(0xFF00BFA5);
    }
  }

  String _getCategoryIcon() {
    switch (widget.kategori.toLowerCase()) {
      case 'kurus':
        return '🧍‍♀️';
      case 'normal':
        return '💪';
      case 'overweight':
        return '⚠️';
      case 'obesitas':
        return '🔥';
      default:
        return '💪';
    }
  }

  // --- Rekomendasi Sesuai Kategori ---

  String _getRecommendationText() {
    switch (widget.kategori.toLowerCase()) {
      case 'kurus':
        return 'Tingkatkan asupan kalori dengan makanan bergizi dan olahraga kekuatan untuk menambah massa otot 💪';
      case 'normal':
        return 'Pertahankan pola hidup sehat dengan olahraga teratur dan makan seimbang 🌱';
      case 'overweight':
        return 'Fokus pada defisit kalori. Kurangi asupan gula dan tingkatkan olahraga ringan hingga sedang 3-5x seminggu.';
      case 'obesitas':
        return 'Sangat disarankan konsultasi dengan dokter atau ahli gizi. Mulai program penurunan berat badan dengan olahraga intensitas rendah.';
      default:
        return 'Pertahankan pola hidup sehat 🌱';
    }
  }

  int _getIdealCalories() {
    switch (widget.kategori.toLowerCase()) {
      case 'kurus':
        return 2500;
      case 'normal':
        return 2000;
      case 'overweight':
        return 1800;
      case 'obesitas':
        return 1500;
      default:
        return 2000;
    }
  }

  String _getRecommendedActivity() {
    switch (widget.kategori.toLowerCase()) {
      case 'kurus':
        return 'Latihan kekuatan 3-4x seminggu untuk massa otot (misal: angkat beban)';
      case 'normal':
        return 'Gabungan aerobik dan kekuatan (minimal 150 menit/minggu)';
      case 'overweight':
        return 'Jalan cepat atau bersepeda 30-45 menit/hari';
      case 'obesitas':
        return 'Jalan kaki ringan, berenang, atau aktivitas low impact lainnya. Konsultasi ahli.';
      default:
        return 'Aktivitas fisik teratur';
    }
  }

  String _getEatingPattern() {
    switch (widget.kategori.toLowerCase()) {
      case 'kurus':
        return '3 kali makan utama padat gizi + 2-3 camilan tinggi kalori/protein';
      case 'normal':
        return '3 kali makan utama + 1-2 camilan seimbang';
      case 'overweight':
        return 'Kontrol porsi makan, fokus protein/serat, hindari camilan manis.';
      case 'obesitas':
        return 'Kontrol porsi ketat, hindari gula/gorengan. Pilih makanan rendah GI.';
      default:
        return 'Pola makan seimbang';
    }
  }
  // --- End Rekomendasi ---

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [
              Color(0xFF0D7377), // Warna Gradien atas untuk highlight
              Color(0xFF212121),
            ],
          ),
        ),
        child: SafeArea(
          child: FadeTransition(
            opacity: _fadeAnimation,
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(20.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  const SizedBox(height: 20),
                  const Text(
                    'Hasil Deteksi BMI',
                    style: TextStyle(
                      fontSize: 28,
                      fontWeight: FontWeight.bold,
                      color: Colors.white,
                    ),
                  ),
                  const SizedBox(height: 40),

                  // BMI Value Card
                  Card(
                    color: _getCategoryColor(),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(20),
                    ),
                    elevation: 8,
                    child: Padding(
                      padding: const EdgeInsets.all(30.0),
                      child: Column(
                        children: [
                          Text(
                            _getCategoryIcon(),
                            style: const TextStyle(fontSize: 60),
                          ),
                          const SizedBox(height: 20),
                          Text(
                            widget.bmi.toStringAsFixed(1),
                            style: const TextStyle(
                              fontSize: 48,
                              fontWeight: FontWeight.bold,
                              color: Colors.white,
                            ),
                          ),
                          const SizedBox(height: 10),
                          Text(
                            widget.kategori,
                            style: const TextStyle(
                              fontSize: 24,
                              fontWeight: FontWeight.w500,
                              color: Colors.white,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),

                  const SizedBox(height: 30),

                  // BMI Scale Indicator
                  Card(
                    color: Colors.grey[900],
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(15),
                    ),
                    child: Padding(
                      padding: const EdgeInsets.all(20.0),
                      child: Column(
                        children: [
                          const Text(
                            'Skala BMI',
                            style: TextStyle(
                              fontSize: 18,
                              fontWeight: FontWeight.bold,
                              color: Colors.white,
                            ),
                          ),
                          const SizedBox(height: 20),
                          LinearProgressIndicator(
                            value: widget.bmi / 40.0,
                            backgroundColor: Colors.grey[700],
                            valueColor: AlwaysStoppedAnimation<Color>(
                              _getCategoryColor(),
                            ),
                            minHeight: 8,
                          ),
                          const SizedBox(height: 10),
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: const [
                              Text('0', style: TextStyle(color: Colors.grey)),
                              Text('40', style: TextStyle(color: Colors.grey)),
                            ],
                          ),
                        ],
                      ),
                    ),
                  ),

                  const SizedBox(height: 30),

                  // Circular Progress Indicator
                  CircularPercentIndicator(
                    radius: 80.0,
                    lineWidth: 12.0,
                    percent: (widget.bmi / 40.0).clamp(0.0, 1.0),
                    center: Text(
                      '${(widget.bmi / 40.0 * 100).toInt()}%',
                      style: const TextStyle(
                        fontSize: 24,
                        fontWeight: FontWeight.bold,
                        color: Colors.white,
                      ),
                    ),
                    progressColor: _getCategoryColor(),
                    backgroundColor: Colors.grey[700]!,
                    circularStrokeCap: CircularStrokeCap.round,
                  ),

                  const SizedBox(height: 30),

                  // Recommendation Card
                  Card(
                    color: const Color(0xFF004D40),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(15),
                    ),
                    child: Padding(
                      padding: const EdgeInsets.all(20.0),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text(
                            'Rekomendasi Utama',
                            style: TextStyle(
                              fontSize: 20,
                              fontWeight: FontWeight.bold,
                              color: Colors.white,
                            ),
                          ),
                          const SizedBox(height: 15),
                          Text(
                            _getRecommendationText(),
                            style: const TextStyle(
                              fontSize: 16,
                              color: Colors.white,
                              height: 1.5,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),

                  const SizedBox(height: 20),

                  // Additional Insights (Pola Hidup)
                  Card(
                    color: Colors.grey[900],
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(15),
                    ),
                    child: Column(
                      children: [
                        ListTile(
                          leading: const Icon(
                            Icons.restaurant,
                            color: Color(0xFF00BFA5),
                          ),
                          title: const Text(
                            'Kalori Ideal Harian',
                            style: TextStyle(
                              color: Colors.white,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          subtitle: Text(
                            '${_getIdealCalories()} kcal',
                            style: const TextStyle(color: Colors.grey),
                          ),
                        ),
                        const Divider(color: Colors.grey),
                        ListTile(
                          leading: const Icon(
                            Icons.directions_run,
                            color: Color(0xFF00BFA5),
                          ),
                          title: const Text(
                            'Aktivitas Disarankan',
                            style: TextStyle(
                              color: Colors.white,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          subtitle: Text(
                            _getRecommendedActivity(),
                            style: const TextStyle(color: Colors.grey),
                          ),
                        ),
                        const Divider(color: Colors.grey),
                        ListTile(
                          leading: const Icon(
                            Icons.fastfood,
                            color: Color(0xFF00BFA5),
                          ),
                          title: const Text(
                            'Pola Makan',
                            style: TextStyle(
                              color: Colors.white,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          subtitle: Text(
                            _getEatingPattern(),
                            style: const TextStyle(color: Colors.grey),
                          ),
                        ),
                      ],
                    ),
                  ),

                  const SizedBox(height: 40),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
