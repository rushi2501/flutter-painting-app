import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:audioplayers/audioplayers.dart'; // ★★★ FOR REAL AUDIO ★★★

// ★★★ REAL AUDIO SOUND MANAGER ★★★
class SoundManager {
  static final AudioPlayer _audioPlayer = AudioPlayer();
  
  // Play your actual sound file!
  static Future<void> playClickSound() async {
    print("🔊 Playing click sound...");
    try {
      await _audioPlayer.stop(); // Stop any current sound
      await _audioPlayer.play(AssetSource('sounds/computer-mouse-click-02-383961.mp3'));
      print("✅ Sound played successfully");
    } catch (e) {
      print("❌ Error playing sound: $e");
      // Fallback to system sound
      SystemSound.play(SystemSoundType.click);
    }
  }
  
  static Future<void> playSelectSound() async {
    print("🎵 PLAYING REAL SELECT SOUND");
    HapticFeedback.mediumImpact();
    try {
      await _audioPlayer.play(AssetSource('sounds/computer-mouse-click-02-383961.mp3'));
    } catch (e) {
      print("Error playing sound: $e");
    }
  }
  
  static Future<void> playSaveSound() async {
    print("� PLAYING REAL SAVE SOUND");
    HapticFeedback.heavyImpact();
    try {
      // Play twice for save action
      await _audioPlayer.play(AssetSource('sounds/computer-mouse-click-02-383961.mp3'));
      await Future.delayed(Duration(milliseconds: 200));
      await _audioPlayer.play(AssetSource('sounds/computer-mouse-click-02-383961.mp3'));
    } catch (e) {
      print("Error playing sound: $e");
    }
  }
  
  static Future<void> playUndoSound() async {
    print("↩️ PLAYING REAL UNDO SOUND");
    HapticFeedback.lightImpact();
    try {
      await _audioPlayer.play(AssetSource('sounds/computer-mouse-click-02-383961.mp3'));
    } catch (e) {
      print("Error playing sound: $e");
    }
  }
  
  static Future<void> playClearSound() async {
    print("🗑️ PLAYING REAL CLEAR SOUND");
    HapticFeedback.heavyImpact();
    try {
      // Play three times for clear action
      for (int i = 0; i < 3; i++) {
        await _audioPlayer.play(AssetSource('sounds/computer-mouse-click-02-383961.mp3'));
        if (i < 2) await Future.delayed(Duration(milliseconds: 150));
      }
    } catch (e) {
      print("Error playing sound: $e");
    }
  }
}

void main() => runApp(PaintingApp());

class PaintingApp extends StatelessWidget {
  const PaintingApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'art gallery',
      theme: ThemeData(
        primarySwatch: Colors.pink,
        visualDensity: VisualDensity.adaptivePlatformDensity,
      ),
      home: TitleScreen(),
    );
  }
}

class TitleScreen extends StatelessWidget {
  const TitleScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color.fromARGB(255, 255, 218, 237),
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              width: 200,
              height: 150,
              child: Image.asset(
                'assets/Daco_5798626.png',
                fit: BoxFit.contain,
                errorBuilder: (context, error, stackTrace) {
                  return Container(
                    color: Colors.red[100],
                    child: Center(
                      child: Text('Image failed to load\n$error', 
                        textAlign: TextAlign.center,
                        style: TextStyle(color: Colors.red),
                      ),
                    ),
                  );
                },
              ),
            ),
            SizedBox(height: 20),
            Text(
              'Art Gallery!',
              style: TextStyle(
                fontSize: 32,
                fontWeight: FontWeight.bold,
                color: const Color.fromARGB(255, 241, 6, 143),
              ),
              textAlign: TextAlign.center,
            ),
            SizedBox(height: 10),
            SizedBox(height: 40),
            ElevatedButton.icon(
              onPressed: () {
                SoundManager.playClickSound(); // ★★★ NEW: Play sound on button click ★★★
                Navigator.of(context).push(
                  MaterialPageRoute(builder: (context) => PaintingScreen()),
                );
              },
              label: Text('New Painting'),
              style: ElevatedButton.styleFrom(
                padding: EdgeInsets.symmetric(horizontal: 30, vertical: 15),
                textStyle: TextStyle(fontSize: 18),
                backgroundColor: const Color.fromARGB(255, 247, 178, 212),
              ),
            ),
            SizedBox(height: 20),
            ElevatedButton.icon(
              onPressed: () {
                SoundManager.playClickSound(); // ★★★ NEW: Play sound on button click ★★★
                Navigator.of(context).push(
                  MaterialPageRoute(builder: (context) => GalleryScreen()),
                );
              },
              label: Text('View Gallery'),
              style: ElevatedButton.styleFrom(
                padding: EdgeInsets.symmetric(horizontal: 30, vertical: 15),
                textStyle: TextStyle(fontSize: 18),
                backgroundColor: const Color.fromARGB(255, 247, 178, 212),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// Data model for storing drawings
class Drawing {
  final List<Offset> points;
  final String name;
  final DateTime createdAt;

  Drawing({required this.points, required this.name, required this.createdAt});
}

// Global storage for paintings (in a real app, this would be in a database)
class PaintingStorage {
  static List<Drawing> paintings = [];
  static int paintingCounter = 1;

  // ★★★ START: UPDATED SAVE FUNCTION ★★★
  static void savePainting(List<Offset> points, [String? customName]) {
    if (points.isNotEmpty) {
      paintings.add(Drawing(
        points: List.from(points),
        name: customName ?? 'Painting ${paintingCounter++}',
        createdAt: DateTime.now(),
      ));
    }
  }
  // ★★★ END: UPDATED SAVE FUNCTION ★★★

  static List<Drawing> getAllPaintings() {
    return paintings;
  }
}

class PaintingScreen extends StatefulWidget {
  const PaintingScreen({super.key});

  @override
  _PaintingScreenState createState() => _PaintingScreenState();
}

class _PaintingScreenState extends State<PaintingScreen> {
  List<List<Offset>> strokes = []; // ★★★ NEW: Store separate strokes for undo ★★★
  List<Offset> currentStroke = []; // ★★★ NEW: Current stroke being drawn ★★★
  Color selectedColor = Colors.black;
  double brushSize = 3.0; // ★★★ NEW: Adjustable brush size ★★★
  Color backgroundColor = Colors.white; // ★★★ NEW: Background color ★★★

  // ★★★ START: NEW NAMING FUNCTION ★★★
  Future<String?> _showNameDialog() async {
    TextEditingController controller = TextEditingController();
    controller.text = 'Painting ${PaintingStorage.paintingCounter}'; // Default name
    
    return showDialog<String>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text('Want to give your painting a name?'),
        content: TextField(
          controller: controller,
          decoration: InputDecoration(
            hintText: 'Enter painting name',
            border: OutlineInputBorder(),
          ),
        ),
        actions: [
          TextButton(
            onPressed: () {
              SoundManager.playClickSound(); // ★★★ NEW: Cancel sound ★★★
              Navigator.pop(context, null);
            },
            child: Text('Cancel'),
          ),
          TextButton(
            onPressed: () {
              SoundManager.playSaveSound(); // ★★★ NEW: Save sound ★★★
              Navigator.pop(context, controller.text);
            },
            child: Text('Save'),
          ),
        ],
      ),
    );
  }
  // ★★★ END: NEW NAMING FUNCTION ★★★

  // ★★★ NEW: Color Button Builder ★★★
  Widget _buildColorButton(Color color) {
    return GestureDetector(
      onTap: () {
        SoundManager.playSelectSound(); // ★★★ NEW: Play sound for color selection ★★★
        setState(() {
          selectedColor = color;
        });
      },
      child: Container(
        width: 28,
        height: 28,
        margin: EdgeInsets.symmetric(horizontal: 2),
        decoration: BoxDecoration(
          color: color,
          shape: BoxShape.circle,
          border: Border.all(
            color: selectedColor == color ? Colors.white : Colors.grey[300]!,
            width: selectedColor == color ? 3 : 1,
          ),
          boxShadow: [
            BoxShadow(
              color: Colors.black26,
              blurRadius: 2,
              offset: Offset(1, 1),
            ),
          ],
        ),
      ),
    );
  }

  // ★★★ NEW: Background Color Button Builder ★★★
  Widget _buildBackgroundButton(Color color, String label) {
    return GestureDetector(
      onTap: () {
        SoundManager.playSelectSound(); // ★★★ NEW: Play sound for background selection ★★★
        setState(() {
          backgroundColor = color;
        });
      },
      child: Container(
        width: 40,
        height: 25,
        margin: EdgeInsets.symmetric(horizontal: 2),
        decoration: BoxDecoration(
          color: color,
          borderRadius: BorderRadius.circular(4),
          border: Border.all(
            color: backgroundColor == color ? Colors.purple : Colors.grey[300]!,
            width: backgroundColor == color ? 3 : 1,
          ),
        ),
        child: Center(
          child: Text(
            label,
            style: TextStyle(
              fontSize: 10,
              color: color == Colors.white ? Colors.black : Colors.white,
              fontWeight: FontWeight.bold,
            ),
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: backgroundColor, // ★★★ USE SELECTED BACKGROUND COLOR ★★★
      appBar: AppBar(
        title: Text('New Painting'),
        backgroundColor: const Color.fromARGB(255, 247, 178, 212),
        actions: [
          // ★★★ NEW: Brush Size Slider ★★★
          Container(
            width: 120,
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Slider(
                  value: brushSize,
                  min: 1.0,
                  max: 10.0,
                  divisions: 9,
                  onChanged: (value) {
                    setState(() {
                      brushSize = value;
                    });
                  },
                  activeColor: Colors.white,
                  inactiveColor: Colors.white38,
                ),
              ],
            ),
          ),
          // ★★★ NEW: Color Picker Row ★★★
          Container(
            margin: EdgeInsets.symmetric(horizontal: 8),
            child: Row(
              children: [
                _buildColorButton(Colors.black),
                _buildColorButton(Colors.red),
                _buildColorButton(Colors.blue),
                _buildColorButton(Colors.green),
                _buildColorButton(Colors.orange),
                _buildColorButton(Colors.purple),
                _buildColorButton(Colors.pink),
                SizedBox(width: 8),
              ],
            ),
          ),
          // ★★★ NEW: Undo Button ★★★
          IconButton(
            icon: Icon(Icons.undo),
            onPressed: strokes.isEmpty ? null : () {
              SoundManager.playUndoSound(); // ★★★ NEW: Play undo sound ★★★
              setState(() {
                strokes.removeLast();
              });
            },
            tooltip: 'Undo',
          ),
          IconButton(
            icon: Icon(Icons.clear),
            onPressed: () {
              SoundManager.playClearSound(); // ★★★ NEW: Play clear sound ★★★
              setState(() {
                strokes.clear();
                currentStroke.clear();
              });
            },
            tooltip: 'Clear Canvas',
          ),
          IconButton(
            icon: Icon(Icons.save),
            onPressed: () async {
              SoundManager.playClickSound(); // ★★★ NEW: Play click sound ★★★
              // Convert strokes back to points format for saving
              List<Offset> allPoints = [];
              for (List<Offset> stroke in strokes) {
                allPoints.addAll(stroke);
                allPoints.add(Offset.infinite); // Stroke separator
              }
              
              String? paintingName = await _showNameDialog();
              if (paintingName != null) {
                SoundManager.playSaveSound(); // ★★★ NEW: Play save sound ★★★
                PaintingStorage.savePainting(allPoints, paintingName);
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    content: Text('Painting "$paintingName" has been successfully saved'),
                    backgroundColor: Colors.green,
                  ),
                );
              }
            },
            tooltip: 'Save Painting',
          ),
        ],
      ),
      body: Column(
        children: [
          // ★★★ NEW: Background Color Selection ★★★
          Container(
            height: 50,
            padding: EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            decoration: BoxDecoration(
              color: Colors.grey[100],
              boxShadow: [
                BoxShadow(
                  color: Colors.black12,
                  blurRadius: 2,
                  offset: Offset(0, 2),
                ),
              ],
            ),
            child: Row(
              children: [
                Text('Background: ', style: TextStyle(fontWeight: FontWeight.bold)),
                _buildBackgroundButton(Colors.white, ""),
                _buildBackgroundButton(Colors.black, ''),
                _buildBackgroundButton(Colors.blue[50]!, ''),
                _buildBackgroundButton(Colors.yellow[50]!, ''),
                _buildBackgroundButton(Colors.grey[200]!, ''),
              ],
            ),
          ),
          // ★★★ MAIN DRAWING AREA ★★★
          Expanded(
            child: Container(
              width: double.infinity,
              child: GestureDetector(
                onPanUpdate: (details) {
                  setState(() {
                    currentStroke.add(details.localPosition);
                  });
                },
                onPanEnd: (details) {
                  setState(() {
                    if (currentStroke.isNotEmpty) {
                      strokes.add(List.from(currentStroke));
                      currentStroke.clear();
                    }
                  });
                },
                child: CustomPaint(
                  painter: LiveDrawingPainter(strokes, currentStroke, selectedColor, brushSize),
                  size: Size.infinite,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

// ★★★ UPDATED: LIVE DRAWING PAINTER WITH STROKES & BRUSH SIZE ★★★
class LiveDrawingPainter extends CustomPainter {
  final List<List<Offset>> strokes;
  final List<Offset> currentStroke;
  final Color color;
  final double brushSize;

  LiveDrawingPainter(this.strokes, this.currentStroke, this.color, this.brushSize);

  @override
  void paint(Canvas canvas, Size size) {
    Paint paint = Paint()
      ..color = color
      ..strokeCap = StrokeCap.round
      ..strokeWidth = brushSize;

    // Draw completed strokes
    for (List<Offset> stroke in strokes) {
      for (int i = 0; i < stroke.length - 1; i++) {
        canvas.drawLine(stroke[i], stroke[i + 1], paint);
      }
    }

    // Draw current stroke being drawn
    for (int i = 0; i < currentStroke.length - 1; i++) {
      canvas.drawLine(currentStroke[i], currentStroke[i + 1], paint);
    }
  }

  @override
  bool shouldRepaint(CustomPainter oldDelegate) => true;
}
// ★★★ END: UPDATED LIVE DRAWING PAINTER ★★★

// ★★★ START: GALLERY DRAWING PAINTER (WITH SCALING) ★★★
class DrawingPainter extends CustomPainter {
  final List<Offset> points;

  DrawingPainter(this.points);

  @override
  void paint(Canvas canvas, Size size) {
    if (points.isEmpty) return;

    Paint paint = Paint()
      ..color = Colors.black
      ..strokeCap = StrokeCap.round
      ..strokeWidth = 3.0;

    // ★★★ START: SCALE PAINTING TO FIT FRAME ★★★
    // Find the bounds of the original drawing
    double minX = double.infinity;
    double maxX = double.negativeInfinity;
    double minY = double.infinity;
    double maxY = double.negativeInfinity;

    for (Offset point in points) {
      if (point != Offset.infinite) {
        minX = minX < point.dx ? minX : point.dx;
        maxX = maxX > point.dx ? maxX : point.dx; // waut wgat is this magic?????????????
        minY = minY < point.dy ? minY : point.dy;
        maxY = maxY > point.dy ? maxY : point.dy;
      }
    }

    // Calculate scaling factors
    double originalWidth = maxX - minX;
    double originalHeight = maxY - minY;
    
    if (originalWidth <= 0 || originalHeight <= 0) {
      // If no valid drawing bounds, draw as-is
      for (int i = 0; i < points.length - 1; i++) {
        if (points[i] != Offset.infinite && points[i + 1] != Offset.infinite) {
          canvas.drawLine(points[i], points[i + 1], paint);
        }
      }
      return;
    }

    double scaleX = (size.width * 0.9) / originalWidth;  // Leave some margin
    double scaleY = (size.height * 0.9) / originalHeight;
    double scale = scaleX < scaleY ? scaleX : scaleY; // Use smaller scale to fit

    // Center the drawing
    double offsetX = (size.width - originalWidth * scale) / 2 - minX * scale;
    double offsetY = (size.height - originalHeight * scale) / 2 - minY * scale;

    // Draw the scaled painting
    for (int i = 0; i < points.length - 1; i++) {
      if (points[i] != Offset.infinite && points[i + 1] != Offset.infinite) {
        Offset scaledPoint1 = Offset(
          points[i].dx * scale + offsetX,
          points[i].dy * scale + offsetY,
        );
        Offset scaledPoint2 = Offset(
          points[i + 1].dx * scale + offsetX,
          points[i + 1].dy * scale + offsetY,
        );
        canvas.drawLine(scaledPoint1, scaledPoint2, paint);
      }
    }
    // ★★★ END: SCALE PAINTING TO FIT FRAME ★★★
  }

  @override
  bool shouldRepaint(CustomPainter oldDelegate) => true;
}

class GalleryScreen extends StatelessWidget {
  const GalleryScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final paintings = PaintingStorage.getAllPaintings();

    return Scaffold(
      backgroundColor: Colors.blue[50],
      appBar: AppBar(
        title: Text('Gallery'),
        backgroundColor: const Color.fromARGB(255, 247, 178, 212),
      ),
      body: paintings.isEmpty
          ? Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(
                    Icons.image_not_supported,
                    size: 64,
                    color: Colors.grey[400],
                  ),
                  SizedBox(height: 16),
                  Text(
                    'No paintings yet!',
                    style: TextStyle(
                      fontSize: 20,
                      color: Colors.grey[600],
                    ),
                  ),
                  SizedBox(height: 8),
                  Text(
                    'Create your first masterpiece',
                    style: TextStyle(
                      fontSize: 16,
                      color: Colors.grey[500],
                    ),
                  ),
                ],
              ),
            )
          : Padding(
              padding: const EdgeInsets.all(8.0),
              child: GridView.builder(
                gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: 2,
                  crossAxisSpacing: 8,
                  mainAxisSpacing: 8,
                  childAspectRatio: 1.3, // ★★★ HORIZONTAL: 4:3 ratio ★★★
                ),
                itemCount: paintings.length,
                itemBuilder: (context, index) {
                  final painting = paintings[index];
                  return GestureDetector(
                    onTap: () {
                      Navigator.of(context).push(
                        MaterialPageRoute(
                          builder: (context) => PaintingViewScreen(painting: painting),
                        ),
                      );
                    },
                    child: Card(
                      elevation: 4,
                      child: Column(
                        children: [
                          Expanded(
                            child: Container(
                              width: double.infinity,
                              margin: EdgeInsets.all(8),
                              decoration: BoxDecoration(
                                // ★★★ START: THICK PAINTING FRAME ★★★
                                border: Border.all(color: const Color.fromARGB(255, 139, 69, 19), width: 8),
                                borderRadius: BorderRadius.circular(4),
                                boxShadow: [
                                  BoxShadow(
                                    color: Colors.black.withOpacity(0.3),
                                    blurRadius: 8,
                                    offset: Offset(4, 4),
                                  ),
                                ],
                                gradient: LinearGradient(
                                  colors: [
                                    Color.fromARGB(255, 160, 82, 45),
                                    Color.fromARGB(255, 139, 69, 19),
                                    Color.fromARGB(255, 101, 67, 33),
                                  ],
                                  begin: Alignment.topLeft,
                                  end: Alignment.bottomRight,
                                ),
                                // ★★★ END: THICK PAINTING FRAME ★★★
                              ),
                              child: Container(
                                margin: EdgeInsets.all(6),
                                decoration: BoxDecoration(
                                  color: Colors.white,
                                  borderRadius: BorderRadius.circular(2),
                                ),
                                child: ClipRRect(
                                  borderRadius: BorderRadius.circular(2),
                                  child: Container(
                                    width: double.infinity,
                                    height: double.infinity,
                                    child: CustomPaint(
                                      painter: DrawingPainter(painting.points),
                                      size: Size.infinite, // ★★★ FILL RECTANGULAR THUMBNAIL ★★★
                                    ),
                                  ),
                                ),
                              ),
                            ),
                          ),
                          Padding(
                            padding: const EdgeInsets.all(8.0),
                            child: Text(
                              painting.name,
                              style: TextStyle(
                                fontSize: 14,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  );
                },
              ),
            ),
    );
  }
}

class PaintingViewScreen extends StatelessWidget {
  final Drawing painting;

  const PaintingViewScreen({super.key, required this.painting});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        title: Text(painting.name),
        backgroundColor: Colors.purple[300],
      ),
      body: Center(
        child: Container(
          margin: EdgeInsets.all(16),
          width: MediaQuery.of(context).size.width * 0.9,
          height: MediaQuery.of(context).size.width * 0.9 * 0.75, // ★★★ HORIZONTAL 4:3 RATIO ★★★
          decoration: BoxDecoration(
            // ★★★ START: DRAMATIC PAINTING FRAME ★★★
            border: Border.all(color: const Color.fromARGB(255, 139, 69, 19), width: 20),
            borderRadius: BorderRadius.circular(8),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withOpacity(0.4),
                blurRadius: 15,
                offset: Offset(8, 8),
              ),
            ],
            gradient: LinearGradient(
              colors: [
                Color.fromARGB(255, 160, 82, 45),
                Color.fromARGB(255, 139, 69, 19),
                Color.fromARGB(255, 101, 67, 33),
                Color.fromARGB(255, 139, 69, 19),
                Color.fromARGB(255, 160, 82, 45),
              ],
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ),
            // ★★★ END: DRAMATIC PAINTING FRAME ★★★
          ),
          child: Container(
            margin: EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(4),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withOpacity(0.2),
                  blurRadius: 4,
                  offset: Offset(2, 2),
                ),
              ],
            ),
            child: ClipRRect(
              borderRadius: BorderRadius.circular(4),
              child: Container(
                width: double.infinity,
                height: double.infinity,
                child: CustomPaint(
                  painter: DrawingPainter(painting.points),
                  size: Size.infinite, // ★★★ FILL WHOLE HORIZONTAL FRAME ★★★
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}


