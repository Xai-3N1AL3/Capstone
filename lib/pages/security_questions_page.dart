import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';
import 'dart:async';
import 'package:capstone_proj/localization/app_localizations.dart';
import 'questions_page.dart' show QuestionPage;

class SecurityQuestionsPage extends StatefulWidget {
  final String name;
  final String email;
  final String password;

  const SecurityQuestionsPage({
    Key? key,
    required this.name,
    required this.email,
    required this.password,
  }) : super(key: key);

  @override
  _SecurityQuestionsPageState createState() => _SecurityQuestionsPageState();
}

class _SecurityQuestionsPageState extends State<SecurityQuestionsPage> {
  final List<TextEditingController> _answerControllers = [
    TextEditingController(),
    TextEditingController(),
  ];
  final List<String> _selectedQuestions = ['', ''];
  List<String> _securityQuestions = [];
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    // Only start with an empty list, we'll load questions in didChangeDependencies
    _securityQuestions = [];
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    // Load default questions when dependencies change
    _loadDefaultQuestions();
    // Then try to load from server in background
    _loadSecurityQuestionsFromServer();
  }

  void _loadDefaultQuestions() {
    // Only proceed if we haven't loaded questions yet
    if (_securityQuestions.isNotEmpty) return;

    final defaultQuestions = [
      AppLocalizations.of(context)?.translate('security_question_1') ??
          'What was the name of your first pet?',
      AppLocalizations.of(context)?.translate('security_question_2') ??
          'What city were you born in?',
      AppLocalizations.of(context)?.translate('security_question_3') ??
          'What is your mother\'s maiden name?',
      AppLocalizations.of(context)?.translate('security_question_4') ??
          'What was the make of your first car?',
      AppLocalizations.of(context)?.translate('security_question_5') ??
          'What is the name of your favorite teacher?',
    ];

    if (mounted) {
      setState(() {
        _securityQuestions = defaultQuestions;
        _selectedQuestions[0] = defaultQuestions[0];
        _selectedQuestions[1] = defaultQuestions.length > 1
            ? defaultQuestions[1]
            : defaultQuestions[0];
        _isLoading = false;
      });
    }
  }

  Future<void> _loadSecurityQuestionsFromServer() async {
    try {
      final response = await http
          .get(Uri.parse('http://localhost:3000/api/security-questions'))
          .timeout(const Duration(seconds: 3));

      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        if (data is Map &&
            data['success'] == true &&
            data['questions'] is List) {
          final questions = List<String>.from(
            data['questions'].whereType<String>(),
          );
          if (questions.length >= 2 && mounted) {
            setState(() {
              _securityQuestions = questions;
              _selectedQuestions[0] = questions[0];
              _selectedQuestions[1] = questions.length > 1
                  ? questions[1]
                  : questions[0];
            });
          }
        }
      }
    } catch (e) {
      debugPrint('Could not load security questions from server: $e');
      // Silently fail - we already have default questions
    }
  }

  bool get _areQuestionsComplete {
    return _selectedQuestions.every((q) => q.isNotEmpty) &&
        _answerControllers.every((c) => c.text.trim().isNotEmpty);
  }

  Future<void> _registerUser() async {
    if (!_areQuestionsComplete) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            AppLocalizations.of(context)?.translate('answer_required') ??
                'Please answer all security questions',
          ),
        ),
      );
      return;
    }

    setState(() => _isLoading = true);

    try {
      // Prepare security questions data
      final securityQuestions = [];
      for (int i = 0; i < 2; i++) {
        securityQuestions.add({
          'question': _selectedQuestions[i],
          'answer': _answerControllers[i].text.trim(),
        });
      }

      // Make API call to register user
      final response = await http.post(
        Uri.parse('http://localhost:3000/api/register'),
        headers: {'Content-Type': 'application/json'},
        body: json.encode({
          'name': widget.name,
          'email': widget.email,
          'password': widget.password,
          'securityQuestions': securityQuestions,
        }),
      );

      final responseData = json.decode(response.body);

      if (response.statusCode == 201 && responseData['success'] == true) {
        if (mounted) {
          Navigator.pushReplacement(
            context,
            MaterialPageRoute(
              builder: (context) => QuestionPage(
                userId: responseData['userId']?.toString() ?? '',
                userName: widget.name,
                userEmail: widget.email,
              ),
            ),
          );
        }
      } else {
        throw Exception(responseData['message'] ?? 'Registration failed');
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text(e.toString())));
      }
    } finally {
      if (mounted) {
        setState(() => _isLoading = false);
      }
    }
  }

  @override
  void dispose() {
    for (var controller in _answerControllers) {
      controller.dispose();
    }
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFE9C46A),
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        iconTheme: const IconThemeData(color: Colors.white),
        title: Text(
          AppLocalizations.of(context)?.translate('security_questions') ??
              'Security Questions',
          style: const TextStyle(color: Colors.white),
        ),
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : SingleChildScrollView(
              padding: const EdgeInsets.symmetric(horizontal: 32),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const SizedBox(height: 20),
                  Text(
                    AppLocalizations.of(
                          context,
                        )?.translate('security_questions') ??
                        'Security Questions',
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 24,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    AppLocalizations.of(
                          context,
                        )?.translate('security_questions_subtitle') ??
                        'Please answer these security questions. They will be used to verify your identity if you forget your password.',
                    style: const TextStyle(color: Colors.white70, fontSize: 14),
                  ),
                  const SizedBox(height: 30),

                  // First Security Question
                  Text(
                    '${AppLocalizations.of(context)?.translate('question_number')?.replaceAll('{{number}}', '1') ?? 'Question 1'}',
                    style: const TextStyle(color: Colors.white, fontSize: 16),
                  ),
                  const SizedBox(height: 8),
                  Container(
                    decoration: BoxDecoration(
                      color: const Color(0xFFD3D3D3),
                      borderRadius: BorderRadius.circular(30),
                    ),
                    child: DropdownButtonFormField<String>(
                      value: _selectedQuestions[0],
                      dropdownColor: const Color(0xFFD3D3D3),
                      style: const TextStyle(
                        color: Colors.black87,
                        fontSize: 16,
                      ),
                      decoration: InputDecoration(
                        filled: true,
                        fillColor: Colors.transparent,
                        hintText:
                            AppLocalizations.of(
                              context,
                            )?.translate('select_question') ??
                            'Select a question',
                        hintStyle: const TextStyle(color: Colors.black54),
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.all(Radius.circular(30)),
                          borderSide: BorderSide.none,
                        ),
                        contentPadding: EdgeInsets.symmetric(
                          horizontal: 20,
                          vertical: 0,
                        ),
                      ),
                      items: _securityQuestions
                          .where((q) => q != _selectedQuestions[1])
                          .map(
                            (question) => DropdownMenuItem(
                              value: question,
                              child: Text(question),
                            ),
                          )
                          .toList(),
                      onChanged: (String? value) {
                        if (value != null) {
                          setState(() {
                            _selectedQuestions[0] = value;
                          });
                        }
                      },
                    ),
                  ),
                  const SizedBox(height: 16),
                  TextFormField(
                    controller: _answerControllers[0],
                    style: const TextStyle(color: Colors.black87),
                    decoration: InputDecoration(
                      filled: true,
                      fillColor: const Color(0xFFD3D3D3),
                      hintText:
                          AppLocalizations.of(
                            context,
                          )?.translate('your_answer') ??
                          'Your answer',
                      hintStyle: const TextStyle(color: Colors.black54),
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.all(Radius.circular(30)),
                        borderSide: BorderSide.none,
                      ),
                      contentPadding: EdgeInsets.symmetric(
                        horizontal: 20,
                        vertical: 16,
                      ),
                    ),
                  ),

                  // Second Security Question
                  const SizedBox(height: 20),
                  Text(
                    '${AppLocalizations.of(context)?.translate('question_number')?.replaceAll('{{number}}', '2') ?? 'Question 2'}',
                    style: const TextStyle(color: Colors.white, fontSize: 16),
                  ),
                  const SizedBox(height: 8),
                  Container(
                    decoration: BoxDecoration(
                      color: const Color(0xFFD3D3D3),
                      borderRadius: BorderRadius.circular(30),
                    ),
                    child: DropdownButtonFormField<String>(
                      value: _selectedQuestions[1],
                      dropdownColor: const Color(0xFFD3D3D3),
                      style: const TextStyle(
                        color: Colors.black87,
                        fontSize: 16,
                      ),
                      decoration: InputDecoration(
                        filled: true,
                        fillColor: Colors.transparent,
                        hintText:
                            AppLocalizations.of(
                              context,
                            )?.translate('select_different_question') ??
                            'Select a different question',
                        hintStyle: const TextStyle(color: Colors.black54),
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.all(Radius.circular(30)),
                          borderSide: BorderSide.none,
                        ),
                        contentPadding: EdgeInsets.symmetric(
                          horizontal: 20,
                          vertical: 0,
                        ),
                      ),
                      items: _securityQuestions
                          .where((q) => q != _selectedQuestions[0])
                          .map(
                            (question) => DropdownMenuItem(
                              value: question,
                              child: Text(question),
                            ),
                          )
                          .toList(),
                      onChanged: (String? value) {
                        if (value != null) {
                          setState(() {
                            _selectedQuestions[1] = value;
                          });
                        }
                      },
                    ),
                  ),
                  const SizedBox(height: 16),
                  TextFormField(
                    controller: _answerControllers[1],
                    style: const TextStyle(color: Colors.black87),
                    decoration: InputDecoration(
                      filled: true,
                      fillColor: const Color(0xFFD3D3D3),
                      hintText:
                          AppLocalizations.of(
                            context,
                          )?.translate('your_answer') ??
                          'Your answer',
                      hintStyle: const TextStyle(color: Colors.black54),
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.all(Radius.circular(30)),
                        borderSide: BorderSide.none,
                      ),
                      contentPadding: EdgeInsets.symmetric(
                        horizontal: 20,
                        vertical: 16,
                      ),
                    ),
                  ),

                  // Register Button
                  const SizedBox(height: 40),
                  SizedBox(
                    width: double.infinity,
                    height: 50,
                    child: ElevatedButton(
                      onPressed: _isLoading ? null : _registerUser,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: const Color(0xFFD3D3D3),
                        foregroundColor: Colors.black87,
                        elevation: 4,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                      ),
                      child: _isLoading
                          ? const SizedBox(
                              width: 20,
                              height: 20,
                              child: CircularProgressIndicator(
                                strokeWidth: 2,
                                color: Colors.black87,
                              ),
                            )
                          : Text(
                              AppLocalizations.of(
                                    context,
                                  )?.translate('complete_registration') ??
                                  'Complete Registration',
                              style: const TextStyle(
                                fontSize: 16,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                    ),
                  ),
                  const SizedBox(height: 20),
                ],
              ),
            ),
    );
  }
}
