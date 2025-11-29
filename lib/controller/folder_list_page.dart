// import 'package:flutter/material.dart';
// import 'package:flutter_quill/flutter_quill.dart';
// import 'package:note/controller/jalali_helper.dart';
// import 'package:note/folder_page.dart';
// import 'package:note/model/note_database.dart';
// import 'package:note/model/note_model.dart';
// import 'package:note/note_editor_page.dart';
// import 'dart:convert';
// // import 'package:share_plus/share_plus.dart';

// class FolderListPage extends StatefulWidget {
//   const FolderListPage({super.key});

//   @override
//   State<FolderListPage> createState() => _FolderListPageState();
// }

// class _FolderListPageState extends State<FolderListPage> {
//   List<FolderModel> folders = [];
//   List<NoteModel> notes = [];
//   Set<int> selectedFolderIds = {};
//   Set<int> selectedNoteIds = {};

//   @override
//   void initState() {
//     super.initState();
//     _loadData();
//   }

//   Future<void> _loadData() async {
//     final allFolders = await NotesDatabase.instance.readAllFolders();
//     final allNotes = await NotesDatabase.instance.readAllNotes();

//     setState(() {
//       folders = allFolders;
//       notes = allNotes;
//       selectedFolderIds.clear();
//       selectedNoteIds.clear();
//     });
//   }

//   void _onFolderTap(FolderModel folder) {
//     setState(() {
//       if (selectedFolderIds.contains(folder.id)) {
//         selectedFolderIds.remove(folder.id);
//       } else {
//         selectedFolderIds.add(folder.id!);
//       }
//     });
//   }

//   void _onFolderLongPress(FolderModel folder) {
//     _onFolderTap(folder);
//   }

//   void _onNoteTap(NoteModel note) {
//     setState(() {
//       if (selectedFolderIds.isNotEmpty || selectedNoteIds.isNotEmpty) {
//         // حالت انتخاب فعال
//         if (selectedNoteIds.contains(note.id)) {
//           selectedNoteIds.remove(note.id);
//         } else {
//           selectedNoteIds.add(note.id!);
//         }
//       } else {
//         // حالت معمولی: باز کردن نوت
//         Navigator.push(
//           context,
//           MaterialPageRoute(builder: (_) => NoteEditorPage(note: note)),
//         ).then((_) => _loadData());
//       }
//     });
//   }

//   void _onNoteLongPress(NoteModel note) {
//     _onNoteTap(note);
//   }

//   Future<void> _deleteSelected() async {
//     if (selectedFolderIds.isEmpty && selectedNoteIds.isEmpty) return;

//     // دیالوگ تایید حذف
//     final confirm = await showDialog<bool>(
//       context: context,
//       builder:
//           (context) => AlertDialog(
//             title: const Text('حذف آیتم‌ها'),
//             content: const Text('آیا مطمئن هستید که می‌خواهید حذف کنید؟'),
//             actions: [
//               TextButton(
//                 onPressed: () => Navigator.pop(context, false),
//                 child: const Text('لغو'),
//               ),
//               TextButton(
//                 onPressed: () => Navigator.pop(context, true),
//                 child: const Text('حذف'),
//               ),
//             ],
//           ),
//     );

//     if (confirm != true) return;

//     try {
//       // حذف نوت‌ها
//       for (var noteId in selectedNoteIds) {
//         print('Deleting note $noteId'); // برای دیباگ
//         await NotesDatabase.instance.deleteNote(noteId);
//       }

//       // حذف فولدرها (و تمام نوت‌های داخل آن)
//       for (var folderId in selectedFolderIds) {
//         print('Deleting folder $folderId'); // برای دیباگ
//         // اول نوت‌های داخل فولدر حذف میشن
//         final notesInFolder = await NotesDatabase.instance.getNotesByFolder(
//           folderId,
//         );
//         for (var note in notesInFolder) {
//           await NotesDatabase.instance.deleteNote(note.id!);
//         }
//         // بعد خود فولدر حذف میشه
//         await NotesDatabase.instance.deleteFolder(folderId);
//       }

//       // پاکسازی انتخاب‌ها و ریفرش UI
//       setState(() {
//         selectedNoteIds.clear();
//         selectedFolderIds.clear();
//       });

//       await _loadData(); // دوباره داده‌ها رو لود کن
//     } catch (e) {
//       print('Error deleting items: $e');
//       ScaffoldMessenger.of(
//         context,
//       ).showSnackBar(SnackBar(content: Text('خطا در حذف آیتم‌ها!')));
//     }
//   }

//   // void _shareNoteIfSingle() {
//   //   if (selectedNoteIds.length == 1) {
//   //     final noteId = selectedNoteIds.first;
//   //     final note = notes.firstWhere((n) => n.id == noteId);

//   //     try {
//   //       final jsonData = jsonDecode(note.richContentJson);
//   //       final document = Document.fromJson(
//   //         List<Map<String, dynamic>>.from(jsonData),
//   //       );
//   //       final plainText = document.toPlainText();
//   //       Share.share(plainText);
//   //     } catch (e) {
//   //       Share.share(note.title);
//   //     }
//   //   }
//   // }

//   @override
//   Widget build(BuildContext context) {
//     final hasSelection =
//         selectedFolderIds.isNotEmpty || selectedNoteIds.isNotEmpty;

//     return Scaffold(
//       appBar: AppBar(
//         title: Text(
//           hasSelection
//               ? '${selectedFolderIds.length + selectedNoteIds.length} آیتم انتخاب شد'
//               : 'پوشه‌ها و یادداشت‌ها',
//         ),
//         actions: [
//           if (hasSelection) ...[
//             IconButton(
//               icon: const Icon(Icons.delete),
//               onPressed: _deleteSelected,
//             ),
//             if (selectedNoteIds.length == 1 && selectedFolderIds.isEmpty)
//               IconButton(
//                 icon: const Icon(Icons.share),
//                 onPressed: () {},
//                 // onPressed: _shareNoteIfSingle,
//               ),
//           ],
//         ],
//       ),
//       body: ListView(
//         children: [
//           // فولدرها
//           if (folders.isNotEmpty) ...[
//             const Padding(
//               padding: EdgeInsets.symmetric(vertical: 8.0, horizontal: 16),
//               child: Text(
//                 'پوشه‌ها',
//                 style: TextStyle(fontWeight: FontWeight.bold),
//               ),
//             ),
//             ...folders.map((folder) {
//               final selected = selectedFolderIds.contains(folder.id);
//               return ListTile(
//                 title: Text(folder.title),
//                 leading: Icon(Icons.folder, color: folder.color),
//                 trailing: const Icon(Icons.chevron_right),
//                 selected: selected,
//                 selectedTileColor: Colors.blue.shade100,
//                 onTap: () {
//                   if (hasSelection) {
//                     _onFolderTap(folder);
//                   } else {
//                     Navigator.push(
//                       context,
//                       MaterialPageRoute(
//                         builder: (_) => FolderPage(currentFolder: folder),
//                       ),
//                     ).then((_) => _loadData());
//                   }
//                 },
//                 onLongPress: () => _onFolderLongPress(folder),
//               );
//             }).toList(),
//           ],

//           // یادداشت‌ها
//           if (notes.isNotEmpty) ...[
//             const Divider(),
//             const Padding(
//               padding: EdgeInsets.symmetric(vertical: 8.0, horizontal: 16),
//               child: Text(
//                 'یادداشت‌ها',
//                 style: TextStyle(fontWeight: FontWeight.bold),
//               ),
//             ),
//             ...notes.map((note) {
//               final selected = selectedNoteIds.contains(note.id);
//               return ListTile(
//                 title: Text(note.title),
//                 subtitle: Text(
//                   JalaliHelper.formatForDisplay(note.lastUpdateJalali),
//                 ),
//                 leading: const Icon(Icons.note),
//                 selected: selected,
//                 selectedTileColor: Colors.green.shade100,
//                 onTap: () => _onNoteTap(note),
//                 onLongPress: () => _onNoteLongPress(note),
//               );
//             }).toList(),
//           ],

//           if (folders.isEmpty && notes.isEmpty)
//             const Center(
//               child: Padding(
//                 padding: EdgeInsets.all(16),
//                 child: Text('این پوشه خالی است'),
//               ),
//             ),
//         ],
//       ),
//     );
//   }
// }
