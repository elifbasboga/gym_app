import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:fl_chart/fl_chart.dart';
import 'login_page.dart';
import 'admin_members_page.dart';
import 'admin_packages_page.dart';

class HomePage2 extends StatefulWidget {
  const HomePage2({super.key});

  @override
  State<HomePage2> createState() => _HomePage2State();
}

class _HomePage2State extends State<HomePage2> {
  String selectedCategory = "Cardio";
  int maleCount = 0;
  int femaleCount = 0;
  bool loadingGenderData = true;

  final Map<String, List<Map<String, String>>> equipmentData = {
    "Cardio": [
      {"name": "Treadmill", "status": "Active"},
      {"name": "Elliptical Bike", "status": "In Use"},
      {"name": "Rowing Machine", "status": "Active"},
    ],
    "Weight": [
      {"name": "Bench Press", "status": "Active"},
      {"name": "Leg Press", "status": "Active"},
      {"name": "Dumbbells Set", "status": "In Use"},
    ],
    "Functional Area": [
      {"name": "Resistance Bands", "status": "Active"},
      {"name": "Kettlebell", "status": "Active"},
      {"name": "Glute Machine", "status": "Maintenance"},
    ],
  };

  final List<String> statusOptions = ["Active", "In Use", "Maintenance", "Broken"];
  final List<String> categories = ["Cardio", "Weight", "Functional Area"];

  // Yeni ekipman ekleme için controller ve seçili kategori
  final TextEditingController _newEquipmentController = TextEditingController();
  String newEquipmentCategory = "Cardio";

  @override
  void initState() {
    super.initState();
    _loadGenderDistribution();
  }

  Future<void> _loadGenderDistribution() async {
    try {
      // Salonda şu an olanları bul (exittimestamp NULL)
      final activeRecords = await Supabase.instance.client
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

      // National ID'lerden gender bilgisini al
      final nationalIds = (activeRecords as List)
          .map((r) => r['nationalid'] as String)
          .toList();

      final members = await Supabase.instance.client
          .from('members')
          .select('gender')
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
     debugPrint('Error loading gender distribution: $e');
      setState(() {
        loadingGenderData = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final currentEquipments = equipmentData[selectedCategory]!;

    return Scaffold(
      backgroundColor: const Color(0xFF1E2631),
      appBar: AppBar(
        backgroundColor: const Color(0xFF1E2631),
        title: const Text(
          "Admin Dashboard",
          style: TextStyle(color: Color(0xFFF2AB44)),
        ),
        iconTheme: const IconThemeData(color: Color(0xFFF2AB44)),
        actions: [
          IconButton(
            icon: const Icon(Icons.people, color: Color(0xFFF2AB44)),
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(builder: (context) => const AdminMembersPage()),
              );
            },
            tooltip: 'Manage Members',
          ),
          IconButton(
            icon: const Icon(Icons.card_membership, color: Color(0xFFF2AB44)),
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(builder: (context) => const AdminPackagesPage()),
              );
            },
            tooltip: 'Manage Packages',
          ),
          IconButton(
            icon: const Icon(Icons.logout, color: Color(0xFFF2AB44)),
            onPressed: () async {
              // Supabase'den çıkış yap
              await Supabase.instance.client.auth.signOut();
              if (!context.mounted) return;
              // Login sayfasına dön
              Navigator.pushAndRemoveUntil(
                context,
                MaterialPageRoute(builder: (context) => const LoginPage()),
                (route) => false,
              );
            },
          )
        ],
      ),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: ListView(
          children: [
            const Text(
              "Manage Gym Equipment",
              style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: Colors.white),
            ),
            const SizedBox(height: 16),

            // Kategori Seçim Butonları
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
                  child: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                    decoration: BoxDecoration(
                      color: isSelected ? const Color(0xFFF2AB44) : Colors.grey[800],
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Text(
                      category,
                      style: TextStyle(
                        color: isSelected ? const Color(0xFF1E2631) : Colors.white,
                        fontWeight: isSelected ? FontWeight.bold : null,
                      ),
                    ),
                  ),
                );
              }).toList(),
            ),
            const SizedBox(height: 20),

            // --- Yeni Ekipman Ekleme Bölümü ---
            Card(
              color: const Color(0xFF2A3847),
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      "Add New Equipment",
                      style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 16),
                    ),
                    const SizedBox(height: 10),
                    TextField(
                      controller: _newEquipmentController,
                      style: const TextStyle(color: Colors.white),
                      decoration: InputDecoration(
                        labelText: "Equipment Name",
                        labelStyle: const TextStyle(color: Colors.grey),
                        enabledBorder: OutlineInputBorder(
                          borderSide: const BorderSide(color: Colors.grey),
                          borderRadius: BorderRadius.circular(10),
                        ),
                        focusedBorder: OutlineInputBorder(
                          borderSide: const BorderSide(color: Color(0xFFF2AB44)),
                          borderRadius: BorderRadius.circular(10),
                        ),
                      ),
                    ),
                    const SizedBox(height: 10),
                    DropdownButtonFormField<String>(
                      initialValue: newEquipmentCategory,
                      dropdownColor: const Color(0xFF2A3847),
                      decoration: const InputDecoration(
                        labelText: "Category",
                        labelStyle: TextStyle(color: Colors.grey),
                        enabledBorder: OutlineInputBorder(
                          borderSide: BorderSide(color: Colors.grey),
                        ),
                      ),
                      items: categories
                          .map((cat) => DropdownMenuItem(
                        value: cat,
                        child: Text(cat, style: const TextStyle(color: Colors.white)),
                      ))
                          .toList(),
                      onChanged: (value) {
                        setState(() {
                          newEquipmentCategory = value!;
                        });
                      },
                    ),
                    const SizedBox(height: 10),
                    SizedBox(
                      width: double.infinity,
                      height: 45,
                      child: ElevatedButton(
                        style: ElevatedButton.styleFrom(
                          backgroundColor: const Color(0xFFF2AB44),
                        ),
                        onPressed: () {
                          String name = _newEquipmentController.text.trim();
                          if (name.isNotEmpty) {
                            setState(() {
                              equipmentData[newEquipmentCategory]!.add({"name": name, "status": "Active"});
                              _newEquipmentController.clear();
                              selectedCategory = newEquipmentCategory;
                            });
                          }
                        },
                        child: const Text(
                          "Add Equipment",
                          style: TextStyle(color: Color(0xFF1E2631), fontWeight: FontWeight.bold),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),

            const SizedBox(height: 20),

            // Ekipman Listesi
            Column(
              children: currentEquipments.map((eq) {
                return Card(
                  color: const Color(0xFF2A3847),
                  child: ListTile(
                    title: Text(eq["name"]!, style: const TextStyle(color: Colors.white)),
                    trailing: DropdownButton<String>(
                      dropdownColor: const Color(0xFF2A3847),
                      value: eq["status"],
                      items: statusOptions
                          .map((status) => DropdownMenuItem(
                        value: status,
                        child: Text(status, style: const TextStyle(color: Colors.white)),
                      ))
                          .toList(),
                      onChanged: (newStatus) {
                        setState(() {
                          eq["status"] = newStatus!;
                        });
                      },
                    ),
                  ),
                );
              }).toList(),
            ),

            const SizedBox(height: 20),
            const Divider(color: Colors.grey),
            const SizedBox(height: 20),

            // -------------------- Reports --------------------
            const Text(
              "Reports (Hourly Occupancy & Gender Distribution)",
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Colors.white),
            ),
            const SizedBox(height: 20),
            Card(
              color: const Color(0xFF2A3847),
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
              elevation: 4,
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: const [
                    Text("Hourly Occupancy",
                        style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: Colors.white)),
                    SizedBox(height: 8),
                    Text("08:00 - 09:00 → 25%", style: TextStyle(color: Colors.white)),
                    Text("09:00 - 10:00 → 45%", style: TextStyle(color: Colors.white)),
                    Text("10:00 - 11:00 → 60%", style: TextStyle(color: Colors.white)),
                    Text("11:00 - 12:00 → 55%", style: TextStyle(color: Colors.white)),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 20),
            Card(
              color: const Color(0xFF2A3847),
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
              elevation: 4,
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text("Gender Distribution (Currently in Gym)",
                        style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: Colors.white)),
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
                        child: Row(
                          children: [
                            Expanded(
                              flex: 2,
                              child: PieChart(
                                PieChartData(
                                  sections: [
                                    PieChartSectionData(
                                      value: maleCount.toDouble(),
                                      title: '${((maleCount / (maleCount + femaleCount)) * 100).toStringAsFixed(0)}%',
                                      color: Colors.blueAccent,
                                      radius: 80,
                                      titleStyle: const TextStyle(
                                        fontSize: 16,
                                        fontWeight: FontWeight.bold,
                                        color: Colors.white,
                                      ),
                                    ),
                                    PieChartSectionData(
                                      value: femaleCount.toDouble(),
                                      title: '${((femaleCount / (maleCount + femaleCount)) * 100).toStringAsFixed(0)}%',
                                      color: Colors.pinkAccent,
                                      radius: 80,
                                      titleStyle: const TextStyle(
                                        fontSize: 16,
                                        fontWeight: FontWeight.bold,
                                        color: Colors.white,
                                      ),
                                    ),
                                  ],
                                  sectionsSpace: 2,
                                  centerSpaceRadius: 40,
                                ),
                              ),
                            ),
                            Expanded(
                              flex: 1,
                              child: Column(
                                mainAxisAlignment: MainAxisAlignment.center,
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Row(
                                    children: [
                                      Container(
                                        width: 16,
                                        height: 16,
                                        decoration: const BoxDecoration(
                                          color: Colors.blueAccent,
                                          shape: BoxShape.circle,
                                        ),
                                      ),
                                      const SizedBox(width: 8),
                                      Text(
                                        'Male: $maleCount',
                                        style: const TextStyle(color: Colors.white),
                                      ),
                                    ],
                                  ),
                                  const SizedBox(height: 8),
                                  Row(
                                    children: [
                                      Container(
                                        width: 16,
                                        height: 16,
                                        decoration: const BoxDecoration(
                                          color: Colors.pinkAccent,
                                          shape: BoxShape.circle,
                                        ),
                                      ),
                                      const SizedBox(width: 8),
                                      Text(
                                        'Female: $femaleCount',
                                        style: const TextStyle(color: Colors.white),
                                      ),
                                    ],
                                  ),
                                ],
                              ),
                            ),
                          ],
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
}
