// Acronyms the user teaches K. One acronym can have many entries (meanings),
// each with its own language and context, e.g. "PM" = "Product manager" (EN,
// team roles) and "PM" = "Pressemitteilung" (DE, communications).
//
// Entries are grouped by [Acronym.clusterKey]. That's the simple clustering
// the UI shows today; a smarter backend clustering (by meaning/context) can
// replace it later without changing the stored data.

/// Languages offered for an acronym. Stored as ISO 639-1 code.
const acronymLanguages = <String, String>{
  'en': 'English',
  'de': 'German',
  'fr': 'French',
  'es': 'Spanish',
  'it': 'Italian',
  'other': 'Other',
};

class Acronym {
  const Acronym({
    required this.id,
    required this.acronym,
    required this.meaning,
    required this.language,
    required this.context,
    required this.createdAt,
  });

  final String id;
  final String acronym;
  final String meaning;

  /// ISO 639-1 code, see [acronymLanguages].
  final String language;

  /// Where it's used, e.g. "Finance and sales" or "Calendar week, e.g. bis KW 48".
  final String context;
  final DateTime createdAt;

  /// Entries with the same key belong to the same cluster.
  String get clusterKey => normalize(acronym);

  String get languageLabel => acronymLanguages[language] ?? language;

  static String normalize(String s) => s.trim().toUpperCase().replaceAll(RegExp(r'[\s.]'), '');

  Acronym copyWith({String? acronym, String? meaning, String? language, String? context}) => Acronym(
        id: id,
        acronym: acronym ?? this.acronym,
        meaning: meaning ?? this.meaning,
        language: language ?? this.language,
        context: context ?? this.context,
        createdAt: createdAt,
      );

  Map<String, Object> toJson() => {
        'id': id,
        'acronym': acronym,
        'meaning': meaning,
        'language': language,
        'context': context,
        'createdAt': createdAt.toIso8601String(),
      };

  factory Acronym.fromJson(Map<String, dynamic> j) => Acronym(
        id: j['id'] as String,
        acronym: j['acronym'] as String,
        meaning: j['meaning'] as String,
        language: j['language'] as String,
        context: j['context'] as String? ?? '',
        createdAt: DateTime.tryParse(j['createdAt'] as String? ?? '') ?? DateTime.now(),
      );
}
