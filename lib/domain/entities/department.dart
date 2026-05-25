import 'package:equatable/equatable.dart';

class Department extends Equatable {
  final String id;
  final String name;
  final String icon; // Icon name or code
  final String description;

  const Department({
    required this.id,
    required this.name,
    this.icon = '',
    this.description = '',
  });

  @override
  List<Object?> get props => [id, name, icon, description];
}
