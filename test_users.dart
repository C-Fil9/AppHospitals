import 'package:mongo_dart/mongo_dart.dart';

void main() async {
  final db = await Db.create('mongodb+srv://chau:chau12345@cluster0.twylnuq.mongodb.net/BV?retryWrites=true&w=majority');
  try {
    await db.open();
    print('Connected: ${db.isConnected}');
    final usersCol = db.collection('users');
    final users = await usersCol.find().toList();
    print('Users collection count: ${users.length}');
    for (var u in users) {
      print('User: ${u}');
    }
  } catch (e) {
    print('Error: $e');
  } finally {
    await db.close();
  }
}
