import '../models/profile_prompt.dart';

/// Entity représentant un utilisateur pour la couche de persistance / Firestore.
class MyUserEntity {
  final String userId;
  final String email;
  final String name;
  final int age;

  final String description;
  final Map<String, dynamic> location;
  final List<dynamic> pictures;

  final String? gender;
  final String? sexualOrientation;
  final String? relationGoal;
  final String? region;
  final String? university;

  /// Nouveau : liste structurée de réponses aux questions "Hinge".
  final List<ProfilePrompt> prompts;

  const MyUserEntity({
    required this.userId,
    required this.email,
    required this.name,
    required this.age,
    required this.description,
    required this.location,
    required this.pictures,
    this.gender,
    this.sexualOrientation,
    this.relationGoal,
    this.region,
    this.university,
    this.prompts = const [],
  });

  // ---------------------------------------------------------------------
  // Sérialisation vers Firestore
  // ---------------------------------------------------------------------
  Map<String, Object?> toDocument() => {
        'userId': userId,
        'email': email,
        'name': name,
        'age': age,
        'description': description,
        'location': location,
        'pictures': pictures,
        'gender': gender,
        'sexualOrientation': sexualOrientation,
        'relationGoal': relationGoal,
        'region': region,
        'university': university,
        'prompts': prompts.map((p) => p.toMap()).toList(),
      };

  // ---------------------------------------------------------------------
  // Désérialisation depuis Firestore
  // ---------------------------------------------------------------------
  static MyUserEntity fromDocument(Map<String, dynamic> doc) => MyUserEntity(
        userId: doc['userId'] as String,
        email: doc['email'] as String,
        name: doc['name'] as String,
        age: (doc['age'] ?? 0) as int,
        description: doc['description'] as String? ?? '',
        location: Map<String, dynamic>.from(doc['location'] ?? {}),
        pictures: List<dynamic>.from(doc['pictures'] ?? []),
        gender: doc['gender'] as String?,
        sexualOrientation: doc['sexualOrientation'] as String?,
        relationGoal: doc['relationGoal'] as String?,
        region: doc['region'] as String?,
        university: doc['university'] as String?,
        prompts: (doc['prompts'] as List<dynamic>? ?? [])
            .map((e) => ProfilePrompt.fromMap(Map<String, dynamic>.from(e)))
            .toList(),
      );
}
