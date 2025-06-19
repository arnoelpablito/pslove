import '../entities/entities.dart';
import 'profile_prompt.dart';

/// Modèle applicatif représentant un utilisateur (couche métier).
class MyUser {
  final String userId;
  final String email;
  final String name;
  final int age;

  // Médias
  final List<dynamic> pictures;

  // Informations personnelles / préférences
  final String? gender; // Homme, Femme, Non‑binaire…
  final String? sexualOrientation; // Hétéro, Bi, Homo…
  final String? relationGoal; // Sérieux, Amitié, Fun…
  final String? region; // Région ou ville principale
  final String? university; // Établissement / cursus

  /// Réponses Hinge (tableau d'objets)
  final List<ProfilePrompt> prompts;

  // Profil public (bio courte)
  String description;
  final Map<String, dynamic> location; // lat/lng + city, etc.

  MyUser({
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

  // -------------------------------------------------------------------------
  // Helpers
  // -------------------------------------------------------------------------
  bool get isProfileComplete =>
      pictures.isNotEmpty &&
      prompts.isNotEmpty &&
      gender != null &&
      sexualOrientation != null &&
      relationGoal != null &&
      region != null &&
      university != null;

  static final empty = MyUser(
    userId: '',
    email: '',
    name: '',
    age: 0,
    description: '',
    location: {},
    pictures: [],
    prompts: const [],
  );

  MyUser copyWith({
    String? userId,
    String? email,
    String? name,
    int? age,
    String? description,
    Map<String, dynamic>? location,
    List<dynamic>? pictures,
    String? gender,
    String? sexualOrientation,
    String? relationGoal,
    String? region,
    String? university,
    List<ProfilePrompt>? prompts,
  }) {
    return MyUser(
      userId: userId ?? this.userId,
      email: email ?? this.email,
      name: name ?? this.name,
      age: age ?? this.age,
      description: description ?? this.description,
      location: location ?? this.location,
      pictures: pictures ?? this.pictures,
      gender: gender ?? this.gender,
      sexualOrientation: sexualOrientation ?? this.sexualOrientation,
      relationGoal: relationGoal ?? this.relationGoal,
      region: region ?? this.region,
      university: university ?? this.university,
      prompts: prompts ?? this.prompts,
    );
  }

  // -------------------------------------------------------------------------
  // Mapping to / from entity (persistence layer)
  // -------------------------------------------------------------------------
  MyUserEntity toEntity() => MyUserEntity(
        userId: userId,
        email: email,
        name: name,
        age: age,
        description: description,
        location: location,
        pictures: pictures,
        gender: gender,
        sexualOrientation: sexualOrientation,
        relationGoal: relationGoal,
        region: region,
        university: university,
        prompts: prompts,
      );

  static MyUser fromEntity(MyUserEntity e) => MyUser(
        userId: e.userId,
        email: e.email,
        name: e.name,
        age: e.age,
        description: e.description,
        location: e.location,
        pictures: e.pictures,
        gender: e.gender,
        sexualOrientation: e.sexualOrientation,
        relationGoal: e.relationGoal,
        region: e.region,
        university: e.university,
        prompts: e.prompts,
      );
}
