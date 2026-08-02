class NameModel {
  final String firstname;
  final String lastname;

  const NameModel({
    required this.firstname,
    required this.lastname,
  });

  String get fullName => '$firstname $lastname'.trim();

  factory NameModel.fromJson(Map<String, dynamic> json) {
    return NameModel(
      firstname: json['firstname'] as String? ?? '',
      lastname: json['lastname'] as String? ?? '',
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'firstname': firstname,
      'lastname': lastname,
    };
  }

  NameModel copyWith({
    String? firstname,
    String? lastname,
  }) {
    return NameModel(
      firstname: firstname ?? this.firstname,
      lastname: lastname ?? this.lastname,
    );
  }
}

class GeolocationModel {
  final String lat;
  final String long;

  const GeolocationModel({
    required this.lat,
    required this.long,
  });

  factory GeolocationModel.fromJson(Map<String, dynamic> json) {
    return GeolocationModel(
      lat: json['lat'] as String? ?? '',
      long: json['long'] as String? ?? '',
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'lat': lat,
      'long': long,
    };
  }

  GeolocationModel copyWith({
    String? lat,
    String? long,
  }) {
    return GeolocationModel(
      lat: lat ?? this.lat,
      long: long ?? this.long,
    );
  }
}

class AddressModel {
  final String city;
  final String street;
  final int number;
  final String zipcode;
  final GeolocationModel? geolocation;

  const AddressModel({
    required this.city,
    required this.street,
    required this.number,
    required this.zipcode,
    this.geolocation,
  });

  String get formattedAddress => '$number $street, $city, $zipcode';

  factory AddressModel.fromJson(Map<String, dynamic> json) {
    return AddressModel(
      city: json['city'] as String? ?? '',
      street: json['street'] as String? ?? '',
      number: (json['number'] as num?)?.toInt() ?? 0,
      zipcode: json['zipcode'] as String? ?? '',
      geolocation: json['geolocation'] != null &&
              json['geolocation'] is Map<String, dynamic>
          ? GeolocationModel.fromJson(
              json['geolocation'] as Map<String, dynamic>,
            )
          : null,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'city': city,
      'street': street,
      'number': number,
      'zipcode': zipcode,
      if (geolocation != null) 'geolocation': geolocation!.toJson(),
    };
  }

  AddressModel copyWith({
    String? city,
    String? street,
    int? number,
    String? zipcode,
    GeolocationModel? geolocation,
  }) {
    return AddressModel(
      city: city ?? this.city,
      street: street ?? this.street,
      number: number ?? this.number,
      zipcode: zipcode ?? this.zipcode,
      geolocation: geolocation ?? this.geolocation,
    );
  }
}

class UserModel {
  final int id;
  final String email;
  final String username;
  final NameModel? name;
  final AddressModel? address;
  final String phone;

  const UserModel({
    required this.id,
    required this.email,
    required this.username,
    this.name,
    this.address,
    required this.phone,
  });

  factory UserModel.fromJson(Map<String, dynamic> json) {
    return UserModel(
      id: (json['id'] as num?)?.toInt() ?? 0,
      email: json['email'] as String? ?? '',
      username: json['username'] as String? ?? '',
      name: json['name'] != null && json['name'] is Map<String, dynamic>
          ? NameModel.fromJson(json['name'] as Map<String, dynamic>)
          : null,
      address: json['address'] != null && json['address'] is Map<String, dynamic>
          ? AddressModel.fromJson(json['address'] as Map<String, dynamic>)
          : null,
      phone: json['phone'] as String? ?? '',
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'email': email,
      'username': username,
      if (name != null) 'name': name!.toJson(),
      if (address != null) 'address': address!.toJson(),
      'phone': phone,
    };
  }

  UserModel copyWith({
    int? id,
    String? email,
    String? username,
    NameModel? name,
    AddressModel? address,
    String? phone,
  }) {
    return UserModel(
      id: id ?? this.id,
      email: email ?? this.email,
      username: username ?? this.username,
      name: name ?? this.name,
      address: address ?? this.address,
      phone: phone ?? this.phone,
    );
  }
}
