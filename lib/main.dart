import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter/material.dart';
import 'package:flutter_quill/flutter_quill.dart';
import 'package:get/get.dart';
import 'package:note/controller/home_controller.dart';
// import 'package:note/model/jalali_helper.dart';
import 'package:note/model/note_database.dart';
import 'package:note/model/note_model.dart';
import 'package:note/note_editor_page.dart';

// color: const Color.fromARGB(255, 40, 122, 163),
Rx<FolderModel> defultFolder =
    FolderModel(color: Colors.blueGrey, title: 'پوشه اصلی', id: 0).obs;
void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await NotesDatabase.instance.database;

  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return GetMaterialApp(
      title: 'Note App',
      debugShowCheckedModeBanner: false,
      localizationsDelegates: const [
        FlutterQuillLocalizations.delegate,
        GlobalMaterialLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
      ],
      supportedLocales: const [Locale('en', 'US'), Locale('fa', '')],
      locale: const Locale('fa', ''),

      theme: ThemeData(
        primarySwatch: Colors.blueGrey,
        appBarTheme: const AppBarTheme(
          elevation: 0,
          backgroundColor: Colors.blueGrey,
          foregroundColor: Colors.white,
        ),
      ),

      initialRoute: '/folder',
      getPages: [
        GetPage(
          name: '/folder',
          page: () => const TestFolderPage(),
          binding: BindingsBuilder(() {
            final folderRx =
                (Get.arguments as Rx<FolderModel>?) ?? defultFolder;
            Get.put(
              TestFolderPageController(),
              tag: folderRx.value.id.toString(),
            );
          }),
        ),
      ],
    );
  }
}

/*
class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return GetMaterialApp(
      // initialBinding: TestFolderPageBinding(),
      title: 'Note App',
      // initialBinding: MyBindings(),
      debugShowCheckedModeBanner: false,
      localizationsDelegates: [
        FlutterQuillLocalizations.delegate,
        GlobalMaterialLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
      ],
      supportedLocales: const [Locale('en', 'US'), Locale('fa', '')],
      locale: const Locale('fa', ''),

      theme: ThemeData(
        primarySwatch: Colors.blueGrey,
        appBarTheme: const AppBarTheme(
          elevation: 0,
          backgroundColor: Colors.blueGrey,
          foregroundColor: Colors.white,
        ),
      ),

      // getPages: [
      //   // GetPage(
      //   //   name: '/folderPage',
      //   //   page: () => TestFolderPage(),
      //   //   binding: TestFolderPageBinding(),
      //   // ),
      //   // GetPage(
      //   //   name: '/notePage',
      //   //   page: () => NoteEditorPage(),
      //   //   binding: NoteEditorBinding(),
      //   // ),
      // ],
      home: Directionality(
        textDirection: TextDirection.rtl,
        child: TestFolderPage(),
      ),
    );
  }
}
*/
// ignore: must_be_immutable
class TestFolderPage extends StatelessWidget {
  const TestFolderPage({super.key});

  @override
  Widget build(BuildContext context) {
    TestFolderPageController controller = Get.put(
      TestFolderPageController(),
      tag:
          Get.arguments?.value.id.toString() ??
          defultFolder.value.id.toString(),
    );
    return Obx(
      () => Scaffold(
        appBar: AppBar(
          backgroundColor: controller.folder.value.color,
          leading:
              controller.selectedList.isEmpty
                  ? null
                  : IconButton(
                    onPressed: () => controller.selectedList.clear(),
                    icon: Icon(Icons.close),
                  ),

          title:
              controller.selectedList.isEmpty
                  ? Text(controller.folder.value.title)
                  : Center(
                    child: Text(
                      '${controller.selectedList.length} مورد انتخاب شد',
                      style: TextStyle(fontSize: 18),
                    ),
                  ),

          actions:
              controller.selectedList.isEmpty
                  ? [
                    IconButton(
                      onPressed: () => controller.addFolder(true),
                      icon: Icon(Icons.create_new_folder),
                    ),
                    IconButton(
                      onPressed: () => controller.addNote(),
                      icon: const Icon(Icons.note_add),
                    ),
                    if (controller.folder.value.id != 0) ...[
                      IconButton(
                        onPressed: () => controller.addFolder(false),
                        icon: Icon(Icons.draw),
                      ),
                    ],
                  ]
                  : [
                    IconButton(
                      onPressed: () {},
                      icon: const Icon(Icons.drive_file_move_rtl),
                    ),
                    IconButton(
                      onPressed: () => controller.delete(),
                      icon: const Icon(Icons.delete),
                    ),
                  ],
        ),
        body: SafeArea(
          child:
              controller.isLoading.value
                  ? Center(child: Text('loading'))
                  : (controller.folderList.isEmpty &&
                          controller.noteList.isEmpty
                      ? Center(
                        child: Text(
                          'یادداشتی وجود ندارد',
                          style: TextStyle(fontSize: 18),
                        ),
                      )
                      : SingleChildScrollView(
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.start,
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            if (controller.folderList.isNotEmpty) ...[
                              const Padding(
                                padding: EdgeInsets.symmetric(
                                  vertical: 8.0,
                                  horizontal: 16,
                                ),
                                child: Text(
                                  'پوشه‌ها',
                                  style: TextStyle(
                                    fontWeight: FontWeight.bold,
                                    fontSize: 18,
                                  ),
                                ),
                              ),
                              ListView.separated(
                                separatorBuilder:
                                    (context, index) => const Divider(),
                                itemCount: controller.folderList.length,
                                physics: NeverScrollableScrollPhysics(),
                                shrinkWrap: true,
                                itemBuilder: (context, index) {
                                  FolderModel f = controller.folderList[index];
                                  return ListTile(
                                    onLongPress: () {
                                      controller.selectedList.contains(f)
                                          ? controller.selectedList.remove(f)
                                          : controller.selectedList.add(f);
                                    },
                                    tileColor:
                                        controller.selectedList.contains(f)
                                            // ignore: deprecated_member_use
                                            ? Colors.grey.withOpacity(0.2)
                                            : null,
                                    leading: Icon(Icons.folder, color: f.color),
                                    title: Text(f.title),
                                    trailing: const Icon(Icons.chevron_right),

                                    onTap: () async {
                                      if (controller.selectedList.isEmpty) {
                                        await Get.toNamed(
                                          '/folder',
                                          arguments: f.obs,
                                        );
                                        controller.loadData();
                                      } else {
                                        controller.selectedList.contains(f)
                                            ? controller.selectedList.remove(f)
                                            : controller.selectedList.add(f);
                                      }
                                    },
                                  );
                                },
                              ),
                            ],

                            if (controller.noteList.isNotEmpty) ...[
                              const Padding(
                                padding: EdgeInsets.symmetric(
                                  vertical: 8.0,
                                  horizontal: 16,
                                ),
                                child: Text(
                                  'یادداشت ها',
                                  style: TextStyle(
                                    fontWeight: FontWeight.bold,
                                    fontSize: 18,
                                  ),
                                ),
                              ),

                              ListView.separated(
                                physics: NeverScrollableScrollPhysics(),
                                shrinkWrap: true,
                                itemCount: controller.noteList.length,
                                itemBuilder: (context, index) {
                                  NoteModel n = controller.noteList[index];
                                  return ListTile(
                                    onLongPress: () {
                                      controller.selectedList.contains(n)
                                          ? controller.selectedList.remove(n)
                                          : controller.selectedList.add(n);
                                    },
                                    tileColor:
                                        controller.selectedList.contains(n)
                                            // ignore: deprecated_member_use
                                            ? Colors.grey.withOpacity(0.2)
                                            : null,

                                    leading: const Icon(Icons.note),

                                    title: Text(n.title),
                                    subtitle: Text(n.lastUpdateJalali),
                                    onTap: () async {
                                      controller.selectedList.isEmpty
                                          ? Get.to(NoteEditorPage(note: n))
                                          : (controller.selectedList.contains(n)
                                              ? controller.selectedList.remove(
                                                n,
                                              )
                                              : controller.selectedList.add(n));
                                    },
                                  );
                                },
                                separatorBuilder:
                                    (BuildContext context, int index) =>
                                        Divider(),
                              ),
                            ],
                          ],
                        ),
                      )),
        ),
      ),
    );
  }
}


                        /*                      if (controller.folderList.isNotEmpty) ...[
                          GridView.builder(
                            physics: NeverScrollableScrollPhysics(),
                            shrinkWrap: true,
                            itemCount: controller.folderList.length,
                            gridDelegate:
                                SliverGridDelegateWithFixedCrossAxisCount(
                                  crossAxisCount: 5,
                                  crossAxisSpacing: 10,
                                  mainAxisSpacing: 10,
                                ),
                            itemBuilder:
                                (context, index) => Container(
                                  color: controller.folderList[index].color,
                                  alignment: Alignment.center,
                                  height: 50,
                                  width: 50,
                                  child: Text(
                                    controller.folderList[index].title,
                                  ),
                                ),
                          ),
                        ],
*/
                   