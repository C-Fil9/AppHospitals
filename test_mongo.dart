import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:fluuter_apphospital/data/datasources/mongodb_datasource.dart';
import 'package:fluuter_apphospital/core/constants/api_constants.dart';

void main() async {
  dotenv.testLoad(
    fileInput: '''
MONGODB_URI=mongodb+srv://chau:chau12345@cluster0.twylnuq.mongodb.net/BV?retryWrites=true&w=majority
JWT_SECRET=b825692c9f61da3b0b9cfd4d95f80a35fd054b258d5c141f180aaea0f992d0cc
EMAIL_USER=dawndz12345@gmail.com
EMAIL_PASS=sxlxfluweycaguxr
''',
  );

  print('URI: ${ApiConstants.mongoConnectionString}');
  final ds = MongoDbDatasource();
  try {
    print('Connecting...');
    final db = await ds.database;
    print('Connected successfully: ${db.isConnected}');
    await ds.close();
  } catch (e, stack) {
    print('Error: $e');
    print(stack);
  }
}
