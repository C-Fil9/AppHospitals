import 'package:mongo_dart/mongo_dart.dart';
import 'dart:io';

void main() async {
  // Load .env
  final file = File('.env');
  if (!file.existsSync()) {
    print('Error: .env file not found');
    return;
  }
  
  final lines = file.readAsLinesSync();
  String? uri;
  for (var line in lines) {
    if (line.startsWith('MONGODB_URI=')) {
      uri = line.split('MONGODB_URI=')[1].trim();
      break;
    }
  }

  if (uri == null) {
    print('Error: MONGODB_URI not found in .env');
    return;
  }

  print('Connecting to MongoDB...');
  try {
    final db = await Db.create(uri);
    await db.open();
    print('Connected successfully!');
    
    final collection = db.collection('appointments');
    print('Attempting to insert dummy appointment...');
    try {
      final result = await collection.insertOne({
        'patientId': 'test_patient',
        'patientName': 'Test Name',
        'doctorId': 'test_doctor',
        'doctorName': 'Test Doctor',
        'dateTime': DateTime.now().toIso8601String(),
        'symptoms': 'Test symptoms',
        'status': 'pending',
        'createdAt': DateTime.now().toIso8601String(),
        'price': 100000,
        'paymentMethod': 'counter',
        'paymentStatus': 'unpaid'
      });
      
      print('Insert Success: ${result.isSuccess}');
      if (!result.isSuccess) {
        print('Write Error: ${result.writeError?.errmsg}');
      } else {
        // Clean up
        await collection.deleteOne({'_id': result.id});
        print('Dummy record deleted.');
      }
    } catch (e) {
      print('Insert Exception: $e');
    }
    
    await db.close();
  } catch (e) {
    print('Error connecting: $e');
  }
}
