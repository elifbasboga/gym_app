import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import '../services/member_service.dart';

class AdminMembersPage extends StatefulWidget {
  const AdminMembersPage({super.key});

  @override
  State<AdminMembersPage> createState() => _AdminMembersPageState();
}

class _AdminMembersPageState extends State<AdminMembersPage> {
  final _client = Supabase.instance.client;
  final _memberService = MemberService();
  final _searchController = TextEditingController();

  List<Map<String, dynamic>> _members = [];
  List<Map<String, dynamic>> _filtered = [];
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _loadMembers();
    _searchController.addListener(_applyFilter);
  }

  Future<void> _loadMembers() async {
    setState(() => _loading = true);
    final data = await _client
        .from('members')
        .select('id, fullname, nationalid, gender, birthyear, membertype, membershipstatus, remainingdays, packagestartdate, packageenddate, currentpackageid, email, avatar_url')
        .order('fullname');
    _members = List<Map<String, dynamic>>.from(data as List);
    _filtered = _members;
    setState(() => _loading = false);
  }

  void _applyFilter() {
    final q = _searchController.text.trim().toLowerCase();
    if (q.isEmpty) {
      setState(() => _filtered = _members);
      return;
    }
    setState(() {
      _filtered = _members.where((m) {
        final name = (m['fullname'] ?? '').toString().toLowerCase();
        final nid = (m['nationalid'] ?? '').toString().toLowerCase();
        return name.contains(q) || nid.contains(q);
      }).toList();
    });
  }

  Future<void> _editMember(Map<String, dynamic> m) async {
    await showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: const Color(0xFF2A3847),
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(16)),
      ),
      builder: (ctx) {
        return Padding(
          padding: EdgeInsets.only(bottom: MediaQuery.of(ctx).viewInsets.bottom),
          child: _MemberEditForm(member: m, onSaved: (patch) async {
            await _memberService.adminUpdateMember(m['id'] as int, patch);
            Navigator.pop(ctx);
            await _loadMembers();
          }),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF1E2631),
      appBar: AppBar(
        title: const Text('Manage Members', style: TextStyle(color: Color(0xFFF2AB44))),
        backgroundColor: const Color(0xFF1E2631),
        iconTheme: const IconThemeData(color: Color(0xFFF2AB44)),
      ),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            TextField(
              controller: _searchController,
              decoration: const InputDecoration(
                labelText: 'Search by name or ID',
                prefixIcon: Icon(Icons.search),
              ),
            ),
            const SizedBox(height: 12),
            Expanded(
              child: _loading
                  ? const Center(child: CircularProgressIndicator(color: Color(0xFFF2AB44)))
                  : ListView.builder(
                      itemCount: _filtered.length,
                      itemBuilder: (ctx, i) {
                        final m = _filtered[i];
                        return Card(
                          color: const Color(0xFF2A3847),
                          child: ListTile(
                            title: Text(m['fullname'] ?? '-', style: const TextStyle(color: Colors.white)),
                            subtitle: Text('${m['nationalid'] ?? ''} • ${m['membertype'] ?? ''}', style: const TextStyle(color: Colors.white70)),
                            trailing: IconButton(
                              icon: const Icon(Icons.edit, color: Color(0xFFF2AB44)),
                              onPressed: () => _editMember(m),
                            ),
                          ),
                        );
                      },
                    ),
            ),
          ],
        ),
      ),
    );
  }
}

class _MemberEditForm extends StatefulWidget {
  final Map<String, dynamic> member;
  final Future<void> Function(Map<String, dynamic> patch) onSaved;
  const _MemberEditForm({required this.member, required this.onSaved});

  @override
  State<_MemberEditForm> createState() => _MemberEditFormState();
}

class _MemberEditFormState extends State<_MemberEditForm> {
  final _client = Supabase.instance.client;
  late TextEditingController fullname;
  late TextEditingController nationalid;
  String gender = 'U';
  late TextEditingController birthyear;
  String membertype = 'Student';
  String membershipstatus = 'inactive';
  int? currentpackageid;
  DateTime? packagestartdate;
  DateTime? packageenddate;
  int? remainingdays;
  
  List<Map<String, dynamic>> _packages = [];
  bool _loadingPackages = true;

  @override
  void initState() {
    super.initState();
    final m = widget.member;
    fullname = TextEditingController(text: m['fullname']?.toString() ?? '');
    nationalid = TextEditingController(text: m['nationalid']?.toString() ?? '');
    
    final genderRaw = (m['gender']?.toString() ?? 'U').toUpperCase();
    gender = ['M', 'F', 'U'].contains(genderRaw) ? genderRaw : 'U';
    
    birthyear = TextEditingController(text: m['birthyear']?.toString() ?? '2000');
    
    final membertypeRaw = m['membertype']?.toString() ?? 'Student';
    membertype = ['Student', 'External', 'Staff'].contains(membertypeRaw) ? membertypeRaw : 'Student';
    
    final statusRaw = m['membershipstatus']?.toString() ?? 'inactive';
    membershipstatus = ['active', 'inactive', 'passive'].contains(statusRaw) ? statusRaw : 'inactive';
    
    currentpackageid = m['currentpackageid'] as int?;
    packagestartdate = m['packagestartdate'] != null ? DateTime.parse(m['packagestartdate']) : null;
    packageenddate = m['packageenddate'] != null ? DateTime.parse(m['packageenddate']) : null;
    remainingdays = m['remainingdays'] as int?;
    
    _loadPackages();
  }

  Future<void> _loadPackages() async {
    final data = await _client.from('packages').select('packageid, packagename, duration_months').order('packageid');
    _packages = List<Map<String, dynamic>>.from(data as List);
    setState(() => _loadingPackages = false);
  }

  void _calculateDates() {
    if (currentpackageid == null || packagestartdate == null) return;
    
    final pkg = _packages.firstWhere(
      (p) => p['packageid'] == currentpackageid,
      orElse: () => {},
    );
    final durationMonths = pkg['duration_months'] as int? ?? 1;
    
    // Calculate end date
    packageenddate = DateTime(
      packagestartdate!.year,
      packagestartdate!.month + durationMonths,
      packagestartdate!.day,
    );
    
    // Calculate remaining days
    final today = DateTime.now();
    if (packageenddate!.isAfter(today)) {
      remainingdays = packageenddate!.difference(today).inDays;
    } else {
      remainingdays = 0;
    }
    
    setState(() {});
  }

  Future<void> _pickStartDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: packagestartdate ?? DateTime.now(),
      firstDate: DateTime(2000),
      lastDate: DateTime(2100),
    );
    if (picked != null) {
      packagestartdate = picked;
      _calculateDates();
    }
  }

  Future<void> _save() async {
    final patch = <String, dynamic>{
      'fullname': fullname.text.trim(),
      'nationalid': nationalid.text.trim(),
      'gender': gender,
      'birthyear': int.tryParse(birthyear.text.trim()),
      'membertype': membertype,
      'membershipstatus': membershipstatus,
      'currentpackageid': currentpackageid,
      'packagestartdate': packagestartdate?.toIso8601String(),
      'packageenddate': packageenddate?.toIso8601String(),
      'remainingdays': remainingdays,
    };
    await widget.onSaved(patch);
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(16),
      child: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text('Edit Member', style: TextStyle(color: Colors.white, fontSize: 16, fontWeight: FontWeight.bold)),
            const SizedBox(height: 12),
            TextField(
              controller: fullname,
              decoration: const InputDecoration(labelText: 'Full Name', prefixIcon: Icon(Icons.person)),
            ),
            const SizedBox(height: 8),
            TextField(
              controller: nationalid,
              decoration: const InputDecoration(labelText: 'National ID', prefixIcon: Icon(Icons.badge)),
            ),
            const SizedBox(height: 8),
            DropdownButtonFormField<String>(
              value: gender,
              items: const [
                DropdownMenuItem(value: 'M', child: Text('Male')),
                DropdownMenuItem(value: 'F', child: Text('Female')),
                DropdownMenuItem(value: 'U', child: Text('Unspecified')),
              ],
              onChanged: (v) => setState(() => gender = v ?? 'U'),
              decoration: const InputDecoration(labelText: 'Gender', prefixIcon: Icon(Icons.male)),
            ),
            const SizedBox(height: 8),
            TextField(
              controller: birthyear,
              keyboardType: TextInputType.number,
              decoration: const InputDecoration(labelText: 'Birth Year', prefixIcon: Icon(Icons.cake)),
            ),
            const SizedBox(height: 8),
            DropdownButtonFormField<String>(
              value: membertype,
              items: const [
                DropdownMenuItem(value: 'Student', child: Text('Student')),
                DropdownMenuItem(value: 'External', child: Text('External')),
                DropdownMenuItem(value: 'Staff', child: Text('Staff')),
              ],
              onChanged: (v) => setState(() => membertype = v ?? 'Student'),
              decoration: const InputDecoration(labelText: 'Member Type', prefixIcon: Icon(Icons.school)),
            ),
            const SizedBox(height: 8),
            DropdownButtonFormField<String>(
              value: membershipstatus,
              items: const [
                DropdownMenuItem(value: 'active', child: Text('Active')),
                DropdownMenuItem(value: 'inactive', child: Text('Inactive')),
                DropdownMenuItem(value: 'passive', child: Text('Passive')),
              ],
              onChanged: (v) => setState(() => membershipstatus = v ?? 'inactive'),
              decoration: const InputDecoration(labelText: 'Membership Status', prefixIcon: Icon(Icons.verified_user)),
            ),
            const SizedBox(height: 8),
            _loadingPackages
                ? const CircularProgressIndicator()
                : DropdownButtonFormField<int>(
                    value: currentpackageid,
                    items: _packages
                        .map((p) => DropdownMenuItem<int>(
                              value: p['packageid'] as int,
                              child: Text('${p['packageid']}: ${p['packagename']}'),
                            ))
                        .toList(),
                    onChanged: (v) {
                      setState(() => currentpackageid = v);
                      _calculateDates();
                    },
                    decoration: const InputDecoration(labelText: 'Package', prefixIcon: Icon(Icons.card_membership)),
                  ),
            const SizedBox(height: 8),
            ListTile(
              title: Text(
                packagestartdate == null ? 'Start Date: Not set' : 'Start: ${packagestartdate!.toLocal().toString().split(' ').first}',
                style: const TextStyle(color: Colors.white),
              ),
              trailing: IconButton(
                icon: const Icon(Icons.calendar_today, color: Color(0xFFF2AB44)),
                onPressed: _pickStartDate,
              ),
            ),
            ListTile(
              title: Text(
                packageenddate == null ? 'End Date: Not set (auto)' : 'End: ${packageenddate!.toLocal().toString().split(' ').first} (auto)',
                style: const TextStyle(color: Colors.white70),
              ),
              leading: const Icon(Icons.info_outline, color: Colors.grey),
            ),
            ListTile(
              title: Text(
                'Remaining Days: ${remainingdays ?? '—'} (auto)',
                style: const TextStyle(color: Colors.white70),
              ),
              leading: const Icon(Icons.timelapse, color: Colors.grey),
            ),
            const SizedBox(height: 12),
            SizedBox(
              width: double.infinity,
              height: 44,
              child: ElevatedButton(
                style: ElevatedButton.styleFrom(backgroundColor: const Color(0xFFF2AB44)),
                onPressed: _save,
                child: const Text('Save', style: TextStyle(color: Color(0xFF1E2631), fontWeight: FontWeight.bold)),
              ),
            ),
            const SizedBox(height: 8),
          ],
        ),
      ),
    );
  }
}
