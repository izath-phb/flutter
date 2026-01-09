import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../services/api_service.dart';

class FeedbackScreen extends StatefulWidget {
  const FeedbackScreen({super.key});

  @override
  State<FeedbackScreen> createState() => _FeedbackScreenState();
}

class _FeedbackScreenState extends State<FeedbackScreen> {
  final TextEditingController feedbackController = TextEditingController();

  bool _loading = false;
  int _rating = 5; // ⭐ default
  String _feedbackType = 'application';

  // ==========================
  // SUBMIT FEEDBACK
  // ==========================
  Future<void> _submitFeedback() async {
    if (feedbackController.text.trim().isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Feedback tidak boleh kosong')),
      );
      return;
    }

    setState(() => _loading = true);

    final prefs = await SharedPreferences.getInstance();
    final token = prefs.getString('access_token') ?? '';

    if (token.isEmpty) {
      setState(() => _loading = false);
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Token tidak ditemukan, silakan login')),
      );
      return;
    }

    try {
      final success = await ApiService.submitFeedback(
        token: token,
        rating: _rating,
        feedbackType: _feedbackType,
        comment: feedbackController.text.trim(),
      );

      if (success) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Feedback berhasil dikirim')),
        );
        feedbackController.clear();
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Gagal mengirim feedback')),
        );
      }
    } catch (e) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text('Terjadi kesalahan: $e')));
    } finally {
      setState(() => _loading = false);
    }
  }

  @override
  void dispose() {
    feedbackController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Feedback'), centerTitle: true),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const Text(
              'Kami menghargai masukan Anda',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),

            const SizedBox(height: 16),

            // ==========================
            // RATING
            // ==========================
            const Text('Rating'),
            Row(
              children: List.generate(5, (index) {
                final star = index + 1;
                return IconButton(
                  icon: Icon(
                    Icons.star,
                    color: _rating >= star ? Colors.amber : Colors.grey,
                  ),
                  onPressed: () {
                    setState(() => _rating = star);
                  },
                );
              }),
            ),

            const SizedBox(height: 12),

            // ==========================
            // FEEDBACK TYPE
            // ==========================
            const Text('Kategori Feedback'),
            DropdownButtonFormField<String>(
              value: _feedbackType,
              items: const [
                DropdownMenuItem(value: 'application', child: Text('Aplikasi')),
                DropdownMenuItem(value: 'chatbot', child: Text('Chatbot')),
                DropdownMenuItem(
                  value: 'recommendation',
                  child: Text('Rekomendasi'),
                ),
                DropdownMenuItem(
                  value: 'body_detection',
                  child: Text('Deteksi Tubuh'),
                ),
                DropdownMenuItem(
                  value: 'food_detection',
                  child: Text('Deteksi Makanan'),
                ),
              ],
              onChanged: (value) {
                if (value != null) {
                  setState(() => _feedbackType = value);
                }
              },
              decoration: InputDecoration(
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
            ),

            const SizedBox(height: 16),

            // ==========================
            // COMMENT
            // ==========================
            TextField(
              controller: feedbackController,
              maxLines: 5,
              decoration: InputDecoration(
                hintText: 'Tulis feedback Anda...',
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
            ),

            const SizedBox(height: 20),

            ElevatedButton(
              onPressed: _loading ? null : _submitFeedback,
              style: ElevatedButton.styleFrom(
                padding: const EdgeInsets.symmetric(vertical: 14),
                backgroundColor: Colors.teal,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
              child: _loading
                  ? const CircularProgressIndicator(color: Colors.white)
                  : const Text(
                      'Kirim Feedback',
                      style: TextStyle(fontSize: 16, color: Colors.white),
                    ),
            ),
          ],
        ),
      ),
    );
  }
}
