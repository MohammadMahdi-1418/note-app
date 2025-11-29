// import 'dart:developer';

// import 'package:note/model/note_model.dart';
// import 'package:sqflite/sqflite.dart';
// import 'package:path/path.dart';

// class NotesDatabase {
//   static final NotesDatabase instance = NotesDatabase._init();
//   static Database? _database;

//   NotesDatabase._init();

//   Future<Database> get database async {
//     if (_database != null) return _database!;
//     _database = await _initDB('notes_app.db');
//     return _database!;
//   }

//   Future<Database> _initDB(String filePath) async {
//     final dbPath = await getDatabasesPath();
//     final path = join(dbPath, filePath);

//     return await openDatabase(path, version: 1, onCreate: _createDB);
//   }

//   Future _createDB(Database db, int version) async {
//     const idType = 'INTEGER PRIMARY KEY AUTOINCREMENT';
//     const textType = 'TEXT NOT NULL';
//     const integerType = 'INTEGER NOT NULL';
//     const nullableIntegerType = 'INTEGER';

//     // ۱. جدول پوشه‌ها (Folders)
//     await db.execute('''
//       CREATE TABLE $tableFolders (
//         ${FolderFields.id} $idType,
//         ${FolderFields.title} $textType,
//         ${FolderFields.color} $integerType,
//         ${FolderFields.fatherId} $nullableIntegerType
//       )
//     ''');

//     // ۲. جدول یادداشت‌ها (Notes)
//     await db.execute('''
//       CREATE TABLE $tableNotes (
//         ${NoteFields.id} $idType,
//         ${NoteFields.title} $textType,
//         ${NoteFields.content} $textType,
//         ${NoteFields.fatherId} $nullableIntegerType,
//         ${NoteFields.isFavorite} $integerType,
//         ${NoteFields.lastUpdateJalali} $textType
//       )
//     ''');
//   }

//   // --- عملیات CRUD برای NoteModel ---

//   Future<NoteModel> createNote(NoteModel note) async {
//     final db = await instance.database;
//     // برای درج، id باید null باشد تا AUTOINCREMENT کار کند
//     final id = await db.insert(tableNotes, note.toJson());
//     return note.copy(id: id);
//   }

//   // خواندن همه یادداشت‌ها (برای فیلتر کردن در سمت UI)
//   Future<List<NoteModel>> readAllNotes() async {
//     final db = await instance.database;
//     const orderBy = '${NoteFields.lastUpdateJalali} DESC';
//     final result = await db.query(tableNotes, orderBy: orderBy);
//     return result.map((json) => NoteModel.fromJson(json)).toList();
//   }

//   Future<int> updateNote(NoteModel note) async {
//     final db = await instance.database;

//     return db.update(
//       tableNotes,
//       note.toJson(),
//       where: '${NoteFields.id} = ?',
//       whereArgs: [note.id],
//     );
//   }

//   // --- عملیات CRUD برای FolderModel ---

//   Future<FolderModel> createFolder(FolderModel folder) async {
//     final db = await instance.database;
//     final id = await db.insert(tableFolders, folder.toJson());
//     return folder.copy(id: id);
//   }

//   Future<List<FolderModel>> readAllFolders() async {
//     final db = await instance.database;
//     final result = await db.query(tableFolders, orderBy: FolderFields.title);
//     return result.map((json) => FolderModel.fromJson(json)).toList();
//   }

//   // حذف یک یادداشت بر اساس id
//   Future<int> deleteNote(int id) async {
//     final db = await instance.database;
//     return await db.delete(
//       tableNotes,
//       where: '${NoteFields.id} = ?',
//       whereArgs: [id],
//     );
//   }

//   // حذف یک پوشه بر اساس id
//   Future<int> deleteFolder(int id) async {
//     final db = await instance.database;

//     // اول همه یادداشت‌های داخل پوشه را پاک کن
//     await db.delete(
//       tableNotes,
//       where: '${NoteFields.fatherId} = ?',
//       whereArgs: [id],
//     );

//     // سپس پوشه را پاک کن
//     return await db.delete(
//       tableFolders,
//       where: '${FolderFields.id} = ?',
//       whereArgs: [id],
//     );
//   }

//   // حذف یک فولدر به‌صورت بازگشتی همراه با همه زیرپوشه‌ها و یادداشت‌ها
//   Future<void> deleteFolderRecursive(int folderId) async {
//     final db = await instance.database;

//     // ۱. ابتدا همه زیرپوشه‌های این فولدر را پیدا کن
//     final subFolders = await db.query(
//       tableFolders,
//       where: '${FolderFields.fatherId} = ?',
//       whereArgs: [folderId],
//     );

//     // ۲. برای هر زیرپوشه، تابع را به‌صورت بازگشتی صدا بزن
//     for (final subFolder in subFolders) {
//       final subFolderId = subFolder[FolderFields.id] as int;
//       await deleteFolderRecursive(subFolderId);
//     }

//     // ۳. همه یادداشت‌های این فولدر را پاک کن
//     await db.delete(
//       tableNotes,
//       where: '${NoteFields.fatherId} = ?',
//       whereArgs: [folderId],
//     );

//     // ۴. خود فولدر را پاک کن
//     await db.delete(
//       tableFolders,
//       where: '${FolderFields.id} = ?',
//       whereArgs: [folderId],
//     );
//   }

//   Future<List<NoteModel>> getNotesByFolder(int? folderId) async {
//     final db = await instance.database;

//     late List<Map<String, dynamic>> result;

//     if (folderId == 0) {
//       // پوشه اصلی
//       result = await db.query(
//         tableNotes,
//         where: '${NoteFields.fatherId} IS NULL',
//       );
//     } else {
//       // پوشه‌های دیگر
//       result = await db.query(
//         tableNotes,
//         where: '${NoteFields.fatherId} = ?',
//         whereArgs: [folderId],
//       );
//     }

//     return result.map((json) => NoteModel.fromJson(json)).toList();
//   }

//   // در کلاس NotesDatabase
//   Future<List<FolderModel>> getFoldersByFatherId(int? fatherId) async {
//     final db = await instance.database;

//     late List<Map<String, dynamic>> result;

//     if (fatherId == null) {
//       // گرفتن پوشه‌های ریشه (که fatherId آن‌ها NULL است)
//       result = await db.query(
//         tableFolders,
//         where: '${FolderFields.fatherId} IS NULL',
//         orderBy: FolderFields.title,
//       );
//     } else {
//       // گرفتن زیرپوشه‌های با fatherId مشخص
//       result = await db.query(
//         tableFolders,
//         where: '${FolderFields.fatherId} = ?',
//         whereArgs: [fatherId],
//         orderBy: FolderFields.title,
//       );
//     }

//     return result.map((json) => FolderModel.fromJson(json)).toList();
//   }

//   // در کلاس NotesDatabase
//   Future<NoteModel> readNote(int id) async {
//     final db = await instance.database;

//     final maps = await db.query(
//       tableNotes,
//       columns: NoteFields.values,
//       where: '${NoteFields.id} = ?',
//       whereArgs: [id],
//     );

//     if (maps.isNotEmpty) {
//       return NoteModel.fromJson(maps.first);
//     } else {
//       // این خطا به ما کمک می‌کند تا در متد _addNote متوجه شویم که نوت حذف شده است.
//       throw Exception('ID $id not found');
//     }
//   }

//   Future<void> logAllData() async {
//     final allFolders = await readAllFolders();
//     final allNotes = await readAllNotes();

//     log('============================================');
//     log(
//       'DATABASE DUMP START: Total Folders: ${allFolders.length}, Total Notes: ${allNotes.length}',
//     );
//     log('============================================');

//     log('--- FOLDERS ---');
//     for (var folder in allFolders) {
//       log(
//         'Folder ID: ${folder.id}, Title: ${folder.title}, FatherID: ${folder.fatherId}, Color: ${folder.color.value.toRadixString(16)}',
//       );
//     }

//     log('\n--- NOTES ---');
//     for (var note in allNotes) {
//       // فقط بخشی از محتوا را نمایش دهید تا لاگ طولانی نشود
//       final contentPreview = note.richContentJson.substring(
//         0,
//         note.richContentJson.length > 50 ? 50 : note.richContentJson.length,
//       );

//       log(
//         'Note ID: ${note.id}, Title: ${note.title}, FolderID: ${note.fatherId}, Updated: ${note.lastUpdateJalali}, Content Preview: "$contentPreview"',
//       );
//     }

//     log('============================================');
//     log('DATABASE DUMP END');
//     log('============================================');
//   }

//   // در کلاس NotesDatabase

//   Future<int> updateFolder(FolderModel folder) async {
//     final db = await instance.database;

//     // شرط: اگر folder.id نال (null) بود، نمی‌توانیم به‌روزرسانی کنیم.
//     if (folder.id == null) {
//       throw Exception('Cannot update folder: ID is missing.');
//     }

//     // متد update در Sqflite:
//     return db.update(
//       tableFolders,
//       folder.toJson(), // داده‌های جدید پوشه (عنوان و رنگ و fatherId)
//       where: '${FolderFields.id} = ?', // پیدا کردن ردیف بر اساس ID
//       whereArgs: [folder.id],
//     );
//   }
// }

import 'dart:developer';
import 'package:note/model/note_model.dart';
import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart';

class NotesDatabase {
  static final NotesDatabase instance = NotesDatabase._init();
  static Database? _database;

  NotesDatabase._init();

  Future<Database> get database async {
    if (_database != null) return _database!;
    _database = await _initDB('notes_app.db');
    return _database!;
  }

  Future<Database> _initDB(String filePath) async {
    final dbPath = await getDatabasesPath();
    final path = join(dbPath, filePath);

    return await openDatabase(
      path,
      version: 2, // ← نسخه جدید
      onCreate: _createDB,
      onUpgrade: _upgradeDB, // ← مهاجرت برای کاربران قدیمی
    );
  }

  // مهاجرت: تمام fatherId = 0 را به NULL تبدیل می‌کند
  Future<void> _upgradeDB(Database db, int oldVersion, int newVersion) async {
    if (oldVersion < 2) {
      await db.execute(
        'UPDATE $tableNotes SET ${NoteFields.fatherId} = NULL WHERE ${NoteFields.fatherId} = 0',
      );
      await db.execute(
        'UPDATE $tableFolders SET ${FolderFields.fatherId} = NULL WHERE ${FolderFields.fatherId} = 0',
      );
    }
  }

  Future _createDB(Database db, int version) async {
    const idType = 'INTEGER PRIMARY KEY AUTOINCREMENT';
    const textType = 'TEXT NOT NULL';
    const integerType = 'INTEGER NOT NULL';
    const nullableIntegerType = 'INTEGER';

    // ۱. جدول پوشه‌ها (Folders)
    await db.execute('''
      CREATE TABLE $tableFolders (
        ${FolderFields.id} $idType,
        ${FolderFields.title} $textType,
        ${FolderFields.color} $integerType,
        ${FolderFields.fatherId} $nullableIntegerType
      )
    ''');

    // ۲. جدول یادداشت‌ها (Notes)
    await db.execute('''
      CREATE TABLE $tableNotes (
        ${NoteFields.id} $idType,
        ${NoteFields.title} $textType,
        ${NoteFields.content} $textType,
        ${NoteFields.fatherId} $nullableIntegerType,
        ${NoteFields.isFavorite} $integerType,
        ${NoteFields.lastUpdateJalali} $textType
      )
    ''');
  }

  // ======================== NOTE CRUD ========================

  Future<NoteModel> createNote(NoteModel note) async {
    final db = await instance.database;

    // اگر fatherId == 0 بود → به null تبدیل کن (صفحه اصلی)
    final NoteModel noteToInsert =
        note.fatherId == 0 ? note.copy(fatherId: null) : note;

    final id = await db.insert(tableNotes, noteToInsert.toJson());
    return noteToInsert.copy(id: id);
  }

  Future<int> updateNote(NoteModel note) async {
    final db = await instance.database;

    // اگر fatherId == 0 بود → به null تبدیل کن
    final Map<String, dynamic> json =
        note.fatherId == 0 ? note.copy(fatherId: null).toJson() : note.toJson();

    return db.update(
      tableNotes,
      json,
      where: '${NoteFields.id} = ?',
      whereArgs: [note.id],
    );
  }

  Future<List<NoteModel>> readAllNotes() async {
    final db = await instance.database;
    const orderBy = '${NoteFields.lastUpdateJalali} DESC';
    final result = await db.query(tableNotes, orderBy: orderBy);
    return result.map((json) => NoteModel.fromJson(json)).toList();
  }

  // ======================== FOLDER CRUD ========================

  Future<FolderModel> createFolder(FolderModel folder) async {
    final db = await instance.database;

    final FolderModel folderToInsert =
        folder.fatherId == 0 ? folder.copy(fatherId: null) : folder;

    final id = await db.insert(tableFolders, folderToInsert.toJson());
    return folderToInsert.copy(id: id);
  }

  Future<int> updateFolder(FolderModel folder) async {
    final db = await instance.database;

    if (folder.id == null) {
      throw Exception('Cannot update folder: ID is missing.');
    }

    final Map<String, dynamic> json =
        folder.fatherId == 0
            ? folder.copy(fatherId: null).toJson()
            : folder.toJson();

    return db.update(
      tableFolders,
      json,
      where: '${FolderFields.id} = ?',
      whereArgs: [folder.id],
    );
  }

  Future<List<FolderModel>> readAllFolders() async {
    final db = await instance.database;
    final result = await db.query(tableFolders, orderBy: FolderFields.title);
    return result.map((json) => FolderModel.fromJson(json)).toList();
  }

  // ======================== GET BY FOLDER ========================

  Future<List<NoteModel>> getNotesByFolder(int? folderId) async {
    final db = await instance.database;

    if (folderId == null || folderId == 0) {
      // صفحه اصلی → fatherId IS NULL
      final result = await db.query(
        tableNotes,
        where: '${NoteFields.fatherId} IS NULL OR ${NoteFields.fatherId} = 0',
      );
      return result.map((json) => NoteModel.fromJson(json)).toList();
    } else {
      final result = await db.query(
        tableNotes,
        where: '${NoteFields.fatherId} = ?',
        whereArgs: [folderId],
      );
      return result.map((json) => NoteModel.fromJson(json)).toList();
    }
  }

  Future<List<FolderModel>> getFoldersByFatherId(int? fatherId) async {
    final db = await instance.database;

    if (fatherId == null || fatherId == 0) {
      // ریشه → fatherId IS NULL
      final result = await db.query(
        tableFolders,
        where:
            '${FolderFields.fatherId} IS NULL OR ${FolderFields.fatherId} = 0',
        orderBy: FolderFields.title,
      );
      return result.map((json) => FolderModel.fromJson(json)).toList();
    } else {
      final result = await db.query(
        tableFolders,
        where: '${FolderFields.fatherId} = ?',
        whereArgs: [fatherId],
        orderBy: FolderFields.title,
      );
      return result.map((json) => FolderModel.fromJson(json)).toList();
    }
  }

  // ======================== DELETE ========================

  Future<int> deleteNote(int id) async {
    final db = await instance.database;
    return await db.delete(
      tableNotes,
      where: '${NoteFields.id} = ?',
      whereArgs: [id],
    );
  }

  Future<void> deleteFolderRecursive(int folderId) async {
    final db = await instance.database;

    // زیرپوشه‌ها
    final subFolders = await db.query(
      tableFolders,
      where: '${FolderFields.fatherId} = ?',
      whereArgs: [folderId],
    );

    for (final subFolder in subFolders) {
      final subFolderId = subFolder[FolderFields.id] as int;
      await deleteFolderRecursive(subFolderId);
    }

    // یادداشت‌های این پوشه
    await db.delete(
      tableNotes,
      where: '${NoteFields.fatherId} = ?',
      whereArgs: [folderId],
    );

    // خود پوشه
    await db.delete(
      tableFolders,
      where: '${FolderFields.id} = ?',
      whereArgs: [folderId],
    );
  }

  Future<void> logAllData() async {
    final allFolders = await readAllFolders();
    final allNotes = await readAllNotes();

    log('============================================');
    log(
      'DATABASE DUMP START: Total Folders: ${allFolders.length}, Total Notes: ${allNotes.length}',
    );
    log('============================================');
    log('--- FOLDERS ---');
    for (var folder in allFolders) {
      log(
        'Folder ID: ${folder.id}, Title: ${folder.title}, FatherID: ${folder.fatherId}, Color: ${folder.color.value.toRadixString(16)}',
      );
    }
    log('\n--- NOTES ---');
    for (var note in allNotes) {
      final contentPreview =
          note.richContentJson.length > 50
              ? note.richContentJson.substring(0, 50)
              : note.richContentJson;
      log(
        'Note ID: ${note.id}, Title: ${note.title}, FolderID: ${note.fatherId}, Updated: ${note.lastUpdateJalali}, Content Preview: "$contentPreview"',
      );
    }
    log('============================================');
    log('DATABASE DUMP END');
    log('============================================');
  }
}


// where: '${NoteFields.fatherId} IS NULL OR ${NoteFields.fatherId} = 0',
// where: '${FolderFields.fatherId} IS NULL OR ${FolderFields.fatherId} = 0',