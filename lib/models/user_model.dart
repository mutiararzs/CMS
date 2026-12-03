class UserModel {
  final String name;
  final String email;
  final DateTime? birthDate;
  final String? phone;
  final String? school;
  final String? level;
  final String? className;
  final String? city;

  const UserModel({
    required this.name,
    required this.email,
    this.birthDate,
    this.phone,
    this.school,
    this.level,
    this.className,
    this.city,
  });

  factory UserModel.fromJson(Map<String, dynamic> j) => UserModel(
        name: j['name'],
        email: j['email'],
        birthDate:
            j['birth_date'] != null ? DateTime.parse(j['birth_date']) : null,
        phone: j['phone'],
        school: j['school'],
        level: j['level'],
        className: j['class_name'],
        city: j['city'],
      );

  /// "ayuni anindya" -> "Ayuni Anindya"
  String get fullName => name
      .split(' ')
      .map((w) => w.isEmpty ? w : w[0].toUpperCase() + w.substring(1))
      .join(' ');

  String get firstName => fullName.split(' ').first;

  /// Contoh: Siswa Kelas 12 SMA • IPA
  String get studentInfo {
    if (className == null || level == null) return 'Siswa';
    final parts = className!.split(' ');
    final program = parts.length > 1 ? parts[1] : '';
    return 'Siswa Kelas ${parts[0]} $level • $program';
  }
}