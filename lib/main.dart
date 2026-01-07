import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'dart:async';
// import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';

// final FlutterSecureStorage secureStorage = FlutterSecureStorage();

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  // String? password = await secureStorage.read(key: 'authpassword');
  final prefs = await SharedPreferences.getInstance();
  globalToken = prefs.getString('token');
  runApp(PastifyApp(initialRoute: globalToken == null ? '/auth' : '/home'));
}

String? globalToken;

class PastifyApp extends StatelessWidget {
  final String initialRoute;
  const PastifyApp({super.key, this.initialRoute = '/auth'});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Pastify',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.indigo),
        useMaterial3: true,
        textTheme: GoogleFonts.poppinsTextTheme(),
      ),
      initialRoute: initialRoute,
      routes: {
        '/auth': (context) => LoginScreen(),
        '/create': (context) => CreateAccountScreen(),
        '/home': (context) => const OnboardingPage(),
      },
    );
  }
}

// --- Onboarding Screens ---
class OnboardingPage extends StatefulWidget {
  const OnboardingPage({super.key});

  @override
  State<OnboardingPage> createState() => _OnboardingPageState();
}

class _OnboardingPageState extends State<OnboardingPage> {
  final PageController _controller = PageController();
  int _currentPage = 0;

  final List<Map<String, String>> _pages = [
    {
      "title": "Welcome to Pastify",
      "desc":
          "Practice and learn from real past questions. Study smarter, not harder.",
      "img": "https://img.icons8.com/education.png",
    },
    {
      "title": "Organized Revision",
      "desc":
          "Select your department, level, course, and year for tailored practice.",
      "img": "https://img.icons8.com/books.png",
    },
    {
      "title": "Exam Simulation",
      "desc":
          "Use the built-in timer and review answers for effective learning.",
      "img": "https://img.icons8.com/stopwatch.png",
    },
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: Column(
          children: [
            Expanded(
              child: PageView.builder(
                controller: _controller,
                itemCount: _pages.length,
                onPageChanged: (i) => setState(() => _currentPage = i),
                itemBuilder: (context, i) {
                  return Padding(
                    padding: const EdgeInsets.all(32),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Container(
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            boxShadow: [
                              BoxShadow(
                                color: Colors.indigo.withOpacity(0.15),
                                blurRadius: 16,
                                offset: const Offset(0, 8),
                              ),
                            ],
                          ),
                          child: Image.network(_pages[i]["img"]!, height: 120),
                        ),
                        const SizedBox(height: 32),
                        Text(
                          _pages[i]["title"]!,
                          style: GoogleFonts.poppins(
                            fontSize: 30,
                            fontWeight: FontWeight.bold,
                            color: Colors.indigo,
                          ),
                          textAlign: TextAlign.center,
                        ),
                        const SizedBox(height: 16),
                        Text(
                          _pages[i]["desc"]!,
                          style: GoogleFonts.poppins(
                            fontSize: 18,
                            color: Colors.black87,
                          ),
                          textAlign: TextAlign.center,
                        ),
                      ],
                    ),
                  );
                },
              ),
            ),
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: List.generate(
                _pages.length,
                (i) => AnimatedContainer(
                  duration: const Duration(milliseconds: 300),
                  margin: const EdgeInsets.symmetric(horizontal: 4),
                  width: _currentPage == i ? 20 : 12,
                  height: 12,
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(6),
                    color: _currentPage == i ? Colors.indigo : Colors.grey[300],
                  ),
                ),
              ),
            ),
            const SizedBox(height: 24),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 32),
              child: GradientButton(
                onPressed: () {
                  if (_currentPage == _pages.length - 1) {
                    Navigator.pushReplacement(
                      context,
                      MaterialPageRoute(builder: (_) => const UniversityPage()),
                    );
                  } else {
                    _controller.nextPage(
                      duration: const Duration(milliseconds: 400),
                      curve: Curves.easeInOut,
                    );
                  }
                },
                text: _currentPage == _pages.length - 1
                    ? "Get Started"
                    : "Next",
              ),
            ),
            const SizedBox(height: 32),
          ],
        ),
      ),
    );
  }
}

// --- University List ---
final List<String> universities = ["Federal University Ndufu-Alike Ikwo"];

// --- University Selection Screen ---
class UniversityPage extends StatefulWidget {
  const UniversityPage({super.key});

  @override
  State<UniversityPage> createState() => _UniversityPageState();
}

class _UniversityPageState extends State<UniversityPage> {
  String? _selectedUniversity;

  void _continue() {
    if (_selectedUniversity != null) {
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(builder: (_) => const DepartmentPage()),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("Select University")),
      body: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              "Select your university",
              style: GoogleFonts.poppins(
                fontSize: 24,
                fontWeight: FontWeight.bold,
                color: Colors.indigo,
              ),
            ),
            const SizedBox(height: 24),
            DropdownButtonFormField<String>(
              decoration: InputDecoration(
                labelText: "University",
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(16),
                ),
              ),
              value: _selectedUniversity,
              items: universities
                  .map((uni) => DropdownMenuItem(value: uni, child: Text(uni)))
                  .toList(),
              onChanged: (val) => setState(() => _selectedUniversity = val),
            ),
            const SizedBox(height: 32),
            SizedBox(
              width: double.infinity,
              child: GradientButton(onPressed: _continue, text: "Continue"),
            ),
          ],
        ),
      ),
    );
  }
}

// --- GradientButton Widget ---
class GradientButton extends StatelessWidget {
  final VoidCallback? onPressed;
  final String text;

  const GradientButton({
    super.key,
    required this.onPressed,
    required this.text,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onPressed,
      borderRadius: BorderRadius.circular(16),
      child: Container(
        height: 52,
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(16),
          gradient: const LinearGradient(
            colors: [Color(0xFF4F8EFF), Color(0xFF6C63FF)],
          ),
          boxShadow: [
            BoxShadow(
              color: Colors.indigo.withOpacity(0.15),
              blurRadius: 8,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: Center(
          child: Text(
            text,
            style: GoogleFonts.poppins(
              fontSize: 19,
              fontWeight: FontWeight.bold,
              color: Colors.white,
              letterSpacing: 1.2,
            ),
          ),
        ),
      ),
    );
  }
}

// --- DepartmentPage ---
class DepartmentPage extends StatefulWidget {
  const DepartmentPage({super.key});

  @override
  State<DepartmentPage> createState() => _DepartmentPageState();
}

class _DepartmentPageState extends State<DepartmentPage> {
  String? _selectedDept;
  String? _selectedLevel;

  final List<String> departments = [
    "Computer Science",
    "Med-Lab",
    "Biology",
    "Philosophy",
    "Mechanical Engineering",
    "Sociology",
  ];

  final List<String> levels = ["100", "200", "300", "400"];

  void _continue() {
    if (_selectedDept != null && _selectedLevel != null) {
      Navigator.push(
        context,
        MaterialPageRoute(
          builder: (_) =>
              CoursePage(department: _selectedDept!, level: _selectedLevel!),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("Pastify - v1.0.1")),
      body: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              "Select your department and level",
              style: GoogleFonts.poppins(
                fontSize: 24,
                fontWeight: FontWeight.bold,
                color: Colors.indigo,
              ),
            ),
            const SizedBox(height: 24),
            DropdownButtonFormField<String>(
              decoration: InputDecoration(
                labelText: "Department",
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(16),
                ),
              ),
              value: _selectedDept,
              items: departments
                  .map(
                    (dept) => DropdownMenuItem(value: dept, child: Text(dept)),
                  )
                  .toList(),
              onChanged: (val) => setState(() => _selectedDept = val),
            ),
            const SizedBox(height: 20),
            DropdownButtonFormField<String>(
              decoration: InputDecoration(
                labelText: "Level",
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(16),
                ),
              ),
              value: _selectedLevel,
              items: levels
                  .map(
                    (lvl) =>
                        DropdownMenuItem(value: lvl, child: Text("$lvl Level")),
                  )
                  .toList(),
              onChanged: (val) => setState(() => _selectedLevel = val),
            ),
            const SizedBox(height: 32),
            SizedBox(
              width: double.infinity,
              child: GradientButton(onPressed: _continue, text: "Continue"),
            ),
          ],
        ),
      ),
    );
  }
}

// --- Courses by Department and Level ---
final Map<String, String> departmentCodes = {
  "Computer Science": "CSC",
  "Med-Lab": "MLB",
  "Biology": "BIO",
  "Philosophy": "PHL",
  "Mechanical Engineering": "MEE",
  "Sociology": "SOC",
};

Map<String, List<String>> generateCourses(String prefix) {
  return {
    "100": List.generate(7, (i) => "$prefix${101 + i}"),
    "200": List.generate(7, (i) => "$prefix${201 + i}"),
    "300": List.generate(7, (i) => "$prefix${301 + i}"),
    "400": List.generate(7, (i) => "$prefix${401 + i}"),
  };
}

final Map<String, Map<String, List<String>>> allCoursesByDeptLevel = {
  for (var dept in departmentCodes.keys)
    dept: generateCourses(departmentCodes[dept]!),
};

// --- CoursePage ---
class CoursePage extends StatelessWidget {
  final String department;
  final String level;

  CoursePage({super.key, required this.department, required this.level});

  @override
  Widget build(BuildContext context) {
    final courses = allCoursesByDeptLevel[department]?[level] ?? [];

    return Scaffold(
      appBar: AppBar(
        title: Text("$department - $level Level"),
        backgroundColor: Colors.indigo,
      ),
      body: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              "Choose a course",
              style: GoogleFonts.poppins(
                fontSize: 28,
                fontWeight: FontWeight.bold,
                color: Colors.indigo,
              ),
            ),
            const SizedBox(height: 24),
            Expanded(
              child: GridView.builder(
                gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: 3, // More columns for smaller cards
                  childAspectRatio: 1.1,
                  crossAxisSpacing: 12,
                  mainAxisSpacing: 12,
                ),
                itemCount: courses.length,
                itemBuilder: (context, index) {
                  return InkWell(
                    onTap: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) => YearPage(
                            course: courses[index],
                            level: level,
                            department: department,
                          ),
                        ),
                      );
                    },
                    borderRadius: BorderRadius.circular(14),
                    child: Container(
                      decoration: BoxDecoration(
                        gradient: const LinearGradient(
                          colors: [Color(0xFF4F8EFF), Color(0xFF6C63FF)],
                        ),
                        borderRadius: BorderRadius.circular(14),
                        boxShadow: [
                          BoxShadow(
                            color: Colors.indigo.withOpacity(0.10),
                            blurRadius: 6,
                            offset: const Offset(0, 2),
                          ),
                        ],
                      ),
                      child: Center(
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Icon(Icons.book, color: Colors.white, size: 24),
                            const SizedBox(height: 4),
                            Text(
                              courses[index].toUpperCase(),
                              style: GoogleFonts.poppins(
                                fontSize: 13,
                                fontWeight: FontWeight.w600,
                                color: Colors.white,
                              ),
                              textAlign: TextAlign.center,
                            ),
                          ],
                        ),
                      ),
                    ),
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// --- Years ---
final List<String> years = ["2020", "2021", "2022", "2023", "2024", "2025"];

// --- YearPage ---
class YearPage extends StatelessWidget {
  final String course;
  final String level;
  final String department;

  YearPage({
    super.key,
    required this.course,
    required this.level,
    required this.department,
  });

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text("$course - Select Year")),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: ListView.builder(
          itemCount: years.length,
          itemBuilder: (context, index) {
            return Card(
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(16),
              ),
              elevation: 3,
              child: ListTile(
                leading: Icon(Icons.calendar_today, color: Colors.indigo),
                title: Text(
                  "Past Questions - ${years[index]}",
                  style: GoogleFonts.poppins(
                    fontSize: 18,
                    fontWeight: FontWeight.w500,
                  ),
                ),
                trailing: const Icon(Icons.arrow_forward_ios),
                onTap: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) => ExamPage(
                        course: course,
                        year: years[index],
                        level: level,
                        department: department,
                      ),
                    ),
                  );
                },
              ),
            );
          },
        ),
      ),
    );
  }
}

// --- ExamPage ---
class ExamPage extends StatefulWidget {
  final String course;
  final String year;
  final String level;
  final String department;

  const ExamPage({
    super.key,
    required this.course,
    required this.year,
    required this.level,
    required this.department,
  });

  @override
  State<ExamPage> createState() => _ExamPageState();
}

class _ExamPageState extends State<ExamPage> {
  int _timeLeft = 3600;
  Timer? _timer;
  bool _showAnswers = false;
  List<Map<String, String>>? _customQuestions;

  String _searchText = "";
  Set<int> _bookmarked = {};
  int _currentQuestion = 0;

  List<Map<String, String>> _questions = [];
  bool _loading = true;
  String? _error;

  @override
  void initState() {
    super.initState();
    _startTimer();
    _loadQuestions();
  }

  Future<void> _loadQuestions() async {
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      final questions = await fetchPastQuestions(
        department: widget.department,
        level: widget.level,
        course: widget.course,
        year: widget.year,
      );
      setState(() {
        _questions = questions;
        _loading = false;
      });
    } catch (e) {
      print("Error loading questions: $e");
      setState(() {
        _error = "Failed to load questions";
        _loading = false;
      });
    }
  }

  void _addQuestionDialog() {
    String question = '';
    String answer = '';
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text("Add Question"),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              decoration: const InputDecoration(labelText: "Question"),
              onChanged: (val) => question = val,
            ),
            TextField(
              decoration: const InputDecoration(labelText: "Answer"),
              onChanged: (val) => answer = val,
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () {
              if (question.isNotEmpty && answer.isNotEmpty) {
                setState(() {
                  _customQuestions = List<Map<String, String>>.from(_questions)
                    ..add({"question": question, "answer": answer});
                });
              }
              Navigator.pop(context);
            },
            child: const Text("Add"),
          ),
        ],
      ),
    );
  }

  void _startTimer() {
    _timer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (_timeLeft > 0) {
        setState(() {
          _timeLeft--;
        });
      } else {
        setState(() {
          _showAnswers = true;
        });
        _timer?.cancel();
      }
    });
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final questionsToShow = _customQuestions ?? _questions;
    final filteredQuestions = questionsToShow
        .where(
          (q) =>
              q["question"]!.toLowerCase().contains(_searchText.toLowerCase()),
        )
        .toList();

    return Scaffold(
      appBar: AppBar(
        title: Text("${widget.course} - ${widget.year}"),
        actions: [
          IconButton(
            icon: const Icon(Icons.add),
            tooltip: "Add Question",
            onPressed: _addQuestionDialog,
          ),
          IconButton(
            icon: const Icon(Icons.download),
            tooltip: "Export Questions",
            onPressed: () {
              final exportText = questionsToShow
                  .asMap()
                  .entries
                  .map(
                    (e) =>
                        "Q${e.key + 1}. ${e.value["question"]}\nAnswer: ${e.value["answer"]}\n",
                  )
                  .join("\n");
              showDialog(
                context: context,
                builder: (context) => AlertDialog(
                  title: const Text("Export Questions"),
                  content: SingleChildScrollView(child: Text(exportText)),
                  actions: [
                    TextButton(
                      onPressed: () => Navigator.pop(context),
                      child: const Text("Close"),
                    ),
                  ],
                ),
              );
            },
          ),
        ],
      ),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: _loading
            ? Center(child: CircularProgressIndicator())
            : _error != null
            ? Center(
                child: Text(
                  _error!,
                  style: GoogleFonts.poppins(fontSize: 18, color: Colors.red),
                  textAlign: TextAlign.center,
                ),
              )
            : Column(
                children: [
                  TextField(
                    decoration: const InputDecoration(
                      labelText: "Search Questions",
                      prefixIcon: Icon(Icons.search),
                    ),
                    onChanged: (val) => setState(() => _searchText = val),
                  ),
                  const SizedBox(height: 10),
                  if (filteredQuestions.isNotEmpty)
                    Padding(
                      padding: const EdgeInsets.symmetric(vertical: 8),
                      child: Text(
                        "Progress: ${_currentQuestion + 1} of ${filteredQuestions.length}",
                        style: GoogleFonts.poppins(
                          fontSize: 16,
                          color: Colors.indigo,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ),
                  Text(
                    "Time Left: ${_formatTime(_timeLeft)}",
                    style: GoogleFonts.poppins(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                      color: Colors.indigo,
                    ),
                  ),
                  const SizedBox(height: 10),
                  Expanded(
                    child: filteredQuestions.isEmpty
                        ? Center(
                            child: Text(
                              "No past questions available for this course/year.",
                              style: GoogleFonts.poppins(
                                fontSize: 18,
                                color: Colors.red,
                              ),
                              textAlign: TextAlign.center,
                            ),
                          )
                        : ListView.builder(
                            itemCount: filteredQuestions.length,
                            itemBuilder: (context, index) {
                              return Card(
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(16),
                                ),
                                elevation: 3,
                                child: ListTile(
                                  title: Text(
                                    "Q${index + 1}. ${filteredQuestions[index]["question"]!}",
                                    style: GoogleFonts.poppins(
                                      fontWeight: FontWeight.w600,
                                    ),
                                  ),
                                  subtitle: _showAnswers
                                      ? Text(
                                          "Answer: ${filteredQuestions[index]["answer"]!}",
                                          style: GoogleFonts.poppins(
                                            color: Colors.green,
                                            fontSize: 16,
                                          ),
                                        )
                                      : null,
                                  trailing: IconButton(
                                    icon: Icon(
                                      _bookmarked.contains(index)
                                          ? Icons.bookmark
                                          : Icons.bookmark_border,
                                      color: Colors.indigo,
                                    ),
                                    onPressed: () {
                                      setState(() {
                                        if (_bookmarked.contains(index)) {
                                          _bookmarked.remove(index);
                                        } else {
                                          _bookmarked.add(index);
                                        }
                                      });
                                    },
                                  ),
                                  onTap: () {
                                    setState(() {
                                      _currentQuestion = index;
                                    });
                                  },
                                ),
                              );
                            },
                          ),
                  ),
                ],
              ),
      ),
    );
  }

  String _formatTime(int seconds) {
    final h = seconds ~/ 3600;
    final m = (seconds % 3600) ~/ 60;
    final s = seconds % 60;
    return "${h.toString().padLeft(2, '0')}:${m.toString().padLeft(2, '0')}:${s.toString().padLeft(2, '0')}";
  }
}

// --- CSC Courses by Level ---
final Map<String, List<String>> cscCoursesByLevel = {
  "100": ["csc101", "csc102", "csc103", "csc104", "gst101", "gst102", "bio101"],
  "200": ["csc201", "csc202", "csc203", "csc204", "csc205", "csc206", "csc207"],
  "300": ["csc301", "csc302", "csc303", "csc304", "csc305", "csc306", "csc307"],
  "400": ["csc401", "csc402", "csc403", "csc404", "csc405", "csc406", "csc407"],
};

// --- CSC Questions ---

// --- Create Account Screen ---
class CreateAccountScreen extends StatefulWidget {
  @override
  State<CreateAccountScreen> createState() => _CreateAccountScreenState();
}

class _CreateAccountScreenState extends State<CreateAccountScreen> {
  final _formKey = GlobalKey<FormState>();
  String _password = '';
  String _confirm = '';
  bool _loading = false;
  String? _error;
  String _email = '';

  Future<void> _createAccount() async {
    setState(() {
      _loading = true;
      _error = null;
    });
    if (_password != _confirm) {
      setState(() {
        _error = "Passwords do not match";
        _loading = false;
      });
      return;
    }
    try {
      final response = await http.post(
        Uri.parse('https://randomapps.onrender.com/api/auth/register'),
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode({'email': _email, 'password': _password}),
      );
      print('Status: ${response.statusCode}');
      print('Body: ${response.body}');
      if (response.statusCode == 201) {
        Navigator.pushReplacementNamed(context, '/home');
      } else {
        setState(() {
          _error =
              jsonDecode(response.body)['message'] ?? "Registration failed";
          _loading = false;
        });
      }
    } catch (e) {
      print('Register exception: $e');
      setState(() {
        _error = "Network error: $e";
        _loading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("Create Account")),
      body: Padding(
        padding: const EdgeInsets.all(24),
        child: Form(
          key: _formKey,
          child: Column(
            children: [
              Text(
                "Set a password to secure your app.",
                style: GoogleFonts.poppins(fontSize: 18),
              ),
              const SizedBox(height: 24),
              TextFormField(
                obscureText: true,
                decoration: const InputDecoration(labelText: "Password"),
                onChanged: (v) => _password = v,
                validator: (v) =>
                    v == null || v.length < 4 ? "Min 4 characters" : null,
              ),
              const SizedBox(height: 16),
              TextFormField(
                obscureText: true,
                decoration: const InputDecoration(
                  labelText: "Confirm Password",
                ),
                onChanged: (v) => _confirm = v,
                validator: (v) =>
                    v == null || v.length < 4 ? "Min 4 characters" : null,
              ),
              TextFormField(
                decoration: const InputDecoration(labelText: "Email"),
                onChanged: (v) => _email = v,
                validator: (v) => v == null || !v.contains('@')
                    ? "Enter a valid email"
                    : null,
              ),
              if (_error != null)
                Padding(
                  padding: const EdgeInsets.only(top: 12),
                  child: Text(
                    _error!,
                    style: const TextStyle(color: Colors.red),
                  ),
                ),
              const SizedBox(height: 24),
              SizedBox(
                width: double.infinity,
                child: GradientButton(
                  onPressed: _loading
                      ? null
                      : () {
                          if (_formKey.currentState!.validate()) {
                            _createAccount();
                          }
                        },
                  text: _loading ? "Creating..." : "Create Account",
                ),
              ),
              // ...inside CreateAccountScreen build method, after the Create Account button...
              SizedBox(height: 16),
              TextButton(
                onPressed: () {
                  Navigator.pushReplacementNamed(context, '/auth');
                },
                child: Text(
                  "Already have an account? Login",
                  style: GoogleFonts.poppins(
                    color: Colors.indigo,
                    fontWeight: FontWeight.w500,
                    decoration: TextDecoration.underline,
                  ),
                ),
              ),
              // ...existing code...
            ],
          ),
        ),
      ),
    );
  }
}

// --- Login Screen ---
class LoginScreen extends StatefulWidget {
  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final _formKey = GlobalKey<FormState>();
  String _password = '';
  String _email = '';
  String? _error;
  bool _loading = false;

  Future<void> _login() async {
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      final response = await http.post(
        Uri.parse('https://randomapps.onrender.com/api/auth/login'),
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode({'email': _email, 'password': _password}),
      );
      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        globalToken = data['token'];
        final prefs = await SharedPreferences.getInstance();
        await prefs.setString('token', globalToken!);
        Navigator.pushReplacementNamed(context, '/home');
      } else {
        setState(() {
          _error = jsonDecode(response.body)['message'] ?? "Login failed";
          _loading = false;
        });
      }
    } catch (e) {
      setState(() {
        _error = "Network error";
        _loading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("Login")),
      body: Padding(
        padding: const EdgeInsets.all(24),
        child: Form(
          key: _formKey,
          child: Column(
            children: [
              Text(
                "Enter your password to continue.",
                style: GoogleFonts.poppins(fontSize: 18),
              ),
              const SizedBox(height: 24),
              TextFormField(
                obscureText: true,
                decoration: const InputDecoration(labelText: "Password"),
                onChanged: (v) => _password = v,
                validator: (v) =>
                    v == null || v.isEmpty ? "Enter your password" : null,
              ),
              const SizedBox(height: 16),
              TextFormField(
                decoration: const InputDecoration(labelText: "Email"),
                onChanged: (v) => _email = v,
                validator: (v) => v == null || !v.contains('@')
                    ? "Enter a valid email"
                    : null,
              ),
              if (_error != null)
                Padding(
                  padding: const EdgeInsets.only(top: 12),
                  child: Text(
                    _error!,
                    style: const TextStyle(color: Colors.red),
                  ),
                ),
              const SizedBox(height: 24),
              SizedBox(
                width: double.infinity,
                child: GradientButton(
                  onPressed: _loading
                      ? null
                      : () {
                          if (_formKey.currentState!.validate()) {
                            _login();
                          }
                        },
                  text: _loading ? "Logging in..." : "Login",
                ),
              ),
              // ...inside LoginScreen build method, after the Login button...
              SizedBox(height: 16),
              TextButton(
                onPressed: () {
                  Navigator.pushReplacementNamed(context, '/create');
                },
                child: Text(
                  "Don't have an account? Register",
                  style: GoogleFonts.poppins(
                    color: Colors.indigo,
                    fontWeight: FontWeight.w500,
                    decoration: TextDecoration.underline,
                  ),
                ),
              ),
              // ...existing code...
            ],
          ),
        ),
      ),
    );
  }
}

Future<List<Map<String, String>>> fetchPastQuestions({
  required String department,
  required String level,
  required String course,
  required String year,
}) async {
  final response = await http.get(
    Uri.parse(
      'https://randomapps.onrender.com/api/pastquestions'
      '?department=$department&level=$level&course=${course.toUpperCase()}&year=$year',
    ),
    headers: {
      'Authorization': 'Bearer $globalToken',
      'Content-Type': 'application/json',
    },
  );
  print(
    '?department=$department&level=$level&course=${course.toUpperCase()}&year=$year',
  );
  print('Status code: ${response.statusCode}');
  print('Response body: ${response.body}');
  if (response.statusCode == 200) {
    final data = jsonDecode(response.body);
    final questions = data['questions'] as List;
    return questions
        .map<Map<String, String>>(
          (q) => Map<String, String>.from(
            q.map((k, v) => MapEntry(k.toString(), v.toString())),
          ),
        )
        .toList();
  } else {
    throw Exception('Failed to load questions');
  }
}
