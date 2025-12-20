import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class AdminPackagesPage extends StatefulWidget {
  const AdminPackagesPage({super.key});

  @override
  State<AdminPackagesPage> createState() => _AdminPackagesPageState();
}

class _AdminPackagesPageState extends State<AdminPackagesPage> {
  final _client = Supabase.instance.client;
  List<Map<String, dynamic>> _packages = [];
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _loadPackages();
  }

  Future<void> _loadPackages() async {
    setState(() => _loading = true);
    final data = await _client.from('packages').select('*').order('packagename');
    _packages = List<Map<String, dynamic>>.from(data as List);
    setState(() => _loading = false);
  }

  Future<void> _deletePackage(Map<String, dynamic> pkg) async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: const Color(0xFF2A3847),
        title: const Text('Delete Package?', style: TextStyle(color: Colors.white)),
        content: Text(
          'Are you sure you want to delete "${pkg['packagename']}"?\nThis action cannot be undone.',
          style: const TextStyle(color: Colors.white70),
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx, false), child: const Text('Cancel')),
          TextButton(
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text('Delete', style: TextStyle(color: Colors.red)),
          ),
        ],
      ),
    );
    if (confirm == true) {
      try {
        // packages tablosunda packagename ile sil (primary key packagename olabilir)
        await _client.from('packages').delete().eq('packagename', pkg['packagename']);
        await _loadPackages();
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('Package deleted successfully')),
          );
        }
      } catch (e) {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text('Delete error: $e')),
          );
        }
      }
    }
  }

  Future<void> _addOrEditPackage([Map<String, dynamic>? pkg]) async {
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
          child: _PackageForm(
            package: pkg,
            onSaved: (data) async {
              try {
                if (pkg == null) {
                  await _client.from('packages').insert(data);
                } else {
                  // Güncellemede packagename ile eşleştir
                  await _client.from('packages').update(data).eq('packagename', pkg['packagename']);
                }
                Navigator.pop(ctx);
                await _loadPackages();
                if (mounted) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(content: Text(pkg == null ? 'Package added!' : 'Package updated!')),
                  );
                }
              } catch (e) {
                Navigator.pop(ctx);
                if (mounted) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(content: Text('Error: $e')),
                  );
                }
              }
            },
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF1E2631),
      appBar: AppBar(
        title: const Text('Manage Packages', style: TextStyle(color: Color(0xFFF2AB44))),
        backgroundColor: const Color(0xFF1E2631),
        iconTheme: const IconThemeData(color: Color(0xFFF2AB44)),
        actions: [
          IconButton(
            icon: const Icon(Icons.add, color: Color(0xFFF2AB44)),
            onPressed: () => _addOrEditPackage(),
            tooltip: 'Add Package',
          ),
        ],
      ),
      body: _loading
          ? const Center(child: CircularProgressIndicator(color: Color(0xFFF2AB44)))
          : _packages.isEmpty
              ? const Center(child: Text('No packages yet. Add one!', style: TextStyle(color: Colors.white70)))
              : ListView.builder(
                  padding: const EdgeInsets.all(16),
                  itemCount: _packages.length,
                  itemBuilder: (ctx, i) {
                    final p = _packages[i];
                    return Card(
                      color: const Color(0xFF2A3847),
                      margin: const EdgeInsets.only(bottom: 12),
                      child: ListTile(
                        title: Text(p['packagename'] ?? '-', style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
                        subtitle: Text(
                          'ID: ${p['packageid'] ?? '—'} • Type: ${p['orgtype'] ?? ''} • Price: ${p['price'] ?? 0} ${p['currency'] ?? 'TRY'} • Duration: ${p['duration_months'] ?? 0} months',
                          style: const TextStyle(color: Colors.white70),
                        ),
                        trailing: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            IconButton(
                              icon: const Icon(Icons.edit, color: Color(0xFFF2AB44)),
                              onPressed: () => _addOrEditPackage(p),
                            ),
                            IconButton(
                              icon: const Icon(Icons.delete, color: Colors.redAccent),
                              onPressed: () => _deletePackage(p),
                            ),
                          ],
                        ),
                      ),
                    );
                  },
                ),
    );
  }
}

class _PackageForm extends StatefulWidget {
  final Map<String, dynamic>? package;
  final Future<void> Function(Map<String, dynamic> data) onSaved;
  const _PackageForm({this.package, required this.onSaved});

  @override
  State<_PackageForm> createState() => _PackageFormState();
}

class _PackageFormState extends State<_PackageForm> {
  final _formKey = GlobalKey<FormState>();
  late TextEditingController _nameController;
  late TextEditingController _orgtypeController;
  late TextEditingController _priceController;
  late TextEditingController _durationController;
  late TextEditingController _currencyController;

  @override
  void initState() {
    super.initState();
    final p = widget.package;
    _nameController = TextEditingController(text: p?['packagename']?.toString() ?? '');
    _orgtypeController = TextEditingController(text: p?['orgtype']?.toString() ?? '');
    _priceController = TextEditingController(text: p?['price']?.toString() ?? '');
    _durationController = TextEditingController(text: p?['duration_months']?.toString() ?? '');
    _currencyController = TextEditingController(text: p?['currency']?.toString() ?? 'TRY');
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;
    final data = <String, dynamic>{
      'packagename': _nameController.text.trim(),
      'orgtype': _orgtypeController.text.trim(),
      'price': double.tryParse(_priceController.text.trim()) ?? 0.0,
      'duration_months': int.tryParse(_durationController.text.trim()) ?? 1,
      'currency': _currencyController.text.trim(),
    };
    await widget.onSaved(data);
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(16),
      child: Form(
        key: _formKey,
        child: SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                widget.package == null ? 'Add Package' : 'Edit Package',
                style: const TextStyle(color: Colors.white, fontSize: 18, fontWeight: FontWeight.bold),
              ),
              if (widget.package != null)
                Padding(
                  padding: const EdgeInsets.only(top: 8),
                  child: Text(
                    'Package ID: ${widget.package!['packageid'] ?? '—'}',
                    style: const TextStyle(color: Color(0xFFF2AB44), fontSize: 14),
                  ),
                ),
              const SizedBox(height: 16),
              TextFormField(
                controller: _nameController,
                style: const TextStyle(color: Colors.white),
                decoration: const InputDecoration(
                  labelText: 'Package Name',
                  labelStyle: TextStyle(color: Colors.grey),
                  prefixIcon: Icon(Icons.card_membership, color: Color(0xFFF2AB44)),
                  enabledBorder: OutlineInputBorder(borderSide: BorderSide(color: Colors.grey)),
                  focusedBorder: OutlineInputBorder(borderSide: BorderSide(color: Color(0xFFF2AB44))),
                ),
                validator: (v) => v!.isEmpty ? 'Required' : null,
              ),
              const SizedBox(height: 12),
              TextFormField(
                controller: _orgtypeController,
                style: const TextStyle(color: Colors.white),
                decoration: const InputDecoration(
                  labelText: 'Organization Type (e.g. Student, External)',
                  labelStyle: TextStyle(color: Colors.grey),
                  prefixIcon: Icon(Icons.category, color: Color(0xFFF2AB44)),
                  enabledBorder: OutlineInputBorder(borderSide: BorderSide(color: Colors.grey)),
                  focusedBorder: OutlineInputBorder(borderSide: BorderSide(color: Color(0xFFF2AB44))),
                ),
                validator: (v) => v!.isEmpty ? 'Required' : null,
              ),
              const SizedBox(height: 12),
              TextFormField(
                controller: _priceController,
                keyboardType: TextInputType.number,
                style: const TextStyle(color: Colors.white),
                decoration: const InputDecoration(
                  labelText: 'Price',
                  labelStyle: TextStyle(color: Colors.grey),
                  prefixIcon: Icon(Icons.attach_money, color: Color(0xFFF2AB44)),
                  enabledBorder: OutlineInputBorder(borderSide: BorderSide(color: Colors.grey)),
                  focusedBorder: OutlineInputBorder(borderSide: BorderSide(color: Color(0xFFF2AB44))),
                ),
                validator: (v) => double.tryParse(v!) == null ? 'Enter valid number' : null,
              ),
              const SizedBox(height: 12),
              TextFormField(
                controller: _durationController,
                keyboardType: TextInputType.number,
                style: const TextStyle(color: Colors.white),
                decoration: const InputDecoration(
                  labelText: 'Duration (months)',
                  labelStyle: TextStyle(color: Colors.grey),
                  prefixIcon: Icon(Icons.timer, color: Color(0xFFF2AB44)),
                  enabledBorder: OutlineInputBorder(borderSide: BorderSide(color: Colors.grey)),
                  focusedBorder: OutlineInputBorder(borderSide: BorderSide(color: Color(0xFFF2AB44))),
                ),
                validator: (v) => int.tryParse(v!) == null ? 'Enter valid months' : null,
              ),
              const SizedBox(height: 12),
              TextFormField(
                controller: _currencyController,
                style: const TextStyle(color: Colors.white),
                decoration: const InputDecoration(
                  labelText: 'Currency (e.g. TRY, USD)',
                  labelStyle: TextStyle(color: Colors.grey),
                  prefixIcon: Icon(Icons.money, color: Color(0xFFF2AB44)),
                  enabledBorder: OutlineInputBorder(borderSide: BorderSide(color: Colors.grey)),
                  focusedBorder: OutlineInputBorder(borderSide: BorderSide(color: Color(0xFFF2AB44))),
                ),
                validator: (v) => v!.isEmpty ? 'Required' : null,
              ),
              const SizedBox(height: 20),
              SizedBox(
                width: double.infinity,
                height: 48,
                child: ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFFF2AB44),
                  ),
                  onPressed: _save,
                  child: Text(
                    widget.package == null ? 'Add Package' : 'Update Package',
                    style: const TextStyle(color: Color(0xFF1E2631), fontWeight: FontWeight.bold, fontSize: 16),
                  ),
                ),
              ),
              const SizedBox(height: 12),
            ],
          ),
        ),
      ),
    );
  }
}
