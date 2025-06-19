/// Réponse à une « question Hinge ».
class ProfilePrompt {
  final String id; // identifiant court, ex. "coupGueule"
  final String question; // libellé complet
  final String answer; // réponse de l’utilisateur

  const ProfilePrompt({
    required this.id,
    required this.question,
    required this.answer,
  });

  // ------------------------- Firestore ---------------------------------
  Map<String, dynamic> toMap() => {
        'id': id,
        'question': question,
        'answer': answer,
      };

  factory ProfilePrompt.fromMap(Map<String, dynamic> map) => ProfilePrompt(
        id: map['id'] as String,
        question: map['question'] as String,
        answer: map['answer'] as String? ?? '',
      );
}
