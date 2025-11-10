import 'package:flutter/material.dart';
import 'package:camera/camera.dart';
import 'package:flutter_colorpicker/flutter_colorpicker.dart';

class CameraPage extends StatefulWidget {
  const CameraPage({super.key});

  @override
  State<CameraPage> createState() => _CameraPageState();
}

class _CameraPageState extends State<CameraPage> {
  CameraController? _cameraController;
  bool _isCameraInitialized = false;

  Color selectedColor = const Color(0xFF87CEFA);
  String hexCode = "#87CEFA";
  bool showOverlay = false;
  double overlayOpacity = 0.6;

  @override
  void initState() {
    super.initState();
    _initializeCamera();
  }

  Future<void> _initializeCamera() async {
    final cameras = await availableCameras();
    final firstCamera = cameras.first;

    _cameraController = CameraController(
      firstCamera,
      ResolutionPreset.medium,
      enableAudio: false,
    );

    await _cameraController!.initialize();
    if (mounted) {
      setState(() => _isCameraInitialized = true);
    }
  }

  @override
  void dispose() {
    _cameraController?.dispose();
    super.dispose();
  }

  void _openColorPicker() {
    showDialog(
      context: context,
      builder: (context) {
        Color tempColor = selectedColor;
        return AlertDialog(
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
          title: const Text(
            "Pilih Warna Cat",
            style: TextStyle(
              fontFamily: 'KulimPark',
              fontWeight: FontWeight.w600,
            ),
          ),
          content: SingleChildScrollView(
            child: ColorPicker(
              pickerColor: tempColor,
              onColorChanged: (color) => tempColor = color,
              enableAlpha: false,
              pickerAreaHeightPercent: 0.8,
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text("Batal"),
            ),
            ElevatedButton(
              onPressed: () {
                setState(() {
                  selectedColor = tempColor;
                  hexCode =
                      '#${selectedColor.toARGB32().toRadixString(16).toUpperCase().substring(2)}';
                });
                Navigator.pop(context);
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.black87,
              ),
              child: const Text("Pilih", style: TextStyle(color: Colors.white)),
            ),
          ],
        );
      },
    );
  }

  void _toggleOverlay() => setState(() => showOverlay = !showOverlay);

  void _resetOverlay() => setState(() => showOverlay = false);

  @override
  Widget build(BuildContext context) {
    final args = ModalRoute.of(context)!.settings.arguments as Map<String, dynamic>?;
    if (args != null && args['color'] != null) {
      selectedColor = args['color'];
      hexCode = args['hex'];
    }

    return Scaffold(
      backgroundColor: Colors.black,
      body: SafeArea(
        child: Stack(
          children: [
            // Kamera aktif
            if (_isCameraInitialized)
              CameraPreview(_cameraController!)
            else
              const Center(
                child: CircularProgressIndicator(color: Colors.white),
              ),

            // Overlay warna semi transparan
            if (showOverlay)
              Container(
                color: selectedColor.withValues(alpha: overlayOpacity),
              ),

            // Tap layar untuk toggle overlay
            GestureDetector(
              onTap: _toggleOverlay,
              child: Container(color: Colors.transparent),
            ),

            // Kode warna
            Positioned(
              bottom: 130,
              left: 0,
              right: 0,
              child: GestureDetector(
                onTap: _openColorPicker,
                child: Center(
                  child: Container(
                    padding:
                        const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
                    decoration: BoxDecoration(
                      color: Colors.grey.shade300,
                      borderRadius: BorderRadius.circular(30),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withAlpha(40),
                          blurRadius: 5,
                          offset: const Offset(0, 2),
                        ),
                      ],
                    ),
                    child: Text(
                      hexCode,
                      style: const TextStyle(
                        fontFamily: 'KulimPark',
                        fontWeight: FontWeight.w700,
                        color: Colors.black,
                        fontSize: 16,
                      ),
                    ),
                  ),
                ),
              ),
            ),

            // Tombol reset overlay
            if (showOverlay)
              Positioned(
                bottom: 200,
                right: 40,
                child: FloatingActionButton(
                  heroTag: "reset",
                  backgroundColor: Colors.white,
                  onPressed: _resetOverlay,
                  child: const Icon(Icons.refresh, color: Colors.black87),
                ),
              ),

            // Tombol warna aktif
            Positioned(
              bottom: 60,
              right: 40,
              child: GestureDetector(
                onTap: _openColorPicker,
                child: Container(
                  height: 50,
                  width: 50,
                  decoration: BoxDecoration(
                    color: selectedColor,
                    shape: BoxShape.circle,
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withAlpha(60),
                        blurRadius: 6,
                        offset: const Offset(0, 3),
                      ),
                    ],
                  ),
                ),
              ),
            ),

            // Navigasi bawah
            Positioned(
              bottom: 50,
              left: 0,
              right: 0,
              child: Center(
                child: Container(
                  height: 60,
                  width: 150,
                  decoration: BoxDecoration(
                    color: Colors.black87,
                    borderRadius: BorderRadius.circular(40),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withAlpha(60),
                        blurRadius: 6,
                        offset: const Offset(0, 3),
                      ),
                    ],
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                    children: [
                      _navButton(Icons.home, false, context, '/'),
                      _navButton(Icons.camera_alt_outlined, true, context, '/camera'),
                    ],
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _navButton(
      IconData icon, bool isActive, BuildContext context, String route) {
    return GestureDetector(
      onTap: () {
        if (!isActive) Navigator.pushNamed(context, route);
      },
      child: Container(
        height: 40,
        width: 40,
        decoration: BoxDecoration(
          color: isActive ? Colors.white : Colors.transparent,
          shape: BoxShape.circle,
        ),
        child: Icon(
          icon,
          color: isActive ? Colors.black87 : Colors.white,
          size: 22,
        ),
      ),
    );
  }
}