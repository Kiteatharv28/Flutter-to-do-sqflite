class TodoModal {
  String title;
  String desc;
  String date;
  int? id;

  TodoModal( {this.id ,required this.title, required this.desc, required this.date});

  @override
  String toString() {
    return 'TodoModal{id: $id, title: $title, desc: $desc, date: $date}';
  }
}
