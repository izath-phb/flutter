// screens/recommendation_screen.dart

import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;

class RecommendationScreen extends StatefulWidget {
  final int initialTabIndex;

  const RecommendationScreen({super.key, this.initialTabIndex = 0});

  @override
  State<RecommendationScreen> createState() => _RecommendationScreenState();
}

class _RecommendationScreenState extends State<RecommendationScreen>
    with SingleTickerProviderStateMixin {
  String selectedBMI = 'normal';
  late TabController _tabController;

  // Data dari backend
  List<dynamic> foodLowCalorie = [];
  List<dynamic> foodBalanced = [];
  List<dynamic> foodHighCalorie = [];
  List<dynamic> exercises = [];
  String waterRecommendation = '';
  String sleepRecommendation = '';
  bool isLoading = true;

  final String apiUrl =
      'http://192.168.0.106:5000'; // sesuaikan dengan alamat Flask API

  @override
  void initState() {
    super.initState();
    _tabController = TabController(
      length: 4,
      vsync: this,
      initialIndex: widget.initialTabIndex,
    );
    fetchAllRecommendations();
  }

  Future<void> fetchAllRecommendations() async {
    setState(() => isLoading = true);

    try {
      // 1. Makanan
      final foodResponse = await http.get(
        Uri.parse('$apiUrl/foods?bmi=$selectedBMI'),
      );
      // 2. Olahraga
      final exerciseResponse = await http.get(
        Uri.parse('$apiUrl/exercises?bmi=$selectedBMI'),
      );
      // 3. Air
      final waterResponse = await http.get(
        Uri.parse('$apiUrl/water?bmi=$selectedBMI'),
      );
      // 4. Tidur
      final sleepResponse = await http.get(
        Uri.parse('$apiUrl/sleep?bmi=$selectedBMI'),
      );

      if (foodResponse.statusCode == 200 &&
          exerciseResponse.statusCode == 200 &&
          waterResponse.statusCode == 200 &&
          sleepResponse.statusCode == 200) {
        final foodData = jsonDecode(foodResponse.body);
        final exerciseData = jsonDecode(exerciseResponse.body);

        setState(() {
          foodLowCalorie = foodData['low_calorie'] ?? [];
          foodBalanced = foodData['balanced'] ?? [];
          foodHighCalorie = foodData['high_calorie'] ?? [];

          exercises = exerciseData ?? [];
          waterRecommendation = jsonDecode(
            waterResponse.body,
          )['recommendation'];
          sleepRecommendation = jsonDecode(
            sleepResponse.body,
          )['recommendation'];
          isLoading = false;
        });
      } else {
        setState(() => isLoading = false);
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Gagal mengambil data dari server')),
        );
      }
    } catch (e) {
      setState(() => isLoading = false);
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text('Error: $e')));
    }
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Rekomendasi Pola Hidup'),
        backgroundColor: const Color(0xFF1A1A1A),
        bottom: TabBar(
          controller: _tabController,
          labelColor: const Color(0xFF00BFA5),
          unselectedLabelColor: Colors.grey,
          indicatorColor: const Color(0xFF00BFA5),
          tabs: const [
            Tab(text: 'Makanan'),
            Tab(text: 'Olahraga'),
            Tab(text: 'Minum'),
            Tab(text: 'Tidur'),
          ],
        ),
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(16.0),
            child: DropdownButtonFormField<String>(
              value: selectedBMI,
              decoration: const InputDecoration(
                labelText: 'Status BMI Anda',
                prefixIcon: Icon(Icons.fitness_center),
              ),
              items: const [
                DropdownMenuItem(
                  value: 'kurus',
                  child: Text('Kurus (Underweight)'),
                ),
                DropdownMenuItem(value: 'normal', child: Text('Normal')),
                DropdownMenuItem(
                  value: 'overweight',
                  child: Text('Overweight'),
                ),
                DropdownMenuItem(
                  value: 'obesitas',
                  child: Text('Obesitas (Obese)'),
                ),
              ],
              onChanged: (value) {
                setState(() => selectedBMI = value!);
                fetchAllRecommendations();
              },
            ),
          ),
          Expanded(
            child: isLoading
                ? const Center(child: CircularProgressIndicator())
                : TabBarView(
                    controller: _tabController,
                    children: [
                      _buildFoodTab(),
                      _buildExerciseTab(),
                      _buildWaterTab(),
                      _buildSleepTab(),
                    ],
                  ),
          ),
        ],
      ),
    );
  }

  Widget _buildFoodTab() {
    List<dynamic> foods = [];
    Color color = Colors.white;
    String title = '';

    if (selectedBMI == 'overweight' || selectedBMI == 'obesitas') {
      foods = foodLowCalorie;
      color = Colors.green;
      title = 'Makanan Rendah Kalori';
    } else if (selectedBMI == 'normal') {
      foods = foodBalanced;
      color = Colors.blue;
      title = 'Makanan Seimbang';
    } else if (selectedBMI == 'kurus') {
      foods = foodHighCalorie;
      color = Colors.orange;
      title = 'Makanan Tinggi Kalori';
    }

    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.bold,
              color: color,
            ),
          ),
          const SizedBox(height: 16),
          SizedBox(
            height: 200,
            child: ListView.builder(
              scrollDirection: Axis.horizontal,
              itemCount: foods.length,
              itemBuilder: (context, index) {
                final food = foods[index];
                return Container(
                  width: 160,
                  margin: const EdgeInsets.only(right: 12),
                  child: Card(
                    color: Colors.grey[900],
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Padding(
                      padding: const EdgeInsets.all(12),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            food['name'],
                            style: const TextStyle(
                              color: Colors.white,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            '${food['calories_per_100g']} kcal/100g',
                            style: TextStyle(color: color),
                          ),
                          Text(
                            'P: ${food['protein']}g, K: ${food['carbs']}g, L: ${food['fat']}g',
                            style: const TextStyle(
                              color: Colors.grey,
                              fontSize: 12,
                            ),
                          ),
                          Text(
                            food['meal_type'],
                            style: const TextStyle(
                              color: Colors.grey,
                              fontSize: 12,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildExerciseTab() {
    if (exercises.isEmpty) {
      return const Center(
        child: Text(
          'Tidak ada rekomendasi olahraga',
          style: TextStyle(color: Colors.grey),
        ),
      );
    }

    return ListView.builder(
      padding: const EdgeInsets.all(16),
      itemCount: exercises.length,
      itemBuilder: (context, index) {
        final exercise = exercises[index];
        return Card(
          color: Colors.grey[900],
          margin: const EdgeInsets.only(bottom: 8),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
          child: ListTile(
            leading: const Icon(Icons.fitness_center, color: Color(0xFF00BFA5)),
            title: Text(
              exercise['name'],
              style: const TextStyle(color: Colors.white),
            ),
            subtitle: Text(
              exercise['description'],
              style: const TextStyle(color: Colors.grey),
            ),
          ),
        );
      },
    );
  }

  Widget _buildWaterTab() {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Text(
        waterRecommendation,
        style: const TextStyle(color: Colors.white),
      ),
    );
  }

  Widget _buildSleepTab() {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Text(
        sleepRecommendation,
        style: const TextStyle(color: Colors.white),
      ),
    );
  }
}
