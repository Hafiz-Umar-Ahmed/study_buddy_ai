// ignore_for_file: public_member_api_docs, sort_constructors_first
import 'dart:convert';

class Course {
  final String id;
  final String uid;
  final String name;
  final String description;
  int totalModule;

  Course({
    required this.id,
    required this.uid,
    required this.name,
    required this.description,
    required this.totalModule,
  });

  Course copyWith({
    String? id,
    String? uid,
    String? name,
    String? description,
    int? totalModule,
  }) {
    return Course(
      id: id ?? this.id,
      uid: uid ?? this.uid,
      name: name ?? this.name,
      description: description ?? this.description,
      totalModule: totalModule ?? this.totalModule,
    );
  }

  Map<String, dynamic> toMap() {
    return <String, dynamic>{
      'id': id,
      'uid': uid,
      'name': name,
      'description': description,
      'totalModule': totalModule,
    };
  }

  factory Course.fromMap(Map<String, dynamic> map) {
    return Course(
      id: map['id'] as String,
      uid: map['uid'] as String,
      name: map['name'] as String,
      description: map['description'] as String,
      totalModule: map['totalModule'],
    );
  }

  String toJson() => json.encode(toMap());

  factory Course.fromJson(String source) =>
      Course.fromMap(json.decode(source) as Map<String, dynamic>);

  @override
  String toString() {
    return 'Course(id: $id, uid: $uid, name: $name, description: $description, totalModule: $totalModule';
  }

  @override
  bool operator ==(covariant Course other) {
    if (identical(this, other)) return true;

    return other.id == id &&
        other.uid == uid &&
        other.name == name &&
        other.description == description &&
        other.totalModule == totalModule;
  }

  @override
  int get hashCode {
    return id.hashCode ^
        uid.hashCode ^
        name.hashCode ^
        description.hashCode ^
        totalModule.hashCode;
  }
}
