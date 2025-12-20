class Member {
  final int? id;
  final String nationalID;
  final String fullName;
  final String? email;
  final String gender;
  final int? birthYear;
  final String memberType;
  final int? currentPackageID;
  final DateTime? packageStartDate;
  final DateTime? packageEndDate;
  final int? remainingDays;
  final String membershipStatus;
  final String? avatarUrl;

  Member({
    this.id,
    required this.nationalID,
    required this.fullName,
    this.email,
    required this.gender,
    required this.birthYear,
    required this.memberType,
    this.currentPackageID,
    this.packageStartDate,
    this.packageEndDate,
    this.remainingDays,
    required this.membershipStatus,
    this.avatarUrl,
  });

  factory Member.fromMap(Map<String, dynamic> m) {
    return Member(
      id: m['id'] as int?,
      nationalID: m['nationalid'] as String? ?? '',
      fullName: m['fullname'] as String? ?? '',
      email: m['email'] as String?,
      gender: m['gender'] as String? ?? '',
      birthYear: (m['birthyear'] is int) ? m['birthyear'] as int : (m['birthyear'] != null ? int.parse(m['birthyear'].toString()) : null),
      memberType: m['membertype'] as String? ?? '',
      currentPackageID: m['currentpackageid'] as int?,
      packageStartDate: m['packagestartdate'] != null ? DateTime.parse(m['packagestartdate']) : null,
      packageEndDate: m['packageenddate'] != null ? DateTime.parse(m['packageenddate']) : null,
      remainingDays: m['remainingdays'] as int?,
      membershipStatus: m['membershipstatus'] as String? ?? '',
      avatarUrl: m['avatar_url'] as String?,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      if (id != null) 'id': id,
      'nationalid': nationalID,
      'fullname': fullName,
      if (email != null) 'email': email,
      'gender': gender,
      'birthyear': birthYear,
      'membertype': memberType,
      'currentpackageid': currentPackageID,
      'packagestartdate': packageStartDate?.toIso8601String(),
      'packageenddate': packageEndDate?.toIso8601String(),
      'remainingdays': remainingDays,
      'membershipstatus': membershipStatus,
      if (avatarUrl != null) 'avatar_url': avatarUrl,
    };
  }

  Member copyWith({
    int? id,
    String? nationalID,
    String? fullName,
    String? email,
    String? gender,
    int? birthYear,
    String? memberType,
    int? currentPackageID,
    DateTime? packageStartDate,
    DateTime? packageEndDate,
    int? remainingDays,
    String? membershipStatus,
    String? avatarUrl,
  }) {
    return Member(
      id: id ?? this.id,
      nationalID: nationalID ?? this.nationalID,
      fullName: fullName ?? this.fullName,
      email: email ?? this.email,
      gender: gender ?? this.gender,
      birthYear: birthYear ?? this.birthYear,
      memberType: memberType ?? this.memberType,
      currentPackageID: currentPackageID ?? this.currentPackageID,
      packageStartDate: packageStartDate ?? this.packageStartDate,
      packageEndDate: packageEndDate ?? this.packageEndDate,
      remainingDays: remainingDays ?? this.remainingDays,
      membershipStatus: membershipStatus ?? this.membershipStatus,
      avatarUrl: avatarUrl ?? this.avatarUrl,
    );
  }
}
