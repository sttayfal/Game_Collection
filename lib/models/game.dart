class Game {
  final int? id;
  final String title;
  final String platform; // e.g., PC, PS5, Switch
  final String status;   // e.g., Backlog, Playing, Completed, Dropped
  final double rating;   // 0.0 - 10.0
  final DateTime? acquiredAt; // optional
  final String? description;
  final String? imageUrl;

  Game({
    this.id,
    required this.title,
    required this.platform,
    required this.status,
    required this.rating,
    this.acquiredAt,
    this.description,
    this.imageUrl,
  });

  Game copyWith({
    int? id,
    String? title,
    String? platform,
    String? status,
    double? rating,
    DateTime? acquiredAt,
  }) {
    return Game(
      id: id ?? this.id,
      title: title ?? this.title,
      platform: platform ?? this.platform,
      status: status ?? this.status,
      rating: rating ?? this.rating,
      acquiredAt: acquiredAt ?? this.acquiredAt,
    );
  }

  factory Game.fromMap(Map<String, dynamic> map) {
    return Game(
      id: map['id'] as int?,
      title: map['title'],
      platform: map['platform'],
      status: map['status'],
      rating: (map['rating'] as num).toDouble(),
      acquiredAt: map['acquired_at'] != null
          ? DateTime.fromMillisecondsSinceEpoch(map['acquired_at'])
          : null,
      description: map['description'],
      imageUrl: map['image_url'],
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'title': title,
      'platform': platform,
      'status': status,
      'rating': rating,
      'acquired_at': acquiredAt?.millisecondsSinceEpoch,
      'description': description,
      'image_url': imageUrl,
    };
  }
}