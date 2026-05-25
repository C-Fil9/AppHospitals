import 'package:equatable/equatable.dart';

class Doctor extends Equatable {
  final String id;
  final String name;
  final String specialty;
  final double rating;
  final String imageUrl;
  final String avatar;
  final String hospital;
  final num price;
  final bool isAvailable;
  final int experience;
  final String about;
  final String phone;
  final List<String> symptoms;
  final List<dynamic> schedule;

  const Doctor({
    required this.id,
    required this.name,
    required this.specialty,
    required this.rating,
    this.imageUrl = '',
    this.avatar = '',
    this.hospital = '',
    this.price = 0,
    this.isAvailable = true,
    required this.experience,
    this.about = '',
    this.phone = '',
    this.symptoms = const [],
    this.schedule = const [],
  });

  @override
  List<Object?> get props => [
        id,
        name,
        specialty,
        rating,
        imageUrl,
        avatar,
        hospital,
        price,
        isAvailable,
        experience,
        about,
        phone,
        symptoms,
        schedule,
      ];
}
