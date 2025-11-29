import 'dart:developer';
import 'package:note/main.dart';
import 'package:note/model/note_model.dart'; //
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:note/model/jalali_helper.dart';
import 'package:note/model/note_database.dart';
import 'package:note/note_editor_page.dart';

class TestFolderPageController extends GetxController {
  late Rx<FolderModel> folder;
  RxString title = ''.obs;
  RxList<ItemModel> selectedList = RxList();
  RxList<FolderModel> folderList = RxList();
  RxList<NoteModel> noteList = RxList();
  RxBool isLoading = false.obs;

  @override
  void onInit() {
    // TODO: implement onInit
    super.onInit();
    folder = (Get.arguments as Rx<FolderModel>?) ?? defultFolder;
    loadData();
  }

  Future<void> loadData() async {
    isLoading.value = true;
    folderList.clear();
    noteList.clear();
    NotesDatabase database = NotesDatabase.instance;
    int fatherId = folder.value.id ?? 0;
    List<NoteModel> notes = await database.getNotesByFolder(fatherId);
    List<FolderModel> folders = await database.getFoldersByFatherId(fatherId);
    folderList.addAll(folders);
    noteList.addAll(notes);

    isLoading.value = false;

    database.logAllData();
  }

  void addFolder(bool isNew) async {
    String folderName = '';

    // 🟢 اصلاح مشکل: تعریف صریح Rx<Color> برای جلوگیری از خطای MaterialColor
    Rx<Color> folderColor = Colors.deepPurple.obs;

    final availableColors = [
      Colors.deepPurple,
      Colors.blue.shade700,
      Colors.blueAccent,
      Colors.green.shade600,
      Colors.teal,
      Colors.greenAccent,
      Colors.orange.shade600,
      Colors.amber.shade600,
      Colors.yellow,
      Colors.red.shade600,
      Colors.pink,
      Colors.blueGrey,
      Colors.brown,
    ];

    Get.dialog(
      AlertDialog(
        title: Text(isNew ? 'ایجاد پوشه جدید' : 'ویرایش پوشه'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              decoration: InputDecoration(labelText: 'نام پوشه'),
              onChanged: (value) => folderName = value,
            ),
            SizedBox(height: 20),
            Text('انتخاب رنگ پوشه:'),
            SizedBox(height: 10),
            SizedBox(
              height: 50,
              child: ListView.builder(
                scrollDirection: Axis.horizontal,
                itemCount: availableColors.length,
                itemBuilder: (context, index) {
                  final color = availableColors[index];
                  return Obx(
                    // 🟢 استفاده از Obx برای رفرش فقط بخش رنگی
                    () => GestureDetector(
                      onTap: () {
                        folderColor.value = color; // به‌روزرسانی مقدار Rx
                      },
                      child: Container(
                        margin: EdgeInsets.symmetric(horizontal: 8),
                        width: 28,
                        height: 28,
                        decoration: BoxDecoration(
                          color: color,
                          shape: BoxShape.circle,
                          // 🟢 مقایسه با .value
                          border:
                              folderColor.value == color
                                  ? Border.all(width: 3, color: Colors.black)
                                  : null,
                        ),
                      ),
                    ),
                  );
                },
              ),
            ),
          ],
        ),
        actions: [
          TextButton(onPressed: () => Get.back(), child: Text('لغو')),
          TextButton(
            onPressed: () async {
              log(folderName.trim());
              if (folderName.trim().isEmpty) return;
              FolderModel newFolder = FolderModel(
                title: folderName,
                color: folderColor.value,
                fatherId: isNew ? folder.value.id : folder.value.fatherId,
                id: isNew ? null : folder.value.id,
              );
              if (isNew == false) {
                folder.value = newFolder;
              }
              isNew
                  ? await NotesDatabase.instance.createFolder(newFolder)
                  : await NotesDatabase.instance.updateFolder(newFolder);

              // 🟢 بارگذاری مجدد برای به‌روزرسانی لیست
              await loadData();

              Get.back();
            },
            child: Text('ذخیره'),
          ),
        ],
      ),
    );
  }

  void addNote() async {
    final newNote = NoteModel(
      title: 'یادداشت جدید',
      richContentJson: '',
      fatherId: folder.value.id,
      isFavorite: false,
      lastUpdateJalali: JalaliHelper.toStorage(DateTime.now()),
    );

    // ۲. باز کردن صفحه ویرایشگر و ارسال نوت جدید
    await Get.to(NoteEditorPage(note: newNote));
    await loadData();
  }

  void delete() async {
    if (selectedList.isEmpty) return;

    Get.defaultDialog(
      title: 'تأیید حذف',
      middleText:
          'آیا مطمئنید که می‌خواهید ${selectedList.length} مورد انتخابی را حذف کنید؟\n\nتوجه: حذف پوشه‌ها، تمامی زیرپوشه‌ها و یادداشت‌های داخل آن‌ها را برای همیشه پاک می‌کند.',

      // دکمه لغو
      onCancel: () {
        Get.back(); // بستن دایالوگ
      },

      // دکمه تأیید (حذف)
      onConfirm: () async {
        Get.back(); // ابتدا دایالوگ را ببند

        // 2. شروع عملیات حذف (کد موجود شما)
        isLoading.value = true;

        // کپی کردن لیست برای جلوگیری از مشکل در حلقه حذف
        List<ItemModel> itemsToDelete = List.from(selectedList);

        for (ItemModel selected in itemsToDelete) {
          NotesDatabase database = NotesDatabase.instance;

          if (selected.id != null) {
            if (selected is FolderModel) {
              await database.deleteFolderRecursive(selected.id!);
            } else if (selected is NoteModel) {
              await database.deleteNote(selected.id!);
            }
          }
        }

        // 3. به‌روزرسانی UI پس از حذف
        selectedList.clear();
        await loadData();

        // 💡 می‌توانید یک پیام موفقیت (Snackbar) نیز نمایش دهید
        Get.snackbar(
          'حذف موفق',
          'موارد انتخابی با موفقیت حذف شدند.',
          snackPosition: SnackPosition.BOTTOM,
          backgroundColor: Colors.green,
          colorText: Colors.white,
        );
      },

      // سفارشی‌سازی ظاهر دکمه‌ها
      textConfirm: 'حذف کن',
      confirmTextColor: Colors.white,
      textCancel: 'لغو',
      cancelTextColor: folder.value.color,
      buttonColor: folder.value.color,
    );
  }
}

/*

  void _addFolder() async {
    // ... (منطق _addFolder بدون تغییر) ...
    String folderName = '';
    Color folderColor = Colors.blueAccent;

    final availableColors = [
      Colors.blueGrey,
      Colors.blueAccent,
      Colors.greenAccent,
      Colors.amber,
      Colors.pink,
    ];

    await showDialog(
      context: context,
      builder:
          (context) => StatefulBuilder(
            builder:
                (context, setState) => AlertDialog(
                  title: Text('ایجاد پوشه جدید'),
                  content: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      TextField(
                        decoration: InputDecoration(labelText: 'نام پوشه'),
                        onChanged: (value) => folderName = value,
                      ),
                      SizedBox(height: 20),
                      Text('انتخاب رنگ پوشه:'),
                      SizedBox(height: 10),
                      SizedBox(
                        height: 50, // ارتفاع container برای لیست رنگ‌ها
                        child: ListView.builder(
                          scrollDirection: Axis.horizontal,
                          itemCount: availableColors.length,
                          itemBuilder: (context, index) {
                            final color = availableColors[index];
                            return GestureDetector(
                              onTap: () {
                                setState(() {
                                  folderColor = color;
                                });
                              },
                              child: Container(
                                margin: EdgeInsets.symmetric(horizontal: 8),
                                width: 30,
                                height: 30,
                                decoration: BoxDecoration(
                                  color: color,
                                  shape: BoxShape.circle,
                                  border:
                                      folderColor == color
                                          ? Border.all(
                                            width: 3,
                                            color: Colors.black,
                                          )
                                          : null,
                                ),
                              ),
                            );
                          },
                        ),
                      ),
                    ],
                  ),
                  actions: [
                    TextButton(
                      onPressed: () => Navigator.pop(context),
                      child: Text('لغو'),
                    ),
                    TextButton(
                      onPressed: () async {
                        if (folderName.trim().isEmpty) return;
                        final newFolder = FolderModel(
                          title: folderName,
                          color: folderColor,
                          fatherId: widget.currentFolder?.id,
                        );
                        await NotesDatabase.instance.createFolder(newFolder);
                        await _loadData();
                        Navigator.pop(context);
                      },
                      child: Text('ذخیره'),
                    ),
                  ],
                ),
          ),
    );
  }

  void _addNote() async {
    // ۱. ایجاد یک مدل نوت موقت و خالی بدون ID
    final newNote = NoteModel(
      title: 'یادداشت جدید',
      richContentJson: '',
      fatherId: widget.currentFolder?.id,
      isFavorite: false,
      lastUpdateJalali: JalaliHelper.formatJalali(DateTime.now()),
    );

    // ۲. باز کردن صفحه ویرایشگر و ارسال نوت جدید
    await Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => NoteEditorPage(note: newNote)),
    );

    // ۳. به‌روزرسانی لیست ویو
    _loadData();
  }

  Future<void> _deleteFolderDialog(FolderModel folder) async {
    final confirm = await showDialog<bool>(
      context: context,
      builder:
          (context) => AlertDialog(
            title: Text('حذف پوشه'),
            content: Text(
              'آیا مطمئن هستید که می‌خواهید این پوشه و تمام زیرپوشه‌ها و یادداشت‌های آن حذف شود؟',
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(context, false),
                child: Text('لغو'),
              ),
              TextButton(
                onPressed: () => Navigator.pop(context, true),
                child: Text('حذف'),
              ),
            ],
          ),
    );

    if (confirm == true) {
      await NotesDatabase.instance.deleteFolderRecursive(folder.id!);

      // اگر فولدر جاری خود صفحه حذف شد، به صفحه قبلی برگرد
      if (widget.currentFolder?.id == folder.id) {
        if (context.mounted) Navigator.pop(context);
      } else {
        await _loadData(); // فقط دیتا را لود کن
      }
    }
    // غیرفعال کردن حالت انتخاب پس از اتمام کار
    _disableSelectionMode();
  }


 */

//   move() {
//     for (ItemModel element in selectedList) {
//       element;
//     }
//   }
// }
