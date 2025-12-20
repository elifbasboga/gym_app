import 'dart:io';

import 'package:flutter/material.dart';
import 'package:file_picker/file_picker.dart';
import 'package:intl/intl.dart';

import '../models/member.dart';
import '../services/member_service.dart';

class ProfilePage extends StatefulWidget {
  const ProfilePage({super.key});

  @override
  State<ProfilePage> createState() => _ProfilePageState();
}

class _ProfilePageState extends State<ProfilePage> {
  final _memberService = MemberService();

  Member? _member;
  bool _loading = true;
  bool _uploading = false;

  @override
  void initState() {
    super.initState();
    _loadMember();
  }

  Future<void> _loadMember() async {
    setState(() => _loading = true);
    final member = await _memberService.getMemberForCurrentUser();
    setState(() {
      _member = member;
      _loading = false;
    });
  }

  Future<void> _pickAndUpload() async {
    if (_member?.id == null) {
      print('DEBUG: Member ID is null');
      return;
    }
    try {
      print('DEBUG: Picking image...');
      final result = await FilePicker.platform.pickFiles(
        type: FileType.image,
        allowMultiple: false,
      );
      print('DEBUG: Image picked: $result');
      if (result == null || result.files.isEmpty) {
        print('DEBUG: No image selected');
        return;
      }

      final file = File(result.files.single.path!);
      setState(() => _uploading = true);
      print('DEBUG: Uploading to Supabase...');
      final url = await _memberService.uploadAvatar(memberId: _member!.id!, file: file);
      print('DEBUG: Upload success, URL: $url');
      setState(() {
        _member = _member?.copyWith(avatarUrl: url);
      });
    } catch (e) {
      print('DEBUG: Error in _pickAndUpload: $e');
    } finally {
      setState(() => _uploading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF1E2631),
      appBar: AppBar(
        backgroundColor: const Color(0xFF1E2631),
        title: const Text(
          'Profile',
          style: TextStyle(color: Color(0xFFF2AB44)),
        ),
        iconTheme: const IconThemeData(color: Color(0xFFF2AB44)),
        actions: [
          if (_uploading)
            const Padding(
              padding: EdgeInsets.only(right: 16),
              child: SizedBox(
                height: 18,
                width: 18,
                child: CircularProgressIndicator(strokeWidth: 2, color: Color(0xFFF2AB44)),
              ),
            ),
        ],
      ),
      body: _loading
          ? const Center(child: CircularProgressIndicator(color: Color(0xFFF2AB44)))
          : _member == null
              ? const Center(
                  child: Text(
                    'Profile not found',
                    style: TextStyle(color: Colors.white70),
                  ),
                )
              : Padding(
                  padding: const EdgeInsets.all(16),
                  child: ListView(
                    children: [
                      _buildAvatarSection(),
                      const SizedBox(height: 20),
                      _buildInfoTile(Icons.person, _member!.fullName, 'Full Name'),
                      _buildInfoTile(Icons.badge, _member!.nationalID, 'National ID'),
                      _buildInfoTile(Icons.cake, _member!.birthYear?.toString() ?? '—', 'Birth Date'),
                      _buildInfoTile(Icons.male, _member!.gender, 'Gender'),
                      _buildInfoTile(Icons.school, _member!.memberType, 'Member Type'),
                      _buildInfoTile(Icons.add_reaction_rounded, _member!.membershipStatus, 'Situations'),
                      _buildInfoTile(
                          Icons.calendar_month, _formatDate(_member!.packageStartDate), 'Package Start Date'),
                      _buildInfoTile(Icons.calendar_month_outlined, _formatDate(_member!.packageEndDate), 'Package End Date'),
                      _buildInfoTile(Icons.timelapse, _member!.remainingDays?.toString() ?? '—', 'Days Left'),
                    ],
                  ),
                ),
    );
  }

  Widget _buildAvatarSection() {
    final avatarUrl = _member?.avatarUrl;
    return Center(
      child: Stack(
        children: [
          CircleAvatar(
            radius: 60,
            backgroundColor: Colors.grey.shade800,
            backgroundImage: avatarUrl != null ? NetworkImage(avatarUrl) : null,
            child: avatarUrl == null
                ? const Icon(Icons.person, color: Colors.white24, size: 60)
                : null,
          ),
          Positioned(
            bottom: 0,
            right: 4,
            child: ClipOval(
              child: Container(
                color: const Color(0xFFF2AB44),
                child: IconButton(
                  icon: const Icon(Icons.camera_alt, size: 18, color: Colors.black),
                  onPressed: _uploading ? null : _pickAndUpload,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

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

  String _formatDate(DateTime? dt) {
    if (dt == null) return '—';
    return DateFormat('dd/MM/yyyy').format(dt);
  }
}
