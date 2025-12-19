import 'package:supabase_flutter/supabase_flutter.dart';
import '../models/member.dart';

class MemberService {
	final _client = Supabase.instance.client;

	String? get _uid => _client.auth.currentUser?.id;

	Future<bool> isAdmin() async {
		final uid = _uid;
		if (uid == null) return false;
		// public.admins tablosunda user_id = uid ve role='admin' var mı?
		final res = await _client
				.from('admins')
				.select('role')
				.eq('user_id', uid)
				.maybeSingle();
		if (res == null) return false;
		final role = (res['role'] as String?)?.toLowerCase();
		return role == 'admin' || role == 'superadmin';
	}

	Future<Member?> getMemberForCurrentUser() async {
		final uid = _uid;
		if (uid == null) return null;
		final data = await _client
				.from('members')
				.select('*')
				.eq('owner', uid)
				.maybeSingle();
		if (data == null) return null;
		return Member.fromMap(Map<String, dynamic>.from(data));
	}

	Future<Member?> createMember(Member m) async {
		final uid = _uid;
		if (uid == null) throw StateError('Oturum yok');
		final payload = {
			...m.toMap(),
			'owner': uid,
		};
		final inserted = await _client
				.from('members')
				.insert(payload)
				.select()
				.single();
		return Member.fromMap(Map<String, dynamic>.from(inserted));
	}

	Future<void> updateMember(int id, Map<String, dynamic> patch) async {
		final uid = _uid;
		if (uid == null) throw StateError('Oturum yok');
		await _client
				.from('members')
				.update(patch)
				.eq('id', id)
				.eq('owner', uid);
	}
}

