import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'calculator_page.dart';
import 'conversion_utils.dart'; // Import our new conversion logic

void main() {
  runApp(const NumConverterApp());
}

enum NumeralSystem {
  decimal,
  binary,
  octal,
  hexadecimal,
}

class NumConverterApp extends StatelessWidget {
  const NumConverterApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Numeral Converter',
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(
          seedColor: Colors.deepPurple,
          brightness: Brightness.dark,
        ),
        useMaterial3: true,
      ),
      home: const ConverterHomePage(),
    );
  }
}

class ConverterHomePage extends StatefulWidget {
  const ConverterHomePage({super.key});

  @override
  State<ConverterHomePage> createState() => _ConverterHomePageState();
}

class _ConverterHomePageState extends State<ConverterHomePage> {
  final TextEditingController _decimalController = TextEditingController();
  final TextEditingController _binaryController = TextEditingController();
  final TextEditingController _octalController = TextEditingController();
  final TextEditingController _hexadecimalController = TextEditingController();

  // The _convert function is now updated to use our new double-based logic.
  void _convert(String value, NumeralSystem fromSystem) {
    if (value.isEmpty) {
      _clearAllFields();
      return;
    }

    // Determine the base of the input number
    int base;
    switch(fromSystem) {
      case NumeralSystem.binary: base = 2; break;
      case NumeralSystem.octal: base = 8; break;
      case NumeralSystem.hexadecimal: base = 16; break;
      case NumeralSystem.decimal:
      default: base = 10; break;
    }

    // Convert the input string to a standard double value
    double? decimalValue = stringToDouble(value.toUpperCase(), base);

    if (decimalValue == 0.0 && value != "0" && value != "0.0") {
      _clearOtherFields(fromSystem);
      return;
    }

    // Convert the double value to the other bases and update the controllers
    if (fromSystem != NumeralSystem.decimal) {
      _decimalController.text = doubleToString(decimalValue, 10);
    }
    if (fromSystem != NumeralSystem.binary) {
      _binaryController.text = doubleToString(decimalValue, 2);
    }
    if (fromSystem != NumeralSystem.octal) {
      _octalController.text = doubleToString(decimalValue, 8);
    }
    if (fromSystem != NumeralSystem.hexadecimal) {
      _hexadecimalController.text = doubleToString(decimalValue, 16);
    }
  }

  void _clearAllFields() {
    _decimalController.clear();
    _binaryController.clear();
    _octalController.clear();
    _hexadecimalController.clear();
  }
  
  void _clearOtherFields(NumeralSystem fromSystem) {
     if (fromSystem != NumeralSystem.decimal) _decimalController.clear();
     if (fromSystem != NumeralSystem.binary) _binaryController.clear();
     if (fromSystem != NumeralSystem.octal) _octalController.clear();
     if (fromSystem != NumeralSystem.hexadecimal) _hexadecimalController.clear();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Numeral System Converter'),
        backgroundColor: Theme.of(context).colorScheme.inversePrimary,
        actions: [
          IconButton(
            icon: const Icon(Icons.calculate),
            tooltip: 'Calculator',
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(builder: (context) => const CalculatorPage()),
              );
            },
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: <Widget>[
            // The input formatters are updated to allow a single decimal point.
            _buildNumberInputField(
              controller: _decimalController,
              label: 'Decimal',
              system: NumeralSystem.decimal,
              inputFormatters: [FilteringTextInputFormatter.allow(RegExp(r'[\d.]'))],
            ),
            const SizedBox(height: 16),
            _buildNumberInputField(
              controller: _binaryController,
              label: 'Binary',
              system: NumeralSystem.binary,
              inputFormatters: [FilteringTextInputFormatter.allow(RegExp(r'[0-1.]'))],
            ),
            const SizedBox(height: 16),
            _buildNumberInputField(
              controller: _octalController,
              label: 'Octal',
              system: NumeralSystem.octal,
              inputFormatters: [FilteringTextInputFormatter.allow(RegExp(r'[0-7.]'))],
            ),
            const SizedBox(height: 16),
            _buildNumberInputField(
              controller: _hexadecimalController,
              label: 'Hexadecimal',
              system: NumeralSystem.hexadecimal,
              inputFormatters: [FilteringTextInputFormatter.allow(RegExp(r'[0-9a-fA-F.]'))],
              textCapitalization: TextCapitalization.characters,
            ),
            const SizedBox(height: 24),
            ElevatedButton.icon(
              onPressed: _clearAllFields,
              icon: const Icon(Icons.clear_all),
              label: const Text('Clear All'),
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.red.shade900,
                foregroundColor: Colors.white,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildNumberInputField({
    required TextEditingController controller,
    required String label,
    required NumeralSystem system,
    List<TextInputFormatter>? inputFormatters,
    TextCapitalization textCapitalization = TextCapitalization.none,
  }) {
    return TextField(
      controller: controller,
      onChanged: (value) {
        _convert(value, system);
      },
      keyboardType: const TextInputType.numberWithOptions(decimal: true), // Use decimal keyboard
      inputFormatters: inputFormatters,
      textCapitalization: textCapitalization,
      style: const TextStyle(fontSize: 20, fontFamily: 'monospace'),
      decoration: InputDecoration(
        labelText: label,
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12.0),
        ),
        filled: true,
        suffixIcon: IconButton(
          icon: const Icon(Icons.copy),
          tooltip: 'Copy',
          onPressed: () {
            final text = controller.text;
            if (text.isNotEmpty) {
              Clipboard.setData(ClipboardData(text: text));
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(content: Text('$label value copied to clipboard')),
              );
            }
          },
        ),
      ),
    );
  }

  @override
  void dispose() {
    _decimalController.dispose();
    _binaryController.dispose();
    _octalController.dispose();
    _hexadecimalController.dispose();
    super.dispose();
  }
}