import 'package:cloud_firestore/cloud_firestore.dart';

class BlogModel {
  final String id;
  final String title;
  final String description;
  final String? imageUrl;
  final String author;
  final String authorId;
  final Timestamp createdAt;

  const BlogModel({
    required this.id,
    required this.title,
    required this.description,
    this.imageUrl,
    required this.author,
    required this.authorId,
    required this.createdAt,
  });

  BlogModel copyWith({
    String? id,
    String? title,
    String? description,
    String? imageUrl,
    String? author,
    String? authorId,
    Timestamp? createdAt,
  }) {
    return BlogModel(
      id: id ?? this.id,
      title: title ?? this.title,
      description: description ?? this.description,
      imageUrl: imageUrl ?? this.imageUrl,
      author: author ?? this.author,
      authorId: authorId ?? this.authorId,
      createdAt: createdAt ?? this.createdAt,
    );
  }

  factory BlogModel.fromMap(Map<String, dynamic> map, String documentId) {
    return BlogModel(
      id: documentId,
      title: map['title'] ?? '',
      description: map['description'] ?? '',
      imageUrl: map['imageUrl'],
      author: map['author'] ?? '',
      authorId: map['authorId'] ?? '',
      createdAt: map['createdAt'] ?? Timestamp.now(),
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'title': title,
      'description': description,
      'imageUrl': imageUrl,
      'author': author,
      'authorId': authorId,
      'createdAt': createdAt,
    };
  }
}
