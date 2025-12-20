import 'package:flutter/material.dart';
import 'package:fl_chart/fl_chart.dart';
import 'package:gym_app/pages/profile_page.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:gym_app/services/member_service.dart';
import 'login_page.dart';
import 'membership_page.dart';

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  String selectedCategory = "Cardio";
  String? _memberName;
  int? _remainingDays;
  bool _loadingWelcome = true;
  int maleCount = 0;
  int femaleCount = 0;
  bool loadingGenderData = true;

  final Map<String, List<Map<String, String>>> equipmentData = {
    "Cardio": [
      {"name": "Treadmill", "status": "Active", "image": "assets/images/treadmill.jpg"},
      {"name": "Elliptical Bike", "status": "In Use", "image": "assets/images/eliptical_bike.jpg"},
      {"name": "Rowing Machine", "status": "Available", "image": "assets/images/rowing_machine.jpg"},
    ],
    "Weight": [
      {"name": "Bench Press", "status": "Active", "image": "assets/images/bench_press.jpg"},
      {"name": "Leg Press", "status": "Available", "image": "assets/images/leg_press.jpg"},
      {"name": "Dumbbells Set", "status": "In Use", "image": "assets/images/dumbbells.jpg"},
    ],
    "Functional Area": [
      {"name": "Resistance Bands", "status": "Available", "image": "assets/images/resistance_bands.jpg"},
      {"name": "Kettlebell", "status": "Active", "image": "assets/images/kettlebell.jpg"},
      {"name": "Glute Machine", "status": "Maintenance", "image": "assets/images/glute_machine.jpg"},
    ],
  };

  @override
  void initState() {
    super.initState();
    _loadWelcome();
    _loadGenderDistribution();
  }

  Future<void> _loadWelcome() async {
    try {
      final ms = MemberService();
      final member = await ms.getMemberForCurrentUser();
      String? name;
      int? days;
      if (member != null) {
        name = member.fullName.isNotEmpty ? member.fullName : null;
        days = member.remainingDays;
      }
      // fallback: auth user email'in @ öncesi
      name ??= Supabase.instance.client.auth.currentUser?.email?.split('@').first;
      setState(() {
        _memberName = name;
        _remainingDays = days;
        _loadingWelcome = false;
      });
    } catch (_) {
      setState(() {
        _loadingWelcome = false;
      });
    }
  }

  Future<void> _loadGenderDistribution() async {
    try {
      final client = Supabase.instance.client;
      final activeRecords = await client
          .from('entryexitrecords')
          .select('nationalid')
          .filter('exittimestamp', 'is', null);

      if (activeRecords.isEmpty) {
        setState(() {
          maleCount = 0;
          femaleCount = 0;
          loadingGenderData = false;
        });
        return;
      }

      final nationalIds = (activeRecords as List)
          .map((r) => r['nationalid'] as String)
          .toList();

      final members = await client
          .from('members')
          .select('gender, nationalid')
          .inFilter('nationalid', nationalIds);

      int male = 0;
      int female = 0;
      for (var member in members as List) {
        final gender = (member['gender'] as String?)?.toUpperCase();
        if (gender == 'M' || gender == 'MALE') {
          male++;
        } else if (gender == 'F' || gender == 'FEMALE') {
          female++;
        }
      }

      setState(() {
        maleCount = male;
        femaleCount = female;
        loadingGenderData = false;
      });
    } catch (e) {
      setState(() {
        loadingGenderData = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF1E2631), // 🔹 arka plan koyu renk
      appBar: AppBar(
        backgroundColor: const Color(0xFFF2AB44), // 🔹 sarı app bar
        title: const Text(
          "IKC Fitness Dashboard",
          style: TextStyle(color: Color(0xFF1E2631), fontWeight: FontWeight.bold),
        ),
        actions: [
          IconButton(
            onPressed: () {
              Navigator.pushReplacement(
                context,
                MaterialPageRoute(builder: (context) => const LoginPage()),
              );
            },
            icon: const Icon(Icons.logout, color: Color(0xFF1E2631)), // 🔹 sarı tema uyumlu
          ),
        ],
      ),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: ListView(
          children: [
            // 🧍 Welcome Card
            Card(
              color: const Color(0xFFF2AB44), // 💛 Sarı kart
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
              elevation: 4,
              child: ListTile(
                onTap: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(builder: (context) => const ProfilePage()),
                  );
                },
                leading: const CircleAvatar(
                  backgroundColor: Color(0xFF1E2631),
                  child: Icon(Icons.person, color: Colors.white),
                ),
                title: Text(
                  _loadingWelcome
                      ? "Welcome"
                      : (_memberName != null ? "Welcome, ${_memberName!}!" : "Welcome"),
                  style: const TextStyle(color: Color(0xFF1E2631), fontWeight: FontWeight.bold),
                ),
                subtitle: Text(
                  _remainingDays != null
                      ? "Active Member • $_remainingDays days left"
                      : "",
                  style: const TextStyle(color: Color(0xFF1E2631)),
                ),
              ),
            ),

            const SizedBox(height: 20),

            _buildHourlyOccupancyChart(),
            const SizedBox(height: 20),

            _buildGenderChart(),
            const SizedBox(height: 20),

            _buildEquipmentSection(),
            const SizedBox(height: 20),

            // 🔹 Membership Button
            SizedBox(
              width: double.infinity,
              height: 50,
              child: FilledButton.icon(
                style: FilledButton.styleFrom(
                  backgroundColor: const Color(0xFFF2AB44),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                ),
                onPressed: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(builder: (context) => const MembershipPage()),
                  );
                },
                icon: const Icon(Icons.card_membership, color: Color(0xFF1E2631)),
                label: const Text(
                  "View Membership Packages",
                  style: TextStyle(
                    color: Color(0xFF1E2631),
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  // 📈 Hourly Occupancy Chart
  Widget _buildHourlyOccupancyChart() {
    return Card(
      color: Colors.white,
      elevation: 4,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              "Hourly Gym Occupancy",
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 16),
            SizedBox(
              height: 200,
              child: LineChart(
                LineChartData(
                  gridData: FlGridData(show: true),
                  borderData: FlBorderData(show: true),
                  titlesData: FlTitlesData(
                    leftTitles: AxisTitles(
                      sideTitles: SideTitles(
                        showTitles: true,
                        reservedSize: 30,
                        getTitlesWidget: (value, meta) {
                          return Text("${value.toInt()}%");
                        },
                      ),
                    ),
                    bottomTitles: AxisTitles(
                      sideTitles: SideTitles(
                        showTitles: true,
                        reservedSize: 28,
                        getTitlesWidget: (value, meta) {
                          switch (value.toInt()) {
                            case 6:
                              return const Text("06:00");
                            case 9:
                              return const Text("09:00");
                            case 12:
                              return const Text("12:00");
                            case 15:
                              return const Text("15:00");
                            case 18:
                              return const Text("18:00");
                            case 21:
                              return const Text("21:00");
                          }
                          return const SizedBox.shrink();
                        },
                      ),
                    ),
                  ),
                  lineBarsData: [
                    LineChartBarData(
                      isCurved: true,
                      color: const Color(0xFFF2AB44), // 💛 Sarı çizgi
                      barWidth: 4,
                      dotData: FlDotData(show: true),
                      spots: [
                        FlSpot(6, 20),
                        FlSpot(9, 70),
                        FlSpot(12, 60),
                        FlSpot(15, 85),
                        FlSpot(18, 90),
                        FlSpot(21, 50),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  // 🧍‍♂️ Gender Distribution Chart
  Widget _buildGenderChart() {
    return Card(
      color: Colors.white,
      elevation: 4,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              "Gender Distribution",
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 16),
            if (loadingGenderData)
              const Center(child: CircularProgressIndicator())
            else if (maleCount == 0 && femaleCount == 0)
              const Center(
                child: Text(
                  "No active members in gym",
                  style: TextStyle(color: Colors.grey),
                ),
              )
            else
              SizedBox(
                height: 200,
                child: PieChart(
                  PieChartData(
                    sectionsSpace: 4,
                    centerSpaceRadius: 40,
                    sections: [
                      PieChartSectionData(
                        color: const Color(0xFF01579B),
                        value: maleCount.toDouble(),
                        title:
                            "Male\n${((maleCount / (maleCount + femaleCount)) * 100).toStringAsFixed(0)}%",
                        radius: 65,
                        titleStyle: const TextStyle(
                          color: Colors.white,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      PieChartSectionData(
                        color: const Color(0xFFF06292),
                        value: femaleCount.toDouble(),
                        title:
                            "Female\n${((femaleCount / (maleCount + femaleCount)) * 100).toStringAsFixed(0)}%",
                        radius: 65,
                        titleStyle: const TextStyle(
                          color: Colors.white,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }

  // 🏋️ Equipment Section
  Widget _buildEquipmentSection() {
    final categories = ["Cardio", "Weight", "Functional Area"];
    final currentEquipments = equipmentData[selectedCategory]!;

    return Card(
      color: Colors.white,
      elevation: 4,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              "Gym Equipment",
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 10),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceEvenly,
              children: categories.map((category) {
                final isSelected = selectedCategory == category;
                return GestureDetector(
                  onTap: () {
                    setState(() {
                      selectedCategory = category;
                    });
                  },
                  child: AnimatedContainer(
                    duration: const Duration(milliseconds: 200),
                    padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                    decoration: BoxDecoration(
                      color: isSelected
                          ? const Color(0xFFF2AB44) // 💛 seçili sarı
                          : Colors.grey.shade300,
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Text(
                      category,
                      style: TextStyle(
                        color: isSelected ? const Color(0xFF1E2631) : Colors.black87,
                        fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
                      ),
                    ),
                  ),
                );
              }).toList(),
            ),
            const SizedBox(height: 20),

            Column(
              children: currentEquipments
                  .map((eq) => _buildEquipmentRow(
                eq["name"]!,
                eq["status"]!,
                eq["image"]!,
              ))
                  .toList(),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildEquipmentRow(String name, String status, String imagePath) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8.0),
      child: Row(
        children: [
          ClipRRect(
            borderRadius: BorderRadius.circular(10),
            child: Image.asset(
              imagePath,
              width: 60,
              height: 60,
              fit: BoxFit.cover,
            ),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  name,
                  style: const TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: 16,
                  ),
                ),
                Text(
                  status,
                  style: const TextStyle(color: Colors.grey),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
