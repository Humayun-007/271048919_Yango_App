class FavoriteModel {
  final String id, label, place;
  final bool pending, deleted;
  const FavoriteModel({
    required this.id,
    required this.label,
    required this.place,
    this.pending = false,
    this.deleted = false,
  });

  factory FavoriteModel.fromRow(Map<String, Object?> row) => FavoriteModel(
    id: row['id'] as String,
    label: row['label'] as String,
    place: row['place'] as String,
    pending: row['pending'] == 1,
    deleted: row['deleted'] == 1,
  );

  Map<String, Object?> toRow(String uid) => {
    'uid': uid,
    'id': id,
    'label': label,
    'place': place,
    'pending': pending ? 1 : 0,
    'deleted': deleted ? 1 : 0,
  };
}
