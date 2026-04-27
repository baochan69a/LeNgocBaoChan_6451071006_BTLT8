class ImageModel {
  int? id;
  String path;

  ImageModel({this.id, required this.path});

  factory ImageModel.fromMap(Map<String, dynamic> map) {
    return ImageModel(id: map['id'], path: map['path']);
  }

  Map<String, dynamic> toMap() {
    return {'id': id, 'path': path};
  }
}
