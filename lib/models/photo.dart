class Photo {
  const Photo({required this.id, required this.title, required this.url});

  final String id;
  final String title;
  final String url;

  /// [baseUrl] превращает относительный `path` из API в полный адрес.
  factory Photo.fromJson(Map<String, dynamic> json, String baseUrl) => Photo(
    id: json['id'] as String,
    title: json['title'] as String? ?? '',
    url: Uri.parse(baseUrl).resolve(json['path'] as String).toString(),
  );
}
