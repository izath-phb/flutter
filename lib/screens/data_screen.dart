import 'package:flutter/material.dart';
import 'package:fl_chart/fl_chart.dart';

class DataScreen extends StatefulWidget {
  const DataScreen({super.key});

  @override
  State<DataScreen> createState() => _DataScreenState();
}

class _DataScreenState extends State<DataScreen>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;

  // --- Dummy Data BMI yang lebih lengkap untuk Grafik ---
  final List<Map<String, dynamic>> _bmiRecords = [
    {'date': '2025-09-01', 'bmi': 27.5, 'category': 'Overweight'},
    {'date': '2025-09-15', 'bmi': 26.8, 'category': 'Overweight'},
    {'date': '2025-10-01', 'bmi': 25.5, 'category': 'Overweight'},
    {'date': '2025-10-15', 'bmi': 24.5, 'category': 'Normal'},
    {'date': '2025-11-01', 'bmi': 24.0, 'category': 'Normal'},
    {'date': '2025-11-15', 'bmi': 24.1, 'category': 'Normal'},
  ];

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 2, vsync: this);
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  void _addRecord() {
    // Simulasi penambahan data baru
    setState(() {
      _bmiRecords.insert(0, {
        'date': DateTime.now().toString().split(' ')[0],
        'bmi': 24.0 + (0.5 * (_bmiRecords.length % 2 == 0 ? 1 : -1)), // Variasi
        'category': 'Normal',
      });
    });
  }

  void _deleteRecord(int index) {
    showDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          backgroundColor: Colors.grey[900],
          title: const Text(
            'Konfirmasi Hapus',
            style: TextStyle(color: Colors.white),
          ),
          content: const Text(
            'Apakah Anda yakin ingin menghapus data ini?',
            style: TextStyle(color: Colors.white),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(context).pop(),
              child: const Text(
                'Batal',
                style: TextStyle(color: Color(0xFF00BFA5)),
              ),
            ),
            TextButton(
              onPressed: () {
                setState(() {
                  _bmiRecords.removeAt(index);
                });
                Navigator.of(context).pop();
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text('Data berhasil dihapus')),
                );
              },
              child: const Text('Hapus', style: TextStyle(color: Colors.red)),
            ),
          ],
        );
      },
    );
  }

  // Placeholder untuk fitur edit
  void _editRecord(int index) {
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Fitur edit belum diimplementasikan')),
    );
  }

  // --- Widget Builder untuk Grafik BMI (Sudah Diperbaiki) ---
  Widget _buildBmiChart() {
    if (_bmiRecords.length < 2) {
      return const Center(
        child: Text(
          'Rekam minimal dua data BMI untuk melihat grafik tren.',
          style: TextStyle(color: Colors.grey, fontSize: 16),
          textAlign: TextAlign.center,
        ),
      );
    }

    // Ubah data BMI menjadi format FlSpot
    final List<FlSpot> spots = [];
    double minBmi = double.infinity;
    double maxBmi = double.negativeInfinity;

    for (int i = 0; i < _bmiRecords.length; i++) {
      final bmi = _bmiRecords.reversed.toList()[i]['bmi'] as double;
      spots.add(FlSpot(i.toDouble(), bmi));
      if (bmi < minBmi) minBmi = bmi;
      if (bmi > maxBmi) maxBmi = bmi;
    }

    // Tentukan rentang Y-Axis yang nyaman
    double bottomY = (minBmi - 1).floorToDouble().clamp(15.0, double.infinity);

    // FIX: Deklarasi topY yang benar
    double topY = (maxBmi + 1).ceilToDouble();
    // Tambahkan logika untuk memastikan skala minimum yang baik
    if (topY < 35.0) topY = 35.0;

    return Padding(
      padding: const EdgeInsets.all(12.0),
      child: LineChart(
        LineChartData(
          minX: 0,
          maxX: (_bmiRecords.length - 1).toDouble(),
          minY: bottomY,
          maxY: topY,
          titlesData: FlTitlesData(
            show: true,
            topTitles: const AxisTitles(
              sideTitles: SideTitles(showTitles: false),
            ),
            rightTitles: const AxisTitles(
              sideTitles: SideTitles(showTitles: false),
            ),
            bottomTitles: AxisTitles(
              sideTitles: SideTitles(
                showTitles: true,
                getTitlesWidget: (value, meta) {
                  // Tampilkan tanggal dari data record
                  final index = value.toInt();
                  if (index >= 0 && index < _bmiRecords.length) {
                    final date =
                        _bmiRecords.reversed.toList()[index]['date'] as String;
                    return SideTitleWidget(
                      axisSide: meta.axisSide,
                      space: 8.0,
                      child: Text(
                        date.substring(5),
                        style: const TextStyle(
                          fontSize: 10,
                          color: Colors.grey,
                        ),
                      ), // Ambil Bulan-Tanggal
                    );
                  }
                  return Container();
                },
                interval: 1, // Tampilkan setiap titik data
              ),
            ),
            leftTitles: AxisTitles(
              sideTitles: SideTitles(
                showTitles: true,
                interval: 2, // Jarak antar label Y-Axis
                getTitlesWidget: (value, meta) {
                  return Text(
                    value.toStringAsFixed(1),
                    style: const TextStyle(fontSize: 10, color: Colors.grey),
                    textAlign: TextAlign.right,
                  );
                },
                reservedSize: 30,
              ),
            ),
          ),
          gridData: FlGridData(
            show: true,
            drawVerticalLine: true,
            horizontalInterval: 2,
            getDrawingHorizontalLine: (value) =>
                FlLine(color: Colors.grey[800], strokeWidth: 1),
            getDrawingVerticalLine: (value) =>
                FlLine(color: Colors.grey[800], strokeWidth: 1),
          ),
          borderData: FlBorderData(
            show: true,
            border: Border.all(color: Colors.grey[700]!, width: 1),
          ),
          lineBarsData: [
            LineChartBarData(
              spots: spots,
              isCurved: true,
              color: const Color(0xFF00BFA5),
              barWidth: 3,
              isStrokeCapRound: true,
              dotData: FlDotData(
                show: true,
                getDotPainter: (spot, percent, bar, index) {
                  // Beri warna berbeda pada titik data jika diperlukan (misal: merah jika Overweight)
                  final category = _bmiRecords.reversed
                      .toList()[index]['category'];
                  Color dotColor = category == 'Normal'
                      ? const Color(0xFF00BFA5)
                      : Colors.orange;
                  return FlDotCirclePainter(
                    radius: 4,
                    color: dotColor,
                    strokeWidth: 1,
                    strokeColor: Colors.white,
                  );
                },
              ),
              belowBarData: BarAreaData(
                show: true,
                gradient: LinearGradient(
                  colors: [
                    const Color(0xFF00BFA5).withOpacity(0.3),
                    const Color(0xFF00BFA5).withOpacity(0),
                  ],
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  // --- Widget Builder untuk Daftar Riwayat (Seperti sebelumnya) ---
  Widget _buildBmiList() {
    return ListView.builder(
      itemCount: _bmiRecords.length,
      itemBuilder: (context, index) {
        final record = _bmiRecords[index];
        return Card(
          color: Colors.grey[900],
          margin: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 4.0),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
          child: ListTile(
            title: Text(
              'BMI: ${record['bmi']}',
              style: const TextStyle(
                color: Colors.white,
                fontWeight: FontWeight.bold,
              ),
            ),
            subtitle: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Tanggal: ${record['date']}',
                  style: const TextStyle(color: Colors.grey),
                ),
                Text(
                  'Status: ${record['category']}',
                  style: TextStyle(
                    color: record['category'] == 'Normal'
                        ? const Color(0xFF00BFA5)
                        : Colors.orange,
                  ),
                ),
              ],
            ),
            trailing: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                IconButton(
                  icon: const Icon(Icons.edit, color: Color(0xFF00BFA5)),
                  onPressed: () => _editRecord(index),
                ),
                IconButton(
                  icon: const Icon(Icons.delete, color: Colors.red),
                  onPressed: () => _deleteRecord(index),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  // --- Metode Build Utama ---
  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        // Header dengan TabBar
        Container(
          padding: const EdgeInsets.all(16.0).copyWith(bottom: 0),
          color: const Color(0xFF1A1A1A), // Sesuaikan dengan warna AppBar
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text(
                'Data Kesehatan',
                style: TextStyle(
                  fontSize: 24,
                  fontWeight: FontWeight.bold,
                  color: Colors.white,
                ),
              ),
              ElevatedButton.icon(
                onPressed: _addRecord,
                icon: const Icon(Icons.add),
                label: const Text('Tambah Data'),
              ),
            ],
          ),
        ),

        // Tab Bar di bawah header
        TabBar(
          controller: _tabController,
          labelColor: const Color(0xFF00BFA5),
          unselectedLabelColor: Colors.grey,
          indicatorColor: const Color(0xFF00BFA5),
          tabs: const [
            Tab(text: 'Tren Grafik', icon: Icon(Icons.show_chart)),
            Tab(text: 'Riwayat Daftar', icon: Icon(Icons.list)),
          ],
        ),

        // Konten Tab
        Expanded(
          child: TabBarView(
            controller: _tabController,
            children: [
              // Tab 1: Grafik
              Padding(
                padding: const EdgeInsets.only(top: 20, right: 10, left: 5),
                child: Center(
                  child: AspectRatio(aspectRatio: 1.5, child: _buildBmiChart()),
                ),
              ),
              // Tab 2: Daftar
              _buildBmiList(),
            ],
          ),
        ),
      ],
    );
  }
}
