import 'dart:async';
import 'dart:convert';
import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:home_widget/home_widget.dart';
import 'package:http/http.dart' as http;
import 'package:intl/intl.dart';
import 'package:myapp/attendance_screen.dart';
import 'package:qr_flutter/qr_flutter.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:myapp/setup_screen.dart';
import 'package:workmanager/workmanager.dart';

const updateQrTask = "updateQrTask";

// This needs to be a top-level function.
@pragma('vm:entry-point')
void callbackDispatcher() {
  Workmanager().executeTask((task, inputData) async {
    if (task == updateQrTask) {
      await _updateWidgetInBackground();
    }
    return Future.value(true);
  });
}

Future<void> _updateWidgetInBackground() async {
  await HomeWidget.setAppGroupId('group.com.example.myapp');

  final prefs = await SharedPreferences.getInstance();
  final studentId = prefs.getString('studentId');

  if (studentId != null) {
    final date = DateFormat('yyyy-MM-dd').format(DateTime.now());
    final qrData = '$studentId/$date/student';

    final Uint8List? pngBytes = await _generateQrImageBytes(qrData);

    if (pngBytes != null) {
      final String base64Image = base64Encode(pngBytes);
      await HomeWidget.saveWidgetData<String>('qr_code_string', base64Image);
      await HomeWidget.updateWidget(
        name: 'QrCodeWidgetProvider',
        androidName: 'QrCodeWidgetProvider',
      );
    }
  }
}

Future<Uint8List?> _generateQrImageBytes(String qrData,
    {double widgetSize = 250.0}) async {
  try {
    final qrCode = QrCode.fromData(
      data: qrData,
      errorCorrectLevel: QrErrorCorrectLevel.L,
    );

    final painter = QrPainter.withQr(
      qr: qrCode,
      gapless: true,
      embeddedImageStyle: null,
      embeddedImage: null,
    );

    final pictureRecorder = ui.PictureRecorder();
    final canvas = Canvas(pictureRecorder);
    painter.paint(canvas, Size(widgetSize, widgetSize));
    final picture = pictureRecorder.endRecording();
    final img = await picture.toImage(widgetSize.toInt(), widgetSize.toInt());
    final byteData = await img.toByteData(format: ui.ImageByteFormat.png);
    return byteData?.buffer.asUint8List();
  } catch (e) {
    debugPrint("Error generating QR image: $e");
    return null;
  }
}

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Workmanager().initialize(
    callbackDispatcher,
  );
  await Workmanager().registerPeriodicTask(
    "1",
    updateQrTask,
    frequency: const Duration(days: 1),
  );

  final prefs = await SharedPreferences.getInstance();
  final studentId = prefs.getString('studentId');

  runApp(MyApp(isFirstLaunch: studentId == null));
}

class MyApp extends StatelessWidget {
  final bool isFirstLaunch;

  const MyApp({super.key, required this.isFirstLaunch});

  @override
  Widget build(BuildContext context) {
    const Color primarySeedColor = Colors.deepPurple;

    final TextTheme appTextTheme = TextTheme(
      displayLarge: GoogleFonts.oswald(
        fontSize: 57,
        fontWeight: FontWeight.bold,
      ),
      titleLarge: GoogleFonts.roboto(fontSize: 22, fontWeight: FontWeight.w500),
      bodyMedium: GoogleFonts.openSans(fontSize: 14),
    );

    final ThemeData lightTheme = ThemeData(
      useMaterial3: true,
      colorScheme: ColorScheme.fromSeed(
        seedColor: primarySeedColor,
        brightness: Brightness.light,
      ),
      textTheme: appTextTheme,
      appBarTheme: AppBarTheme(
        backgroundColor: primarySeedColor,
        foregroundColor: Colors.white,
        titleTextStyle: GoogleFonts.oswald(
          fontSize: 24,
          fontWeight: FontWeight.bold,
        ),
      ),
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          foregroundColor: Colors.white,
          backgroundColor: primarySeedColor,
          shape:
              RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
          textStyle: GoogleFonts.roboto(
            fontSize: 16,
            fontWeight: FontWeight.w500,
          ),
        ),
      ),
    );

    return MaterialApp(
      title: 'Smart QR Attendance',
      theme: lightTheme,
      initialRoute: isFirstLaunch ? '/setup' : '/',
      routes: {
        '/': (context) => const MyHomePage(),
        '/setup': (context) => const SetupScreen(),
      },
    );
  }
}

class MyHomePage extends StatefulWidget {
  const MyHomePage({super.key});

  @override
  State<MyHomePage> createState() => _MyHomePageState();
}

class _MyHomePageState extends State<MyHomePage> {
  String? _studentId;
  String _qrData = '';
  final TextEditingController _emailController = TextEditingController();
  final TextEditingController _passwordController = TextEditingController();
  final TextEditingController _idController = TextEditingController();
  bool _rememberMe = false;

  @override
  void initState() {
    super.initState();
    _loadData();
    _loadCredentials();
    HomeWidget.setAppGroupId('group.com.example.myapp');
  }

  Future<void> _loadCredentials() async {
    final prefs = await SharedPreferences.getInstance();
    final email = prefs.getString('email');
    final password = prefs.getString('password');
    if (email != null && password != null) {
      setState(() {
        _emailController.text = email;
        _passwordController.text = password;
        _rememberMe = true;
      });
    }
  }

  Future<void> _saveCredentials(String email, String password) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('email', email);
    await prefs.setString('password', password);
  }

  Future<void> _clearCredentials() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove('email');
    await prefs.remove('password');
  }

  Future<void> _loadData() async {
    final prefs = await SharedPreferences.getInstance();
    setState(() {
      _studentId = prefs.getString('studentId');
      _generateQrData();
    });
  }

  void _generateQrData() {
    if (_studentId != null) {
      final date = DateFormat('yyyy-MM-dd').format(DateTime.now());
      setState(() {
        _qrData = '$_studentId/$date/student';
      });
      _updateWidget();
    }
  }

  Future<void> _updateWidget() async {
    try {
      final Uint8List? pngBytes = await _generateQrImageBytes(_qrData);

      if (pngBytes != null) {
        final String base64Image = base64Encode(pngBytes);
        await HomeWidget.saveWidgetData<String>('qr_code_string', base64Image);
        await HomeWidget.updateWidget(
          name: 'QrCodeWidgetProvider',
          androidName: 'QrCodeWidgetProvider',
        );
      }
    } catch (e) {
      debugPrint('Error updating widget: $e');
    }
  }

  Future<void> _showLoginDialog() async {
    bool isLoading = false;

    return showDialog<void>(
      context: context,
      barrierDismissible: false,
      builder: (BuildContext context) {
        return StatefulBuilder(
          builder: (context, setState) {
            return AlertDialog(
              title: const Text('Enter Credentials'),
              content: SingleChildScrollView(
                child: isLoading
                    ? const Center(child: CircularProgressIndicator())
                    : ListBody(
                        children: <Widget>[
                          TextField(
                            controller: _emailController,
                            decoration: const InputDecoration(
                              hintText: "Email",
                            ),
                            keyboardType: TextInputType.emailAddress,
                          ),
                          TextField(
                            controller: _passwordController,
                            decoration: const InputDecoration(
                              hintText: "Password",
                            ),
                            obscureText: true,
                          ),
                          CheckboxListTile(
                            title: const Text("Remember Me"),
                            value: _rememberMe,
                            onChanged: (newValue) {
                              setState(() {
                                _rememberMe = newValue!;
                              });
                            },
                            controlAffinity: ListTileControlAffinity.leading,
                          ),
                        ],
                      ),
              ),
              actions: <Widget>[
                TextButton(
                  child: const Text('Cancel'),
                  onPressed: () {
                    Navigator.of(context).pop();
                  },
                ),
                TextButton(
                  child: const Text('Submit'),
                  onPressed: () async {
                    setState(() {
                      isLoading = true;
                    });

                    final data = await _fetchAttendanceData(
                      _emailController.text,
                      _passwordController.text,
                    );

                    if (!mounted) return;

                    setState(() {
                      isLoading = false;
                    });

                    if (data != null) {
                      if (_rememberMe) {
                        await _saveCredentials(
                          _emailController.text,
                          _passwordController.text,
                        );
                      } else {
                        await _clearCredentials();
                      }
                      if (!mounted) return;
                      Navigator.of(context).pop();
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (context) => AttendanceScreen(apiData: data),
                        ),
                      );
                    } else {
                      if (!mounted) return;
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(
                          content: Text('Failed to fetch attendance data.'),
                        ),
                      );
                    }
                  },
                ),
              ],
            );
          },
        );
      },
    );
  }

  Future<Map<String, dynamic>?> _fetchAttendanceData(
    String email,
    String password,
  ) async {
    try {
      final response = await http.get(
        Uri.parse(
          'https://jinksqspider-autojson.hf.space/attendance?email=$email&password=$password',
        ),
      );

      if (response.statusCode == 200) {
        return jsonDecode(response.body);
      } else {
        return null;
      }
    } catch (e) {
      return null;
    }
  }

  Future<void> _showEditIdDialog() async {
    _idController.text = _studentId ?? '';
    return showDialog<void>(
      context: context,
      barrierDismissible: false, // user must tap button!
      builder: (BuildContext context) {
        return AlertDialog(
          title: const Text('Edit Student ID'),
          content: SingleChildScrollView(
            child: ListBody(
              children: <Widget>[
                TextField(
                  controller: _idController,
                  decoration: const InputDecoration(hintText: "Enter your new ID"),
                ),
              ],
            ),
          ),
          actions: <Widget>[
            TextButton(
              child: const Text('Cancel'),
              onPressed: () {
                Navigator.of(context).pop();
              },
            ),
            TextButton(
              child: const Text('Save'),
              onPressed: () async {
                final newId = _idController.text;
                if (newId.isNotEmpty) {
                  final prefs = await SharedPreferences.getInstance();
                  await prefs.setString('studentId', newId);
                  setState(() {
                    _studentId = newId;
                  });
                  _generateQrData();
                  if (mounted) {
                    Navigator.of(context).pop();
                  }
                }
              },
            ),
          ],
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Smart QR Attendance'),
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: _generateQrData,
            tooltip: 'Refresh QR Code',
          ),
          IconButton(
            icon: const Icon(Icons.person),
            onPressed: _showLoginDialog,
            tooltip: 'Fetch Attendance',
          ),
        ],
      ),
      body: Center(
        child: SingleChildScrollView(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: <Widget>[
              if (_qrData.isNotEmpty)
                Card(
                  elevation: 8,
                  shadowColor: Theme.of(
                    context,
                  ).colorScheme.primary.withAlpha(128),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(16),
                  ),
                  child: Padding(
                    padding: const EdgeInsets.all(20.0),
                    child: QrImageView(
                      data: _qrData,
                      version: QrVersions.auto,
                      size: 250.0,
                      eyeStyle: const QrEyeStyle(
                        eyeShape: QrEyeShape.square,
                        color: Colors.black,
                      ),
                      dataModuleStyle: const QrDataModuleStyle(
                        dataModuleShape: QrDataModuleShape.square,
                        color: Colors.black,
                      ),
                    ),
                  ),
                )
              else
                const CircularProgressIndicator(),
              const SizedBox(height: 30),
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text(
                    'ID: ${_studentId ?? '...'}',
                    style: Theme.of(context).textTheme.bodyMedium,
                  ),
                  IconButton(
                    icon: const Icon(Icons.edit),
                    onPressed: _showEditIdDialog,
                    tooltip: 'Edit ID',
                  ),
                ],
              ),
              const SizedBox(height: 8),
              Text(
                'Date: ${DateFormat('yyyy-MM-dd').format(DateTime.now())}',
                style: Theme.of(context).textTheme.bodyMedium,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
