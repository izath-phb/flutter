import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../services/api_service.dart';
import 'feedback_screen.dart';

class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key});

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  Map<String, dynamic>? profile;
  String accessToken = '';
  bool loading = true;

  @override
  void initState() {
    super.initState();
    _loadProfile();
  }

  Future<void> _loadProfile() async {
    final prefs = await SharedPreferences.getInstance();
    accessToken = prefs.getString('access_token') ?? '';

    if (accessToken.isEmpty) {
      setState(() => loading = false);
      return;
    }

    try {
      final data = await ApiService.getProfile(accessToken);

      setState(() {
        profile = data;
        loading = false;
      });
    } catch (e) {
      setState(() => loading = false);
    }
  }

  Future<void> _logout(BuildContext context) async {
    await FirebaseAuth.instance.signOut();
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove('access_token');
    Navigator.pushReplacementNamed(context, '/login');
  }

  @override
  Widget build(BuildContext context) {
    if (loading) {
      return const Center(child: CircularProgressIndicator());
    }

    final latestBmi = profile?['latest_bmi'];

    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        children: [
          const SizedBox(height: 20),

          const CircleAvatar(
            radius: 60,
            backgroundColor: Color(0xFF00BFA5),
            child: Icon(Icons.person, size: 60, color: Colors.white),
          ),

          const SizedBox(height: 20),

          /// ✅ NAMA PENGGUNA (FIX)
          Text(
            profile?['name'] ?? 'Nama Pengguna',
            style: const TextStyle(
              fontSize: 24,
              fontWeight: FontWeight.bold,
              color: Colors.white,
            ),
          ),

          const SizedBox(height: 30),

          Card(
            color: Colors.grey[900],
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(12),
            ),
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                children: [
                  ListTile(
                    leading: const Icon(Icons.email, color: Color(0xFF00BFA5)),
                    title: const Text(
                      'Email',
                      style: TextStyle(color: Colors.grey),
                    ),
                    subtitle: Text(
                      profile?['email'] ?? '-',
                      style: const TextStyle(color: Colors.white),
                    ),
                  ),
                  const Divider(color: Colors.grey),

                  /// ✅ UMUR (FIX PATH)
                  ListTile(
                    leading: const Icon(Icons.cake, color: Color(0xFF00BFA5)),
                    title: const Text(
                      'Umur',
                      style: TextStyle(color: Colors.grey),
                    ),
                    subtitle: Text(
                      latestBmi != null && latestBmi['age'] != null
                          ? '${latestBmi['age']} tahun'
                          : '-',
                      style: const TextStyle(color: Colors.white),
                    ),
                  ),
                ],
              ),
            ),
          ),

          const SizedBox(height: 30),

          SizedBox(
            width: double.infinity,
            child: ElevatedButton.icon(
              icon: const Icon(Icons.feedback),
              label: const Text('Berikan Feedback'),
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.grey[800],
                foregroundColor: Colors.white,
              ),
              onPressed: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(builder: (_) => const FeedbackScreen()),
                );
              },
            ),
          ),

          const SizedBox(height: 16),

          SizedBox(
            width: double.infinity,
            child: ElevatedButton.icon(
              icon: const Icon(Icons.logout),
              label: const Text('Logout'),
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.red,
                foregroundColor: Colors.white,
              ),
              onPressed: () => _logout(context),
            ),
          ),
        ],
      ),
    );
  }
}
