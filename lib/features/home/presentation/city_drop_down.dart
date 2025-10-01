import 'package:flutter/material.dart';

List<String> egyptCities = [
  "Cairo",
  "Alexandria",
  "Giza",
  "Sharm El-Sheikh",
  "Hurghada",
  "Luxor",
  "Aswan",
  "Mansoura",
  "Ismailia",
  "Port Said",
  "Suez",
];

class CityDropdown extends StatefulWidget {
  final Function(String) onCitySelected;
  const CityDropdown({super.key, required this.onCitySelected});

  @override
  State<CityDropdown> createState() => CityDropdownState();
}

class CityDropdownState extends State<CityDropdown> {
  String? selectedCity = "Cairo";

  @override
  Widget build(BuildContext context) {
    return DropdownButtonFormField<String>(
      value: selectedCity,
      items: egyptCities
          .map((city) => DropdownMenuItem(
        value: city,
        child: Text(city),
      ))
          .toList(),
      onChanged: (value) {
        setState(() {
          selectedCity = value;
        });
        widget.onCitySelected(value!);
      },
      decoration: InputDecoration(
        filled: true,
        fillColor: Colors.white.withOpacity(0.2),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(18),
          borderSide: BorderSide.none,
        ),
      ),
      dropdownColor: Colors.black87,
      style: const TextStyle(color: Colors.white),
      icon: const Icon(Icons.arrow_drop_down, color: Colors.white),
    );
  }
}
