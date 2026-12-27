/// Une école à créer, et le compte de direction qui l'administrera.
class NewSchool {
  final String name;
  final String country;
  final String city;
  final String district;
  final String municipality;
  final String address;
  final String phone;
  final String email;
  final String headFirstName;
  final String headLastName;
  final String headEmail;
  final String headPassword;

  const NewSchool({
    required this.name,
    required this.country,
    required this.city,
    required this.district,
    required this.municipality,
    required this.address,
    required this.phone,
    required this.email,
    required this.headFirstName,
    required this.headLastName,
    required this.headEmail,
    required this.headPassword,
  });
}
