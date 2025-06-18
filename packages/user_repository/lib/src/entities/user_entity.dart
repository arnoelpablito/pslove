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
  });

  // -----------------------------------------------------------------------
  // Sérialisation vers Firestore (Map<String, Object?>)
  // -----------------------------------------------------------------------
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
      };

  // -----------------------------------------------------------------------
  // Désérialisation depuis Firestore
  // -----------------------------------------------------------------------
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
      );
}
