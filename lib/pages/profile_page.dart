import 'dart:io';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'sign_in_page.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class ProfilePage extends StatefulWidget {
  const ProfilePage({super.key});

  @override
  State<ProfilePage> createState() => _ProfilePageState();
}

class _ProfilePageState extends State<ProfilePage> {
  File? _profileImage;
  final ImagePicker _picker = ImagePicker();
  bool _isEditing = false;

  String _name = "Nusrat Jahan";
  String _email = "chownusrat115@gmail.com"; // Made editable
  int _age = 22;
  String _gender = "Female";
  double _height = 150;
  double _weight = 50;

  late TextEditingController _nameController;
  late TextEditingController _emailController; // New controller for email
  late TextEditingController _ageController;
  late TextEditingController _genderController;
  late TextEditingController _heightController;
  late TextEditingController _weightController;

  @override
  void initState() {
    super.initState();
    _nameController = TextEditingController(text: _name);
    _emailController = TextEditingController(text: _email); // Initialize email controller
    _ageController = TextEditingController(text: _age.toString());
    _genderController = TextEditingController(text: _gender);
    _heightController = TextEditingController(text: _height.toString());
    _weightController = TextEditingController(text: _weight.toString());
  }

  @override
  void dispose() {
    _nameController.dispose();
    _emailController.dispose(); // Dispose email controller
    _ageController.dispose();
    _genderController.dispose();
    _heightController.dispose();
    _weightController.dispose();
    super.dispose();
  }

  Future<void> _pickImage() async {
    final XFile? image = await _picker.pickImage(source: ImageSource.gallery, imageQuality: 80);
    if (image != null) {
      setState(() {
        _profileImage = File(image.path);
      });
    }
  }

  void _saveChanges() {
    setState(() {
      _name = _nameController.text;
      _email = _emailController.text; // Save email changes
      _age = int.tryParse(_ageController.text) ?? _age;
      _gender = _genderController.text;
      _height = double.tryParse(_heightController.text) ?? _height;
      _weight = double.tryParse(_weightController.text) ?? _weight;
      _isEditing = false;
    });

    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text("Profile updated successfully")),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Profile"),
        backgroundColor: Colors.lime,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 20),
        child: Column(
          children: [
            // Profile Image
            Stack(
              alignment: Alignment.bottomRight,
              children: [
                CircleAvatar(
                  radius: 70,
                  backgroundColor: Colors.grey[300],
                  backgroundImage: _profileImage != null
                      ? FileImage(_profileImage!) as ImageProvider
                      : const AssetImage("assets/profile_placeholder.jpg"),
                ),
                Positioned(
                  bottom: 0,
                  right: 0,
                  child: InkWell(
                    onTap: _pickImage,
                    child: CircleAvatar(
                      radius: 20,
                      backgroundColor: Colors.lime,
                      child: const Icon(Icons.edit, color: Colors.white, size: 20),
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 20),

            // Name and Email
            _isEditing
                ? Column(
              children: [
                TextField(
                  controller: _nameController,
                  decoration: InputDecoration(
                    labelText: "Name",
                    border: OutlineInputBorder(borderRadius: BorderRadius.circular(15)),
                    prefixIcon: const Icon(Icons.person),
                  ),
                ),
                const SizedBox(height: 10),
                TextField(
                  controller: _emailController,
                  keyboardType: TextInputType.emailAddress,
                  decoration: InputDecoration(
                    labelText: "Email",
                    border: OutlineInputBorder(borderRadius: BorderRadius.circular(15)),
                    prefixIcon: const Icon(Icons.email),
                  ),
                ),
              ],
            )
                : Column(
              children: [
                Text(_name, style: const TextStyle(fontSize: 22, fontWeight: FontWeight.bold)),
                const SizedBox(height: 5),
                Text(_email, style: const TextStyle(fontSize: 16, color: Colors.grey)),
              ],
            ),
            const SizedBox(height: 20),

            // Personal Information Card
            Card(
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
              elevation: 3,
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 15),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        const Text("Personal Information",
                            style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                        IconButton(
                          icon: Icon(_isEditing ? Icons.close : Icons.edit, color: Colors.lime),
                          onPressed: () {
                            setState(() {
                              _isEditing = !_isEditing;
                              if (!_isEditing) {
                                _nameController.text = _name;
                                _emailController.text = _email; // Reset email
                                _ageController.text = _age.toString();
                                _genderController.text = _gender;
                                _heightController.text = _height.toString();
                                _weightController.text = _weight.toString();
                              }
                            });
                          },
                        ),
                      ],
                    ),
                    const SizedBox(height: 15),
                    _isEditing
                        ? Column(
                      children: [
                        TextField(
                          controller: _ageController,
                          keyboardType: TextInputType.number,
                          decoration: const InputDecoration(
                              labelText: "Age", prefixIcon: Icon(Icons.cake)),
                        ),
                        const SizedBox(height: 10),
                        TextField(
                          controller: _genderController,
                          decoration: const InputDecoration(
                              labelText: "Gender", prefixIcon: Icon(Icons.male)),
                        ),
                        const SizedBox(height: 10),
                        TextField(
                          controller: _heightController,
                          keyboardType: TextInputType.number,
                          decoration: const InputDecoration(
                              labelText: "Height (cm)", prefixIcon: Icon(Icons.height)),
                        ),
                        const SizedBox(height: 10),
                        TextField(
                          controller: _weightController,
                          keyboardType: TextInputType.number,
                          decoration: const InputDecoration(
                              labelText: "Weight (kg)", prefixIcon: Icon(Icons.fitness_center)),
                        ),
                      ],
                    )
                        : Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text("Age: $_age"),
                        const SizedBox(height: 5),
                        Text("Gender: $_gender"),
                        const SizedBox(height: 5),
                        Text("Height: $_height cm"),
                        const SizedBox(height: 5),
                        Text("Weight: $_weight kg"),
                      ],
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 20),

            // Save button for edit mode
            if (_isEditing)
              ElevatedButton(
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.lime,
                  foregroundColor: Colors.black,
                  minimumSize: const Size(double.infinity, 55),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
                ),
                onPressed: _saveChanges,
                child: const Text("Save Changes", style: TextStyle(fontSize: 18)),
              ),
            if (_isEditing) const SizedBox(height: 20),

            // About App Card
            Card(
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
              elevation: 3,
              child: ListTile(
                leading: const Icon(Icons.info, color: Colors.lime),
                title: const Text("About App", style: TextStyle(fontWeight: FontWeight.bold)),
                subtitle: const Text("Version 1.0.0\nFlutter Fitness Tracker App"),
                trailing: const Icon(Icons.arrow_forward_ios, size: 16),
                onTap: () {
                  showAboutDialog(
                    context: context,
                    applicationName: "Flutter Fitness Tracker",
                    applicationVersion: "1.0.0",
                    applicationIcon: const Icon(Icons.fitness_center, size: 50, color: Colors.lime),
                    children: [
                      const Text(
                          "This app helps you track your daily calories, macros, and fitness progress."),
                    ],
                  );
                },
              ),
            ),
            const SizedBox(height: 20),

            // Logout Button
            ElevatedButton.icon(
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.white70,
                foregroundColor: Colors.lime,
                minimumSize: const Size(double.infinity, 55),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
              ),
              onPressed: () async {
                await Supabase.instance.client.auth.signOut();
                final prefs = await SharedPreferences.getInstance();
                await prefs.remove('last_email');
                await prefs.remove('last_password');
                if (!mounted) return;
                Navigator.pushReplacement(
                    context, MaterialPageRoute(builder: (_) => const SignInPage()));
              },
              icon: const Icon(Icons.logout),
              label: const Text("Logout", style: TextStyle(fontSize: 18)),
            ),
          ],
        ),
      ),
    );
  }
}
