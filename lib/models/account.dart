import 'dart:convert';
import 'dart:typed_data';

class Account {
  final String name;
  final String email;
  final String salt;
  final String passwordHash;

  /// Optional profile details.
  final String school;
  final String course;

  /// Profile picture as base64 text (so it can be saved with the account),
  /// or null when the user has not chosen one.
  final String? photo;
  late final Uint8List? photoBytes = photo == null
      ? null
      : base64Decode(photo!);

  Account({
    required this.name,
    required this.email,
    required this.salt,
    required this.passwordHash,
    this.school = '',
    this.course = '',
    this.photo,
  });

  /// Returns a changed copy. Pass [clearPhoto] to remove the picture
  /// (passing photo: null alone means "keep the current one").
  Account copyWith({
    String? name,
    String? salt,
    String? passwordHash,
    String? school,
    String? course,
    String? photo,
    bool clearPhoto = false,
  }) => Account(
    name: name ?? this.name,
    email: email,
    salt: salt ?? this.salt,
    passwordHash: passwordHash ?? this.passwordHash,
    school: school ?? this.school,
    course: course ?? this.course,
    photo: clearPhoto ? null : (photo ?? this.photo),
  );

  Map<String, dynamic> toJson() => {
    'name': name,
    'email': email,
    'salt': salt,
    'hash': passwordHash,
    'school': school,
    'course': course,
    if (photo != null) 'photo': photo,
  };

  // Older saved accounts have no school/course/photo, so those are optional.
  factory Account.fromJson(Map<String, dynamic> json) => Account(
    name: json['name'] as String,
    email: json['email'] as String,
    salt: json['salt'] as String,
    passwordHash: json['hash'] as String,
    school: json['school'] as String? ?? '',
    course: json['course'] as String? ?? '',
    photo: json['photo'] as String?,
  );
}
