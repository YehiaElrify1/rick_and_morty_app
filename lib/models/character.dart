
class Character {
  final int id;
  final String name;
  final String status;
  final String species;
  final String gender;
  final String image;
  final String origin;
  final String location;
  final List<String> episode;

  Character({
    required this.id,
    required this.name,
    required this.status,
    required this.species,
    required this.gender,
    required this.image,
    required this.origin,
    required this.location,
    required this.episode,
  });

  factory Character.fromJson(Map<String, dynamic> j) => Character(
        id: j['id'] ?? 0,
        name: j['name'] ?? 'Unknown',
        status: j['status'] ?? 'unknown',
        species: j['species'] ?? 'Unknown',
        gender: j['gender'] ?? 'Unknown',
        image: j['image'] ?? '',
        origin: (j['origin']?['name']) ?? 'Unknown',
        location: (j['location']?['name']) ?? 'Unknown',
        episode: (j['episode'] as List<dynamic>).cast<String>(),
      );

  Map<String, dynamic> toJson() => {
        'id': id,
        'name': name,
        'status': status,
        'species': species,
        'gender': gender,
        'image': image,
        'origin': origin,
        'location': location,
        'episode': episode,
      };
}
