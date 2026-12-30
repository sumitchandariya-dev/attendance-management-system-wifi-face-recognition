
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';

import '../../services/face_verification_service.dart';
import '../shared/role_home.dart';

class FaceRegistration extends StatefulWidget {
  const FaceRegistration({super.key});

  @override
  State<FaceRegistration> createState() => _FaceRegistrationState();
}

class _FaceRegistrationState extends State<FaceRegistration> {
  final ImagePicker _picker = ImagePicker();
  final FaceVerificationService _faceService =
  FaceVerificationService();

  File? _image;
  bool _busy = false;

  Future<void> _pickImage() async {
    try {
      final XFile? picked = await _picker.pickImage(
        source: ImageSource.camera,
        imageQuality: 85,
        maxWidth: 1200,
      );

      if (picked != null && mounted) {
        setState(() {
          _image = File(picked.path);
        });
      }
    } catch (e) {
      _showMessage('Unable to open camera: $e', error: true);
    }
  }

  Future<void> _registerFace() async {
    if (_image == null || _busy) return;

    setState(() {
      _busy = true;
    });

    try {
      await _faceService.registerFace(_image!);

      if (!mounted) return;

      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(
          const SnackBar(
            content: Text('Face registered successfully'),
            duration: Duration(seconds: 2),
            backgroundColor: Colors.green,
            behavior: SnackBarBehavior.floating,
          ),
        );

      await Future.delayed(const Duration(seconds: 2));

      if (!mounted) return;

      Navigator.pop(context, true);
    } catch (e) {
      _showMessage(
        'Face registration failed: ${e.toString()}',
        error: true,
      );
    } finally {
      if (mounted) {
        setState(() {
          _busy = false;
        });
      }
    }
  }

  void _showMessage(String message, {bool error = false}) {
    if (!mounted) return;

    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text(message),
          duration: const Duration(seconds: 3),
          backgroundColor: error ? Colors.red : Colors.green,
          behavior: SnackBarBehavior.floating,
        ),
      );
  }

  @override
  Widget build(BuildContext context) {
    return FeaturePage(
      title: 'Face Registration',
      description:
      'Capture a clear, front-facing photo. JPG and PNG images up to 5 MB are accepted.',
      icon: Icons.face_retouching_natural,
      children: [
        const SizedBox(height: 12),

        Container(
          width: double.infinity,
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(16),
          ),
          child: Column(
            children: [
              if (_image != null)
                ClipRRect(
                  borderRadius: BorderRadius.circular(12),
                  child: Image.file(
                    _image!,
                    height: 230,
                    width: double.infinity,
                    fit: BoxFit.contain,
                  ),
                )
              else
                Container(
                  height: 180,
                  width: double.infinity,
                  decoration: BoxDecoration(
                    color: const Color(0xFFF4F7FC),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: const Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(
                        Icons.face_retouching_natural,
                        size: 65,
                        color: Color(0xFF1479E8),
                      ),
                      SizedBox(height: 10),
                      Text(
                        'No photo captured',
                        style: TextStyle(
                          color: Color(0xFF7A8798),
                        ),
                      ),
                    ],
                  ),
                ),

              const SizedBox(height: 18),

              SizedBox(
                width: double.infinity,
                child: OutlinedButton.icon(
                  onPressed: _busy ? null : _pickImage,
                  icon: const Icon(Icons.camera_alt),
                  label: const Text('Capture Face Photo'),
                ),
              ),

              const SizedBox(height: 10),

              SizedBox(
                width: double.infinity,
                child: FilledButton.icon(
                  onPressed:
                  _busy || _image == null ? null : _registerFace,
                  icon: _busy
                      ? const SizedBox(
                    height: 18,
                    width: 18,
                    child: CircularProgressIndicator(
                      strokeWidth: 2,
                      color: Colors.white,
                    ),
                  )
                      : const Icon(Icons.cloud_upload_outlined),
                  label: Text(
                    _busy ? 'Registering...' : 'Register Face',
                  ),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}
