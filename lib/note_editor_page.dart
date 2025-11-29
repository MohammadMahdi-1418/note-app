import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:flutter_quill/flutter_quill.dart';
import 'package:flutter_quill_extensions/flutter_quill_extensions.dart';
import 'package:note/model/jalali_helper.dart';
import 'package:note/model/note_database.dart';
import 'package:note/model/note_model.dart';
// import 'package:share_plus/share_plus.dart';

// ignore: must_be_immutable
class NoteEditorPage extends StatefulWidget {
  NoteModel note;
  NoteEditorPage({super.key, required this.note});

  @override
  State<NoteEditorPage> createState() => _NoteEditorPageState();
}

class _NoteEditorPageState extends State<NoteEditorPage> {
  late QuillController _controller;
  final FocusNode _focusNode = FocusNode();
  final ScrollController _scrollController = ScrollController();
  final TextEditingController _titleController = TextEditingController();

  double _fontSize = 16; // پیش‌فرض سایز فونت

  @override
  void initState() {
    super.initState();

    _titleController.text = widget.note.title;

    if (widget.note.richContentJson.isEmpty) {
      _controller = QuillController.basic();
    } else {
      try {
        final jsonData = jsonDecode(widget.note.richContentJson);
        _controller = QuillController(
          document: Document.fromJson(jsonData),
          selection: const TextSelection.collapsed(offset: 0),
        );
      } catch (e) {
        _controller = QuillController.basic();
      }
    }
  }

  void _changeFontSize(double size) {
    setState(() {
      _fontSize = size;
      _controller.formatSelection(
        Attribute.fromKeyValue('size', size.toInt().toString()),
      );
    });
  }

  Future<void> _saveNote({bool shouldPop = false}) async {
    final updatedNote = widget.note.copy(
      title: _titleController.text,
      richContentJson: jsonEncode(_controller.document.toDelta().toJson()),
      lastUpdateJalali: JalaliHelper.toStorage(DateTime.now()),
    );

    if (updatedNote.id == null) {
      // اگر نوت جدید است و محتوای آن خالی است، نیازی به ذخیره نیست
      if (updatedNote.title == 'یادداشت جدید' &&
          updatedNote.richContentJson.isEmpty) {
        // حذف نوت خالی در اینجا انجام می‌شود
        // از آنجا که این نوت هنوز id ندارد، نیازی به حذف از دیتابیس نیست، فقط نباید ذخیره شود.
        // اما اگر در متد _addNote قبلاً ذخیره شده، باید بررسی و حذف شود.
        // *چون منطق شما در _addNote است، فعلاً چیزی اضافه نمی‌کنیم تا منطق شما را نشکند.*
      } else {
        await NotesDatabase.instance.createNote(updatedNote);
      }
    } else {
      await NotesDatabase.instance.updateNote(updatedNote);
    }

    // فقط اگر پرچم shouldPop درست بود، از صفحه خارج شو
    if (shouldPop && context.mounted) {
      Navigator.pop(context, true);
    }
  }

  @override
  Widget build(BuildContext context) {
    // سایزهای فونت دو دو
    final fontSizes = [14, 16, 18, 20, 22, 24, 26, 28, 30];

    return PopScope(
      canPop: false, // جلوگیری موقت از برگشت
      onPopInvoked: (didPop) async {
        if (didPop) return;
        await _saveNote(shouldPop: true); // ذخیره و سپس برگشت
      },
      child: Scaffold(
        appBar: AppBar(
          title: const Text("ویرایشگر یادداشت"),
          actions: [
            IconButton(
              icon: const Icon(Icons.save),
              onPressed: () async {
                await _saveNote(shouldPop: true);
              },
            ),
          ],
        ),
        body: Column(
          children: [
            // فیلد عنوان نوت
            Padding(
              padding: const EdgeInsets.all(12.0),
              child: TextField(
                controller: _titleController,
                decoration: const InputDecoration(
                  labelText: 'عنوان نوت',
                  border: OutlineInputBorder(),
                ),
              ),
            ),

            // toolbar
            QuillSimpleToolbar(
              controller: _controller,
              config: QuillSimpleToolbarConfig(
                showFontFamily: false,
                showFontSize: false,
                showSubscript: false,
                showSuperscript: false,
                showColorButton: true,
                showBoldButton: true,
                showItalicButton: true,
                showUnderLineButton: true,
                showStrikeThrough: true,
                multiRowsDisplay: false,
              ),
            ),

            SizedBox(
              height: 40,
              child: ListView.builder(
                itemCount: fontSizes.length,
                scrollDirection: Axis.horizontal,
                itemBuilder: (context, index) {
                  final size = fontSizes[index];
                  final isSelected = _fontSize == size;
                  return Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 4),
                    child: InkWell(
                      onTap: () => _changeFontSize(size.toDouble()),
                      child: Container(
                        height: 30,
                        width: 40,
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(10),
                          color: isSelected ? Colors.blue : Colors.grey[300],
                        ),
                        alignment: Alignment.center,
                        child: Text(
                          size.toString(),
                          style: TextStyle(
                            color: isSelected ? Colors.white : Colors.black,
                          ),
                        ),
                      ),
                    ),
                  );
                },
              ),
            ),

            Expanded(
              child: Padding(
                padding: const EdgeInsets.all(12.0),
                child: QuillEditor(
                  controller: _controller,
                  focusNode: _focusNode,
                  scrollController: _scrollController,
                  config: QuillEditorConfig(
                    padding: EdgeInsets.zero,
                    embedBuilders: FlutterQuillEmbeds.editorBuilders(),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
