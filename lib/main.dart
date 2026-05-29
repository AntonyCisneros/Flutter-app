import 'package:flutter/material.dart';

void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Calculadora',
      theme: ThemeData(
        useMaterial3: true,
        colorScheme: ColorScheme.fromSeed(seedColor: const Color(0xFF0F172A)),
        scaffoldBackgroundColor: const Color(0xFF0B1020),
      ),
      home: const CalculatorPage(),
    );
  }
}

class CalculatorPage extends StatefulWidget {
  const CalculatorPage({super.key});

  @override
  State<CalculatorPage> createState() => _CalculatorPageState();
}

class _CalculatorPageState extends State<CalculatorPage> {
  String _expression = '0';
  String _result = '0';
  bool _isNewInput = true;

  void _onButtonPressed(String value) {
    setState(() {
      if (value == 'C') {
        _expression = '0';
        _result = '0';
        _isNewInput = true;
        return;
      }

      if (value == 'DEL') {
        if (_expression.length <= 1) {
          _expression = '0';
          _isNewInput = true;
          return;
        }

        _expression = _expression.substring(0, _expression.length - 1);
        if (_expression.isEmpty) {
          _expression = '0';
          _isNewInput = true;
        } else if (_isOperatorChar(_expression)) {
          _isNewInput = true;
        }
        return;
      }

      if (value == '=') {
        final expressionToEvaluate = _trimTrailingOperator(_expression);
        _result = _formatNumber(_evaluateExpression(expressionToEvaluate));
        _expression = _result;
        _isNewInput = true;
        return;
      }

      if (_isOperatorChar(value)) {
        if (_expression == '0' && value == '-') {
          _expression = '-';
          _isNewInput = false;
          return;
        }

        if (_expression.isNotEmpty && _isOperatorChar(_expression[_expression.length - 1])) {
          _expression = _expression.substring(0, _expression.length - 1) + value;
        } else {
          _expression += value;
        }

        _isNewInput = true;
        return;
      }

      if (value == '.') {
        final currentToken = _currentNumberToken(_expression);
        if (currentToken.contains('.')) return;

        if (_isNewInput || _expression == '0' || (_expression.length == 1 && _expression == '-')) {
          _expression = _expression == '-' ? '-0.' : '0.';
          _isNewInput = false;
          return;
        }

        if (_expression.isNotEmpty && _isOperatorChar(_expression[_expression.length - 1])) {
          _expression += '0.';
          _isNewInput = false;
          return;
        }
      }

      if (_isNewInput || _expression == '0') {
        _expression = value;
        _isNewInput = false;
      } else if (_expression == '-' && value != '.') {
        _expression = '-$value';
        _isNewInput = false;
      } else {
        _expression += value;
        _isNewInput = false;
      }
    });
  }

  bool _isOperatorChar(String value) => value.length == 1 && const ['+', '-', '×', '÷'].contains(value);

  String _currentNumberToken(String expression) {
    var index = expression.length - 1;
    while (index >= 0 && !_isOperatorChar(expression[index])) {
      index--;
    }
    return expression.substring(index + 1);
  }

  String _trimTrailingOperator(String expression) {
    if (expression.isNotEmpty && _isOperatorChar(expression[expression.length - 1])) {
      return expression.substring(0, expression.length - 1);
    }
    return expression;
  }

  double _evaluateExpression(String expression) {
    if (expression.isEmpty || expression == '-') {
      return 0;
    }

    final sanitized = expression.replaceAll('×', '*').replaceAll('÷', '/');
    final tokens = _tokenize(sanitized);
    final postfix = _toPostfix(tokens);
    return _evaluatePostfix(postfix);
  }

  List<String> _tokenize(String expression) {
    final tokens = <String>[];
    final buffer = StringBuffer();

    for (var index = 0; index < expression.length; index++) {
      final char = expression[index];

      if ('0123456789.'.contains(char)) {
        buffer.write(char);
        continue;
      }

      if (char == '-' && (index == 0 || '+-*/'.contains(expression[index - 1]))) {
        buffer.write(char);
        continue;
      }

      if (buffer.isNotEmpty) {
        tokens.add(buffer.toString());
        buffer.clear();
      }

      if ('+-*/'.contains(char)) {
        tokens.add(char);
      }
    }

    if (buffer.isNotEmpty) {
      tokens.add(buffer.toString());
    }

    return tokens;
  }

  List<String> _toPostfix(List<String> tokens) {
    final output = <String>[];
    final operators = <String>[];

    int precedence(String operator) {
      switch (operator) {
        case '*':
        case '/':
          return 2;
        case '+':
        case '-':
          return 1;
        default:
          return 0;
      }
    }

    for (final token in tokens) {
      if (double.tryParse(token) != null) {
        output.add(token);
        continue;
      }

      while (operators.isNotEmpty && precedence(operators.last) >= precedence(token)) {
        output.add(operators.removeLast());
      }
      operators.add(token);
    }

    while (operators.isNotEmpty) {
      output.add(operators.removeLast());
    }

    return output;
  }

  double _evaluatePostfix(List<String> postfix) {
    final stack = <double>[];

    for (final token in postfix) {
      final number = double.tryParse(token);
      if (number != null) {
        stack.add(number);
        continue;
      }

      if (stack.length < 2) {
        return 0;
      }

      final right = stack.removeLast();
      final left = stack.removeLast();

      switch (token) {
        case '+':
          stack.add(left + right);
          break;
        case '-':
          stack.add(left - right);
          break;
        case '*':
          stack.add(left * right);
          break;
        case '/':
          stack.add(right == 0 ? 0 : left / right);
          break;
      }
    }

    return stack.isEmpty ? 0 : stack.last;
  }

  String _formatNumber(double value) {
    if (value == value.roundToDouble()) {
      return value.toInt().toString();
    }

    return value.toStringAsFixed(6).replaceFirst(RegExp(r'\.0+$|0+$'), '');
  }

  Widget _buildButton(
    String label, {
    Color? background,
    Color? foreground,
    int flex = 1,
  }) {
    return Expanded(
      flex: flex,
      child: Padding(
        padding: const EdgeInsets.all(6),
        child: SizedBox(
          height: 72,
          child: ElevatedButton(
            onPressed: () => _onButtonPressed(label),
            style: ElevatedButton.styleFrom(
              backgroundColor: background ?? const Color(0xFF172033),
              foregroundColor: foreground ?? Colors.white,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
              elevation: 0,
            ),
            child: Text(
              label,
              style: TextStyle(
                fontSize: label == '=' ? 28 : 24,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: Container(
          decoration: const BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: [Color(0xFF0B1020), Color(0xFF111827), Color(0xFF0F172A)],
            ),
          ),
          child: Column(
            children: [
              const SizedBox(height: 24),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 24),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: const [
                    Text(
                      'Calculadora',
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 22,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    Icon(Icons.calculate_outlined, color: Colors.white70),
                  ],
                ),
              ),
              const Spacer(),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 24),
                child: Align(
                  alignment: Alignment.centerRight,
                  child: Text(
                    _expression,
                    textAlign: TextAlign.right,
                    maxLines: 2,
                    style: const TextStyle(
                      color: Colors.white70,
                      fontSize: 40,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 12),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 24),
                child: Align(
                  alignment: Alignment.centerRight,
                  child: Text(
                    _result,
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 56,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 28),
              Container(
                width: double.infinity,
                decoration: const BoxDecoration(
                  color: Color(0xFF101827),
                  borderRadius: BorderRadius.vertical(top: Radius.circular(36)),
                ),
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(16, 20, 16, 24),
                  child: Column(
                    children: [
                      Row(
                        children: [
                          _buildButton('C', background: const Color(0xFF243041), foreground: const Color(0xFFFB7185)),
                          _buildButton('DEL', background: const Color(0xFF243041), foreground: const Color(0xFFF59E0B)),
                          _buildButton('÷', background: const Color(0xFF1F2937), foreground: const Color(0xFF60A5FA)),
                          _buildButton('×', background: const Color(0xFF1F2937), foreground: const Color(0xFF60A5FA)),
                        ],
                      ),
                      Row(
                        children: [
                          _buildButton('7'),
                          _buildButton('8'),
                          _buildButton('9'),
                          _buildButton('-', background: const Color(0xFF1F2937), foreground: const Color(0xFF60A5FA)),
                        ],
                      ),
                      Row(
                        children: [
                          _buildButton('4'),
                          _buildButton('5'),
                          _buildButton('6'),
                          _buildButton('+', background: const Color(0xFF1F2937), foreground: const Color(0xFF60A5FA)),
                        ],
                      ),
                      Row(
                        children: [
                          _buildButton('1'),
                          _buildButton('2'),
                          _buildButton('3'),
                          _buildButton('=', background: const Color(0xFF2563EB), foreground: Colors.white),
                        ],
                      ),
                      Row(
                        children: [
                          _buildButton('0', flex: 2),
                          _buildButton('.'),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
