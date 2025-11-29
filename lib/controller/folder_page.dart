// import 'package:flutter/material.dart';
// import 'package:get/get.dart';
// import 'package:note/controller/home_controller.dart';
// import 'package:note/model/jalali_helper.dart';
// import 'package:note/model/note_database.dart';
// import 'package:note/model/note_model.dart';
// import 'package:note/note_editor_page.dart';

// class FolderPage extends StatefulWidget {
//   // اگر null باشد، یعنی پوشه اصلی
//   final FolderModel? currentFolder;

//   const FolderPage({super.key, this.currentFolder});

//   @override
//   State<FolderPage> createState() => _FolderPageState();
// }

// class _FolderPageState extends State<FolderPage> {
//   TestFolderPageController controller = Get.find<TestFolderPageController>();

//   List<FolderModel> folders = [];
//   List<NoteModel> notes = [];
//   String title = '';

//   FolderModel? selectedFolderForDelete;
//   NoteModel? selectedNoteForDelete;
//   bool isSelectionMode = false;

//   @override
//   void initState() {
//     super.initState();

//     title = widget.currentFolder?.title ?? 'پوشه اصلی';
//     _loadData();
//   }

//   Future<void> _loadData() async {
//     final db = NotesDatabase.instance;
//     final fatherId = widget.currentFolder?.id ?? 0;

//     final allFolders = await db.readAllFolders();
//     final allNotes = await db.getNotesByFolder(fatherId);
//     setState(() {
//       folders = allFolders.where((f) => f.fatherId == fatherId).toList();
//       notes = allNotes;

//       _disableSelectionMode();
//     });

//     await db.logAllData();
//   }

//   // --- متدهای مدیریت حالت انتخاب ---
//   void _enableSelectionMode(bool isFolder, dynamic item) {
//     setState(() {
//       isSelectionMode = true;
//       if (isFolder) {
//         selectedFolderForDelete = item as FolderModel;
//         selectedNoteForDelete = null;
//       } else {
//         selectedNoteForDelete = item as NoteModel;
//         selectedFolderForDelete = null;
//       }
//     });
//   }

//   void _disableSelectionMode() {
//     setState(() {
//       isSelectionMode = false;
//       selectedFolderForDelete = null;
//       selectedNoteForDelete = null;
//     });
//   }

//   /*
//   Future<void> _deleteFolderDialog(FolderModel folder) async {
//     final confirm = await showDialog<bool>(
//       context: context,
//       builder:
//           (context) => AlertDialog(
//             title: Text('حذف پوشه'),
//             content: Text(
//               'آیا مطمئن هستید که می‌خواهید این پوشه و تمام زیرپوشه‌ها و یادداشت‌های آن حذف شود؟',
//             ),
//             actions: [
//               TextButton(
//                 onPressed: () => Navigator.pop(context, false),
//                 child: Text('لغو'),
//               ),
//               TextButton(
//                 onPressed: () => Navigator.pop(context, true),
//                 child: Text('حذف'),
//               ),
//             ],
//           ),
//     );

//     if (confirm == true) {
//       await NotesDatabase.instance.deleteFolderRecursive(folder.id!);

//       // اگر فولدر جاری خود صفحه حذف شد، به صفحه قبلی برگرد
//       if (widget.currentFolder?.id == folder.id) {
//         if (context.mounted) Navigator.pop(context);
//       } else {
//         await _loadData(); // فقط دیتا را لود کن
//       }
//     }
//     // غیرفعال کردن حالت انتخاب پس از اتمام کار
//     _disableSelectionMode();
//   }

//   Future<void> _showDeleteNoteDialog(NoteModel note) async {
//     final confirm = await showDialog<bool>(
//       context: context,
//       builder:
//           (context) => AlertDialog(
//             title: const Text('حذف یادداشت'),
//             content: const Text(
//               'آیا مطمئن هستید که می‌خواهید این یادداشت را حذف کنید؟',
//             ),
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

//     if (confirm == true) {
//       await NotesDatabase.instance.deleteNote(note.id!);

//       // آپدیت UI
//       await _loadData();
//       if (context.mounted) {
//         ScaffoldMessenger.of(
//           context,
//         ).showSnackBar(const SnackBar(content: Text('یادداشت حذف شد')));
//       }
//     }
//     // غیرفعال کردن حالت انتخاب پس از اتمام کار
//     _disableSelectionMode();
//   }
// */
//   @override
//   Widget build(BuildContext context) {
//     /*
//     final deletableItem = selectedFolderForDelete ?? selectedNoteForDelete;
//     final isFolder = selectedFolderForDelete != null;
// */
//     return Scaffold(
//       appBar: AppBar(
//         backgroundColor:
//             widget.currentFolder == null
//                 ? Colors.blueGrey
//                 : widget.currentFolder!.color,
//         title: Text(
//           controller.selectedList.isEmpty
//               ? title
//               : controller.selectedList.length.toString(),
//         ),
//         leading:
//             controller.selectedList.isEmpty
//                 ? null
//                 : IconButton(onPressed: () {}, icon: Icon(Icons.close)),
//         actions:
//             controller.selectedList.isEmpty
//                 ? [
//                   IconButton(
//                     onPressed: () {},
//                     icon: Icon(Icons.create_new_folder),
//                   ),
//                   IconButton(
//                     onPressed: () {},
//                     icon: const Icon(Icons.note_add),
//                   ),
//                 ]
//                 : [
//                   IconButton(
//                     onPressed: () {},
//                     icon: const Icon(Icons.drive_file_move_rtl),
//                   ),
//                   IconButton(onPressed: () {}, icon: const Icon(Icons.delete)),
//                 ],
//       ),
//       body:
//           folders.isEmpty && notes.isEmpty
//               ? Center(
//                 child: Text(
//                   'محتوایی وجود ندارد',
//                   style: TextStyle(fontWeight: FontWeight.bold, fontSize: 17),
//                 ),
//               )
//               : SingleChildScrollView(
//                 child: Column(
//                   children: [
//                     if (folders.isNotEmpty) ...[
//                       const Padding(
//                         padding: EdgeInsets.symmetric(
//                           vertical: 8.0,
//                           horizontal: 16,
//                         ),
//                         child: Text(
//                           'پوشه‌ها',
//                           style: TextStyle(fontWeight: FontWeight.bold),
//                         ),
//                       ),

//                       ListView.separated(
//                         separatorBuilder: (context, index) => const Divider(),
//                         itemCount: folders.length,
//                         physics: NeverScrollableScrollPhysics(),
//                         shrinkWrap: true,
//                         itemBuilder: (context, index) {
//                           FolderModel f = folders[index];
//                           return ListTile(
//                             onLongPress: () => _enableSelectionMode(true, f),
//                             tileColor:
//                                 selectedFolderForDelete == f
//                                     ? f.color.withOpacity(0.2)
//                                     : null,
//                             leading: Icon(Icons.folder, color: f.color),
//                             title: Text(f.title),
//                             trailing: const Icon(Icons.chevron_right),

//                             onTap: () {
//                               // اگر در حالت انتخاب باشیم، کاری نکن
//                               if (isSelectionMode) return;

//                               Navigator.push(
//                                 context,
//                                 MaterialPageRoute(
//                                   builder: (_) => FolderPage(currentFolder: f),
//                                 ),
//                               ).then(
//                                 // بروزرسانی پس از برگشت از زیرپوشه
//                                 (_) => _loadData(),
//                               );
//                             },
//                           );
//                         },
//                       ),
//                     ],
//                     if (notes.isNotEmpty) ...[
//                       const Padding(
//                         padding: EdgeInsets.symmetric(
//                           vertical: 8.0,
//                           horizontal: 16,
//                         ),
//                         child: Text(
//                           'یادداشت‌ها',
//                           style: TextStyle(fontWeight: FontWeight.bold),
//                         ),
//                       ),
//                       ListView.separated(
//                         itemCount: notes.length,
//                         physics: NeverScrollableScrollPhysics(),
//                         shrinkWrap: true,
//                         itemBuilder: (context, index) {
//                           NoteModel n = notes[index];
//                           return ListTile(
//                             // === onLongPress برای انتخاب و حذف ===
//                             onLongPress: () => _enableSelectionMode(false, n),

//                             // === رنگ پس‌زمینه در حالت انتخاب ===
//                             tileColor:
//                                 selectedNoteForDelete == n
//                                     ? Colors.grey.withOpacity(0.2)
//                                     : null,

//                             leading: const Icon(Icons.note),
//                             title: Text(n.title),
//                             subtitle: Text(
//                               JalaliHelper.formatForDisplay(n.lastUpdateJalali),
//                             ),
//                             onTap: () async {
//                               // اگر در حالت انتخاب باشیم، کاری نکن
//                               if (isSelectionMode) return;

//                               await Navigator.push(
//                                 context,
//                                 MaterialPageRoute(
//                                   builder: (_) => NoteEditorPage(note: n),
//                                 ),
//                               );
//                               _loadData(); // بروزرسانی پس از ویرایش یا حذف در NoteEditor
//                             },
//                           );
//                         },
//                         separatorBuilder: (context, index) => const Divider(),
//                       ),
//                     ],
//                   ],
//                 ),
//               ),
//     );
//   }
// }
