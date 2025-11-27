import 'package:flutter/material.dart';
import 'package:math_expressions/math_expressions.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() => runApp(CalculatorApp());

class CalculatorApp extends StatefulWidget {
  @override
  _CalculatorAppState createState() => _CalculatorAppState();
}

class _CalculatorAppState extends State<CalculatorApp> {
  bool isDarkTheme = false;
  bool isScientific = false;
  String input = '';
  String result = '';

  @override
  void initState() {
    super.initState();
    _loadTheme();
  }

  Future<void> _loadTheme() async {
    SharedPreferences prefs = await SharedPreferences.getInstance();
    setState(() {
      isDarkTheme = prefs.getBool('isDarkTheme') ?? false;
    });
  }

  Future<void> toggleTheme() async {
    SharedPreferences prefs = await SharedPreferences.getInstance();
    setState(() {
      isDarkTheme = !isDarkTheme;
      prefs.setBool('isDarkTheme', isDarkTheme);
    });
  }

  void toggleMode() {
    setState(() {
      isScientific = !isScientific;
    });
  }

  void buttonPressed(String value) {
    setState(() {
      if (value == 'C') {
        input = '';
        result = '';
      } else if (value == '=') {
        result = _evaluate(input);
      } else {
        input += value;
      }
    });
  }

  String _evaluate(String expression) {
    try {
      expression = expression.replaceAll('√', 'sqrt');
      Parser p = Parser();
      Expression exp = p.parse(expression);
      ContextModel cm = ContextModel();
      double eval = exp.evaluate(EvaluationType.REAL, cm);
      return eval.toString();
    } catch (e) {
      return 'Error';
    }
  }

  @override
  Widget build(BuildContext context) {
    ThemeData theme = isDarkTheme ? ThemeData.dark() : ThemeData.light();

    return MaterialApp(
      theme: theme,
      home: Scaffold(
        appBar: AppBar(
          title: Text('Calculator'),
          actions: [
            IconButton(
              icon: Icon(Icons.science),
              tooltip: 'Toggle Scientific Mode',
              onPressed: toggleMode,
            ),
            IconButton(
              icon: Icon(isDarkTheme ? Icons.wb_sunny : Icons.nightlight_round),
              tooltip: 'Toggle Theme',
              onPressed: toggleTheme,
            ),
          ],
        ),
        body: Column(
          children: [
            Expanded(
              child: Container(
                padding: EdgeInsets.all(24),
                alignment: Alignment.bottomRight,
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.end,
                  children: [
                    Text(input, style: TextStyle(fontSize: 32)),
                    SizedBox(height: 10),
                    Text(result, style: TextStyle(fontSize: 24, color: Colors.grey)),
                  ],
                ),
              ),
            ),
            _buildButtons()
          ],
        ),
      ),
    );
  }

  Widget _buildButtons() {
    final basicButtons = [
      ['7', '8', '9', '/'],
      ['4', '5', '6', '*'],
      ['1', '2', '3', '-'],
      ['C', '0', '=', '+'],
    ];

    final scientificButtons = [
      ['sin', 'cos', 'tan', '√'],
      ['log', 'ln', '^', '%'],
    ];

    final allButtons = isScientific ? [...scientificButtons, ...basicButtons] : basicButtons;

    return Column(
      children: allButtons.map((row) {
        return Row(
          mainAxisAlignment: MainAxisAlignment.spaceEvenly,
          children: row.map((btn) {
            final isOperator = ['/', '*', '-', '+', '=', 'C', 'sin', 'cos', 'tan', '√', 'log', 'ln', '^', '%'].contains(btn);
            final buttonColor = isOperator ? Colors.white : Colors.black;
            final textColor = isOperator ? Colors.black : Colors.white;

            return Padding(
              padding: const EdgeInsets.all(8.0),
              child: ElevatedButton(
                onPressed: () => buttonPressed(btn),
                child: Text(btn, style: TextStyle(fontSize: 20, color: textColor)),
                style: ElevatedButton.styleFrom(
                  backgroundColor: buttonColor,
                  padding: EdgeInsets.all(20),
                  shape: CircleBorder(),
                ),
              ),
            );
          }).toList(),
        );
      }).toList(),
    );
  }
}