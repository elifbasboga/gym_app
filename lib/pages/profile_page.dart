import 'package:flutter/material.dart';

class ProfilePage extends StatelessWidget {
  const ProfilePage({super.key});

  @override
  Widget build(BuildContext context) {
    // Örnek kullanıcı bilgileri
    final String firstName = "Fatma";
    final String lastName = "Yılmaz";
    final String tcNo = "12345678901";
    final int birthYear = 2003;
    final String gender = "Female"; // Cinsiyet
    final String userType = "Student"; // Öğrenci, Personel, Kurum Dışı
    final String profileImage = "assets/images/profile.jpg"; // Profil resmi
    final String isActive = "Active"; // Üyelik durumu
    final String packageType = "Internal Student 1 Month";
    final String packageStartDate = "01/11/2025"; // Paket başlangıç tarihi
    final String packageEndDate = "30/11/2025";   // Paket bitiş tarihi

    return Scaffold(
      backgroundColor: const Color(0xFF1E2631), // 🌑 koyu arka plan
      appBar: AppBar(
        backgroundColor: const Color(0xFF1E2631),
        title: const Text(
          "Profile",
          style: TextStyle(color: Color(0xFFF2AB44)), // başlık sarı
        ),
        iconTheme: const IconThemeData(color: Color(0xFFF2AB44)),
      ),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: ListView(
          children: [
            // Profil Foto
            CircleAvatar(
              radius: 60,
              backgroundImage: AssetImage(profileImage),
            ),
            const SizedBox(height: 20),

            // Kullanıcı Bilgileri
            _buildInfoTile(Icons.person, "$firstName $lastName", "Full Name"),
            _buildInfoTile(Icons.badge, tcNo, "National ID"),
            _buildInfoTile(Icons.cake, "$birthYear", "Birth Date"),
            _buildInfoTile(Icons.male, gender, "Gender"),
            _buildInfoTile(Icons.school, userType, "Member Type"),
            _buildInfoTile(Icons.add_reaction_rounded, isActive, "Situations"),
            _buildInfoTile(Icons.account_tree, packageType, "Package Type"),
            _buildInfoTile(Icons.calendar_month, packageStartDate, "Package Start Date"),
            _buildInfoTile(Icons.calendar_month_outlined, packageEndDate, "Package End Date"),
          ],
        ),
      ),
    );
  }

  // 🔹 Bilgi satırlarını sadeleştiren yardımcı widget
  Widget _buildInfoTile(IconData icon, String title, String subtitle) {
    return ListTile(
      leading: Icon(icon, color: const Color(0xFFF2AB44)),
      title: Text(
        title,
        style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
      ),
      subtitle: Text(
        subtitle,
        style: TextStyle(color: Colors.grey.shade400),
      ),
    );
  }
}
