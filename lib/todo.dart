import 'dart:developer';

import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:todo_app_sqflite/todo_database.dart';
import 'package:todo_app_sqflite/todo_modal.dart';
import 'package:intl/intl.dart';

class Todo extends StatefulWidget {
  const Todo({super.key});

  @override
  State createState() => _TodoState();
}

class _TodoState extends State {
  TextEditingController titleController = TextEditingController();
  TextEditingController descriptionController = TextEditingController();
  TextEditingController dateontroller = TextEditingController();

  List<TodoModal> taskList = [];
  List colorlist = [
    Color.fromRGBO(219, 234, 254, 1),
    Color.fromRGBO(226, 252, 225, 1),
    Color.fromRGBO(255, 247, 205, 1),
  ];
  @override
  void initState() {
    super.initState();
    getData();
  }

  void getData() async {
    List<Map> cardList = await TodoDatabase().getTodoItems();
    for (var element in cardList) {
      taskList.add(
        TodoModal(
          title: element['title'],
          desc: element['desc'],
          date: element['date'],
          id: element['id'],
        ),
      );
    }
    log("$taskList");
    setState(() {});
  }

  clearController() {
    titleController.clear();
    descriptionController.clear();
    dateontroller.clear();
  }

  void submit(bool doEdit, [TodoModal? obj]) async {
    if (titleController.text.trim().isNotEmpty &&
        descriptionController.text.trim().isNotEmpty &&
        dateontroller.text.isNotEmpty) {
      if (doEdit) {
        obj!.title = titleController.text;
        obj.desc = descriptionController.text;
        obj.date = dateontroller.text;

        Map<String, dynamic> mapObj = {
          'title': obj.title,
          'date': obj.date,
          'desc': obj.desc,
          'id': obj.id,
        };
        await TodoDatabase().editTodoItem(mapObj);
        log("$taskList");
      } else {
        TodoModal obj = TodoModal(
          title: titleController.text,
          desc: descriptionController.text,
          date: dateontroller.text,
        );

        taskList.add(obj);

        Map<String, dynamic> dataMap = {
          'title': titleController.text,
          'desc': descriptionController.text,
          'date': dateontroller.text,
        };
        TodoDatabase().insertTodoItem(dataMap);
      }
      clearController();

      setState(() {});
      log("$taskList");
    }
  }

  bottomsheet(bool doEdit, [TodoModal? tObj]) {
    showModalBottomSheet(
      isScrollControlled: true,
      context: context,
      builder: (BuildContext context) {
        return Padding(
          padding: const EdgeInsets.all(15),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              Center(
                child: Text(
                  "Add Task",
                  style: GoogleFonts.inter(
                    fontSize: 20,
                    fontWeight: FontWeight.w600,
                    color: Colors.black87,
                  ),
                ),
              ),
              SizedBox(height: 20),
              Text(
                "Title",
                style: GoogleFonts.inter(
                  fontSize: 15,
                  fontWeight: FontWeight.w600,
                  color: Color.fromRGBO(20, 184, 166, 1),
                ),
              ),
              SizedBox(height: 5),
              TextField(
                controller: titleController,
                decoration: InputDecoration(
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(10),
                  ),
                  hintText: "Enter task title",
                  hintStyle: GoogleFonts.inter(
                    fontSize: 14,
                    fontWeight: FontWeight.w400,
                    color: Colors.grey[500],
                  ),
                ),
              ),
              SizedBox(height: 15),
              Text(
                "Description",
                style: GoogleFonts.inter(
                  fontSize: 15,
                  fontWeight: FontWeight.w600,
                  color: Color.fromRGBO(20, 184, 166, 1),
                ),
              ),
              SizedBox(height: 5),
              TextField(
                controller: descriptionController,
                decoration: InputDecoration(
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(10),
                  ),
                  hintText: "Enter task Description",
                  hintStyle: GoogleFonts.inter(
                    fontSize: 14,
                    fontWeight: FontWeight.w400,
                    color: Colors.grey[500],
                  ),
                ),
              ),
              SizedBox(height: 15),
              Text(
                "Date",
                style: GoogleFonts.inter(
                  fontSize: 15,
                  fontWeight: FontWeight.w600,
                  color: Color.fromRGBO(20, 184, 166, 1),
                ),
              ),
              SizedBox(height: 5),
              TextField(
                readOnly: true,
                onTap: () async {
                  DateTime? picked = await showDatePicker(
                    context: context,

                    firstDate: DateTime.now(),
                    lastDate: DateTime(2026),
                  );
                  if (picked != null) {
                    dateontroller.text = DateFormat.yMMMd().format(picked);
                  }
                },
                controller: dateontroller,
                decoration: InputDecoration(
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(10),
                  ),
                  hintText: "Enter due date",
                  hintStyle: GoogleFonts.inter(
                    fontSize: 14,
                    fontWeight: FontWeight.w400,
                    color: Colors.grey[500],
                  ),
                ),
              ),
              SizedBox(height: 20),
              Center(
                child: GestureDetector(
                  onTap: () {
                    submit(doEdit, tObj);
                    clearController();
                    Navigator.of(context).pop();
                    setState(() {});
                  },
                  child: Container(
                    height: 50,
                    width: 330,
                    decoration: BoxDecoration(
                      color: Color.fromRGBO(20, 184, 166, 1),
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Center(
                      child: Text(
                        "Submit",
                        style: GoogleFonts.inter(
                          fontSize: 22,
                          fontWeight: FontWeight.w600,
                          color: Colors.white,
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  Widget taskCard({required int taskIndex}) {
    return Padding(
      padding: const EdgeInsets.all(15),
      child: Container(
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(12),
          color: colorlist[taskIndex % colorlist.length],
        ),
        child: Padding(
          padding: const EdgeInsets.all(15),
          child: Column(
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.start,
                children: [
                  Container(
                    height: 70,
                    width: 70,
                    decoration: BoxDecoration(shape: BoxShape.circle),
                    child: ClipRRect(
                      borderRadius: BorderRadius.circular(70),
                      child: Image.asset("assets/todo.jpg"),
                    ),
                  ),
                  SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          taskList[taskIndex].title,
                          style: GoogleFonts.inter(
                            fontSize: 18,
                            fontWeight: FontWeight.w600,
                            color: Colors.black87,
                          ),
                        ),
                        SizedBox(height: 10),
                        Text(
                          taskList[taskIndex].desc,
                          style: GoogleFonts.inter(
                            fontSize: 14,
                            fontWeight: FontWeight.w400,
                            color: Colors.black54,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              SizedBox(height: 10),
              Row(
                children: [
                  SizedBox(height: 10),
                  Text(
                    taskList[taskIndex].date,
                    style: GoogleFonts.inter(
                      fontSize: 13,
                      fontWeight: FontWeight.w400,
                      color: Colors.grey[600],
                    ),
                  ),
                  Spacer(),
                  GestureDetector(
                    onTap: () {
                      titleController.text = taskList[taskIndex].title;
                      descriptionController.text = taskList[taskIndex].desc;
                      dateontroller.text = taskList[taskIndex].date;

                      bottomsheet(true, taskList[taskIndex]);
                    },
                    child: Icon(
                      Icons.edit,
                      color: Color.fromRGBO(59, 130, 246, 1),
                    ),
                  ),
                  SizedBox(width: 10),
                  GestureDetector(
                    onTap: () async {
                      await TodoDatabase().deleteTodoItem(
                        taskList[taskIndex].id,
                      );
                      taskList.removeAt(taskIndex);
                      setState(() {});
                      log("$taskList");
                    },

                    child: Icon(
                      Icons.delete,
                      color: Color.fromRGBO(239, 68, 68, 1),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Color.fromRGBO(249, 250, 251, 1),
      appBar: AppBar(
        centerTitle: true,
        backgroundColor: Color.fromRGBO(20, 184, 166, 1),
        title: Text(
          "My To-Do's",
          style: GoogleFonts.inter(
            fontSize: 22,
            fontWeight: FontWeight.w600,
            color: Colors.white,
          ),
        ),
      ),
      body: ListView.builder(
        itemCount: taskList.length,
        itemBuilder: (BuildContext context, int index) {
          return taskCard(taskIndex: index);
        },
      ),

      floatingActionButton: FloatingActionButton(
        backgroundColor: Color.fromRGBO(20, 184, 166, 1),
        onPressed: () {
          bottomsheet(false);
        },
        child: Icon(Icons.add, size: 30, color: Colors.white),
      ),
    );
  }
}
