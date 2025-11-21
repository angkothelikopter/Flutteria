import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';

class ProfilePage extends StatelessWidget {
  const ProfilePage({super.key});

  Future<void> openLink(String url) async {
    final uri = Uri.parse(url);
    if (!await launchUrl(uri, mode: LaunchMode.externalApplication)) {
      throw "Could not launch $url";
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF0A0A0A),
      appBar: AppBar(
        backgroundColor: Colors.black,
        title: const Text("Developer Profile"),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            // Avatar
            Center(
              child: CircleAvatar(
                radius: 70,
                backgroundImage: NetworkImage(
                  "https://i.ibb.co/qNv7qVJ/default-avatar.png", // ganti sesuai foto profil
                ),
              ),
            ),

            const SizedBox(height: 20),

            // Name
            const Text(
              "Ronald Reà",
              style: TextStyle(
                fontSize: 26,
                fontWeight: FontWeight.bold,
                color: Colors.white,
              ),
            ),

            const SizedBox(height: 8),

            // Subtitle
            Text(
              "Indie Mobile Developer • Flutter Enthusiast",
              style: TextStyle(
                fontSize: 16,
                color: Colors.white.withOpacity(0.7),
              ),
              textAlign: TextAlign.center,
            ),

            const SizedBox(height: 20),

            // Description box
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: Colors.white.withOpacity(0.05),
                borderRadius: BorderRadius.circular(12),
                border: Border.all(
                  color: Colors.white.withOpacity(0.1),
                ),
              ),
              child: const Text(
                "Pengembang aplikasi Flutter dan backend enthusiast "
                "yang fokus pada membangun aplikasi classic movies "
                "dengan tampilan dark UI modern.\n\n"
                "Menikmati coding, desain UI minimalis, dan eksplorasi teknologi baru.",
                style: TextStyle(
                  color: Colors.white70,
                  fontSize: 15,
                  height: 1.5,
                ),
                textAlign: TextAlign.center,
              ),
            ),

            const SizedBox(height: 25),

            // Website button
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: () => openLink("https://yourwebsite.com"),
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.redAccent,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                  padding: const EdgeInsets.symmetric(vertical: 14),
                ),
                child: const Text(
                  "Kunjungi Website Profil",
                  style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                ),
              ),
            ),

            const SizedBox(height: 20),

            // Social media buttons
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceEvenly,
              children: [
                profileIcon(
                  icon: Icons.web,
                  label: "Portfolio",
                  onTap: () => openLink("https://yourwebsite.com"),
                ),
                profileIcon(
                  icon: Icons.code,
                  label: "GitHub",
                  onTap: () => openLink("https://github.com/"),
                ),
                profileIcon(
                  icon: Icons.facebook,
                  label: "Facebook",
                  onTap: () => openLink("https://facebook.com/"),
                ),
              ],
            ),

            const SizedBox(height: 40),
          ],
        ),
      ),
    );
  }

  // Widget kecil untuk icon sosial
  Widget profileIcon({required IconData icon, required String label, required Function() onTap}) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(12),
      child: Column(
        children: [
          Container(
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: Colors.white.withOpacity(0.08),
              shape: BoxShape.circle,
            ),
            child: Icon(icon, size: 30, color: Colors.white70),
          ),
          const SizedBox(height: 8),
          Text(
            label,
            style: const TextStyle(color: Colors.white70, fontSize: 12),
          ),
        ],
      ),
    );
  }
}
