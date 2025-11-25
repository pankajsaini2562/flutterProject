import 'dart:io';
import 'dart:typed_data';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:geolocator/geolocator.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';

void main() => runApp(const MyApp());

class MyApp extends StatelessWidget {
  const MyApp({super.key});
  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      home: PatientScreen(),
      debugShowCheckedModeBanner: false,
    );
  }
}

class Patient {
  final String name;
  final String age;
  final String medical;
  final String hospital;
  final bool isEmergency;
  final Uint8List? photo;
  final double? lat;
  final double? lng;

  Patient({
    required this.name,
    required this.age,
    required this.medical,
    required this.hospital,
    required this.isEmergency,
    this.photo,
    this.lat,
    this.lng,
  });
}

class PatientScreen extends StatefulWidget {
  const PatientScreen({super.key});

  @override
  State<PatientScreen> createState() => _PatientScreenState();
}

class _PatientScreenState extends State<PatientScreen> {
  TextEditingController nameC = TextEditingController();
  TextEditingController ageC = TextEditingController();
  TextEditingController medicalC = TextEditingController();

  String hospital = "City Hospital";
  Uint8List? imageBytes;
  bool emergency = false;
  LatLng? currentLoc;
  GoogleMapController? mapCtrl;

  List<Patient> patients = [];

  Future<void> pickImage(ImageSource src) async {
    final picker = ImagePicker();
    final file = await picker.pickImage(source: src);

    if (file != null) {
      final bytes = await file.readAsBytes();
      setState(() => imageBytes = bytes);
    }
  }

  Future<void> getLocation() async {
    await Permission.location.request();
    Position pos = await Geolocator.getCurrentPosition();
    setState(() => currentLoc = LatLng(pos.latitude, pos.longitude));
    if (mapCtrl != null) {
      mapCtrl!.animateCamera(CameraUpdate.newLatLng(currentLoc!));
    }
  }

  void addPatient() {
    if (nameC.text.isEmpty || ageC.text.isEmpty || medicalC.text.isEmpty) {
      return;
    }

    patients.add(
      Patient(
        name: nameC.text,
        age: ageC.text,
        medical: medicalC.text,
        hospital: hospital,
        isEmergency: emergency,
        photo: imageBytes,
        lat: currentLoc?.latitude,
        lng: currentLoc?.longitude,
      ),
    );

    nameC.clear();
    ageC.clear();
    medicalC.clear();
    imageBytes = null;
    currentLoc = null;

    setState(() {});
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("Patient List")),
      body: SingleChildScrollView(
        child: Column(
          children: [
            Card(
              margin: const EdgeInsets.all(12),
              child: Padding(
                padding: const EdgeInsets.all(10),
                child: Column(
                  children: [
                    TextField(
                      controller: nameC,
                      decoration: const InputDecoration(labelText: "Name"),
                    ),
                    TextField(
                      controller: ageC,
                      decoration: const InputDecoration(labelText: "Age"),
                    ),
                    TextField(
                      controller: medicalC,
                      decoration: const InputDecoration(
                        labelText: "Medical Condition",
                      ),
                    ),
                    const SizedBox(height: 6),

                    DropdownButton(
                      value: hospital,
                      isExpanded: true,
                      items:
                          ["City Hospital", "General Hospital", "Govt Clinic"]
                              .map(
                                (e) =>
                                    DropdownMenuItem(value: e, child: Text(e)),
                              )
                              .toList(),
                      onChanged: (val) => setState(() => hospital = val!),
                    ),

                    SwitchListTile(
                      title: const Text("Accidental/Emergency"),
                      value: emergency,
                      onChanged: (v) => setState(() => emergency = v),
                    ),

                    Row(
                      children: [
                        ElevatedButton(
                          onPressed: () => pickImage(ImageSource.camera),
                          child: const Text("Camera"),
                        ),
                        const SizedBox(width: 10),
                        ElevatedButton(
                          onPressed: () => pickImage(ImageSource.gallery),
                          child: const Text("Gallery"),
                        ),
                      ],
                    ),

                    if (imageBytes != null)
                      Padding(
                        padding: const EdgeInsets.only(top: 8),
                        child: Image.memory(imageBytes!, height: 120),
                      ),

                    const SizedBox(height: 6),
                    ElevatedButton.icon(
                      icon: const Icon(Icons.my_location),
                      label: const Text("Get Location"),
                      onPressed: getLocation,
                    ),

                    if (currentLoc != null)
                      Text(
                        "Lat: ${currentLoc!.latitude}, Lng: ${currentLoc!.longitude}",
                      ),

                    SizedBox(
                      height: 160,
                      child: currentLoc == null
                          ? const Center(child: Text("Location Preview"))
                          : GoogleMap(
                              initialCameraPosition: CameraPosition(
                                target: currentLoc!,
                                zoom: 15,
                              ),
                              markers: {
                                Marker(
                                  markerId: const MarkerId("p"),
                                  position: currentLoc!,
                                ),
                              },
                              onMapCreated: (c) => mapCtrl = c,
                            ),
                    ),

                    const SizedBox(height: 10),
                    ElevatedButton(
                      onPressed: addPatient,
                      child: const Text("Add Patient"),
                    ),
                  ],
                ),
              ),
            ),

            const Padding(
              padding: EdgeInsets.all(12.0),
              child: Text(
                "Registered Patients",
                style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
              ),
            ),

            ListView.builder(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              itemCount: patients.length,
              itemBuilder: (_, i) {
                final p = patients[i];
                return ListTile(
                  leading: p.photo != null
                      ? CircleAvatar(backgroundImage: MemoryImage(p.photo!))
                      : const CircleAvatar(child: Icon(Icons.person)),
                  title: Text(p.name),
                  subtitle: Text("${p.age} yrs • ${p.hospital}"),
                );
              },
            ),
          ],
        ),
      ),
    );
  }
}
