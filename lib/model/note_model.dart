// import 'package:flutter/widgets.dart';

// class NoteModel {
//   String title;
//   String content;
//   bool isFavorite;
//   int fatherId;

//   NoteModel({
//     required this.title,
//     this.content = '',
//     this.fatherId = 0,
//     this.isFavorite = false,
//   });
// }

// class FolderModel {
//   List<NoteModel> list = [];
//   int id;
//   String title;
//   Color color;
//   int fatherId;

//   FolderModel({
//     required this.title,
//     required this.color,
//     required this.id,
//     this.fatherId = 0,
//   });
// }
import 'package:flutter/widgets.dart';

// --- نام جداول و فیلدها ---
const String tableFolders = 'folders';
const String tableNotes = 'notes';

class NoteFields {
  static const String id = '_id';
  static const String title = 'title';
  static const String content = 'content'; // Rich Text JSON String
  static const String isFavorite = 'is_favorite';
  static const String fatherId = 'father_id';
  static const String lastUpdateJalali = 'last_update_jalali';

  static final List<String> values = [
    id,
    title,
    content,
    isFavorite,
    lastUpdateJalali,
    fatherId,
  ];
}

class FolderFields {
  static const String id = '_id';
  static const String title = 'title';
  static const String color = 'color';
  static const String fatherId = 'father_id';
}

abstract class ItemModel {
  final int? id;
  final String title;
  final int? fatherId;

  ItemModel({required this.title, this.fatherId, this.id});
}

// --- مدل FolderModel ---
class FolderModel extends ItemModel {
  final Color color;

  FolderModel({
    required this.color,
    required super.title,
    super.fatherId,
    super.id,
  });

  Map<String, Object?> toJson() => {
    FolderFields.id: id,
    FolderFields.title: title,
    FolderFields.color: color.value,
    FolderFields.fatherId: fatherId,
  };

  static FolderModel fromJson(Map<String, Object?> json) => FolderModel(
    id: json[FolderFields.id] as int?,
    title: json[FolderFields.title] as String,
    color: Color(json[FolderFields.color] as int),
    fatherId: json[FolderFields.fatherId] as int?,
  );

  FolderModel copy({int? id, String? title, Color? color, int? fatherId}) =>
      FolderModel(
        id: id ?? this.id,
        title: title ?? this.title,
        color: color ?? this.color,
        fatherId: fatherId ?? this.fatherId,
      );
}

// --- مدل NoteModel ---
class NoteModel extends ItemModel {
  final String richContentJson; // JSON String for Quill Delta
  final bool isFavorite;
  final String lastUpdateJalali;

  NoteModel({
    super.fatherId,
    super.id,
    required super.title,
    this.richContentJson = '',
    this.isFavorite = false,
    required this.lastUpdateJalali,
  });

  Map<String, Object?> toJson() => {
    NoteFields.id: id,
    NoteFields.title: title,
    NoteFields.content: richContentJson,
    NoteFields.fatherId: fatherId,
    NoteFields.isFavorite: isFavorite ? 1 : 0,
    NoteFields.lastUpdateJalali: lastUpdateJalali,
  };

  static NoteModel fromJson(Map<String, Object?> json) => NoteModel(
    id: json[NoteFields.id] as int?,
    title: json[NoteFields.title] as String,
    richContentJson: json[NoteFields.content] as String,
    fatherId: json[NoteFields.fatherId] as int?,
    isFavorite: (json[NoteFields.isFavorite] as int) == 1,
    lastUpdateJalali: json[NoteFields.lastUpdateJalali] as String,
  );

  NoteModel copy({
    int? id,
    String? title,
    String? richContentJson,
    int? fatherId,
    bool? isFavorite,
    String? lastUpdateJalali,
  }) => NoteModel(
    id: id ?? this.id,
    title: title ?? this.title,
    richContentJson: richContentJson ?? this.richContentJson,
    fatherId: fatherId ?? this.fatherId,
    isFavorite: isFavorite ?? this.isFavorite,
    lastUpdateJalali: lastUpdateJalali ?? this.lastUpdateJalali,
  );
}
