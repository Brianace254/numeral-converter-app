import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'main.dart'; // To use the NumeralSystem enum
import 'conversion_utils.dart'; // Import our powerful conversion logic

enum Operation { add, subtract }

class CalculatorPage extends StatefulWidget {
  const CalculatorPage({super.key});

  @override
  State<CalculatorPage> createState() => _CalculatorPageState();
}

class _CalculatorPageState extends State<CalculatorPage> {
  final TextEditingController _operandAController = TextEditingController();
  final TextEditingController _operandBController = TextEditingController();

  NumeralSystem _inputSystem = NumeralSystem.decimal;
  Operation _operation = Operation.add;
  
  Map<NumeralSystem, String> _results = {
    NumeralSystem.decimal: '...',
    NumeralSystem.binary: '...',
    NumeralSystem.octal: '...',
    NumeralSystem.hexadecimal: '...',
  };

  void _calculate() {
    final String textA = _operandAController.text;
    final String textB = _operandBController.text;

    if (textA.isEmpty || textB.isEmpty) return;

    int base;
    switch (_inputSystem) {
      case NumeralSystem.binary: base = 2; break;
      case NumeralSystem.octal: base = 8; break;
      case NumeralSystem.hexadecimal: base = 16; break;
      case NumeralSystem.decimal:
      default: base = 10; break;
    }

    // Convert inputs to double using our utility function
    double valueA = stringToDouble(textA.toUpperCase(), base);
    double valueB = stringToDouble(textB.toUpperCase(), base);

    double resultDecimal;
    if (_operation == Operation.add) {
      resultDecimal = valueA + valueB;
    } else {
      resultDecimal = valueA - valueB;
    }

    // Update the state with the new results, converted using our utility function
    setState(() {
      _results[NumeralSystem.decimal] = doubleToString(resultDecimal, 10);
      _results[NumeralSystem.binary] = doubleToString(resultDecimal, 2);
      _results[NumeralSystem.octal] = doubleToString(resultDecimal, 8);
      _results[NumeralSystem.hexadecimal] = doubleToString(resultDecimal, 16);
    });
  }

  void _clearAll() {
    _operandAController.clear();
    _operandBController.clear();
    setState(() {
      _results = {
        NumeralSystem.decimal: '...',
        NumeralSystem.binary: '...',
        NumeralSystem.octal: '...',
        NumeralSystem.hexadecimal: '...',
      };
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Numeral Calculator'),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const Text('Input Number System', textAlign: TextAlign.center, style: TextStyle(fontWeight: FontWeight.bold)),
            const SizedBox(height: 8),
            SegmentedButton<NumeralSystem>(
              segments: const [
                ButtonSegment(value: NumeralSystem.decimal, label: Text('Dec')),
                ButtonSegment(value: NumeralSystem.binary, label: Text('Bin')),
                ButtonSegment(value: NumeralSystem.octal, label: Text('Oct')),
                ButtonSegment(value: NumeralSystem.hexadecimal, label: Text('Hex')),
              ],
              selected: {_inputSystem},
              onSelectionChanged: (newSelection) {
                setState(() {
                  _inputSystem = newSelection.first;
                });
              },
            ),
            const SizedBox(height: 24),

            _buildOperandField(_operandAController, 'First Number'),
            const SizedBox(height: 16),
            _buildOperandField(_operandBController, 'Second Number'),
            const SizedBox(height: 24),

            const Center(child: Text('Operation', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold))),
            const SizedBox(height: 8),
            ToggleButtons(
              isSelected: [
                _operation == Operation.add,
                _operation == Operation.subtract,
              ],
              onPressed: (index) {
                setState(() {
                  _operation = (index == 0) ? Operation.add : Operation.subtract;
                });
              },
              borderRadius: BorderRadius.circular(12),
              constraints: const BoxConstraints(minHeight: 48, minWidth: 100),
              children: const [ Icon(Icons.add), Icon(Icons.remove) ],
            ),
            const SizedBox(height: 24),
            
            ElevatedButton.icon(
              onPressed: _calculate,
              icon: const Icon(Icons.calculate),
              label: const Text('Calculate'),
              style: ElevatedButton.styleFrom(
                padding: const EdgeInsets.symmetric(vertical: 16),
                textStyle: const TextStyle(fontSize: 18),
              ),
            ),
            const SizedBox(height: 16),

            // ADDED: Clear button for better UX
            ElevatedButton.icon(
              onPressed: _clearAll,
              icon: const Icon(Icons.clear_all),
              label: const Text('Clear'),
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.red.shade900,
                foregroundColor: Colors.white,
              ),
            ),
            
            const SizedBox(height: 16),
            const Divider(),
            const SizedBox(height: 16),

            const Text('Result', style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold), textAlign: TextAlign.center),
            const SizedBox(height: 16),
            
            _buildResultRow('Decimal', _results[NumeralSystem.decimal]!),
            _buildResultRow('Binary', _results[NumeralSystem.binary]!),
            _buildResultRow('Octal', _results[NumeralSystem.octal]!),
            _buildResultRow('Hexadecimal', _results[NumeralSystem.hexadecimal]!),
          ],
        ),
      ),
    );
  }

  // UPDATED: Now allows decimal input based on the selected base
  Widget _buildOperandField(TextEditingController controller, String label) {
    RegExp filter;
    switch (_inputSystem) {
      case NumeralSystem.binary: filter = RegExp(r'[0-1.]'); break;
      case NumeralSystem.octal: filter = RegExp(r'[0-7.]'); break;
      case NumeralSystem.hexadecimal: filter = RegExp(r'[0-9a-fA-F.]'); break;
      case NumeralSystem.decimal:
      default: filter = RegExp(r'[\d.]'); break;
    }
    
    return TextField(
      controller: controller,
      style: const TextStyle(fontSize: 20, fontFamily: 'monospace'),
      keyboardType: const TextInputType.numberWithOptions(decimal: true),
      inputFormatters: [FilteringTextInputFormatter.allow(filter)],
      textCapitalization: _inputSystem == NumeralSystem.hexadecimal ? TextCapitalization.characters : TextCapitalization.none,
      decoration: InputDecoration(
        labelText: label,
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(12.0)),
        filled: true,
      ),
    );
  }

  // UPDATED: Added a copy button to each result row
  Widget _buildResultRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4.0),
      child: Row(
        children: [
          Text('$label:', style: const TextStyle(fontSize: 18, color: Colors.white70)),
          const Spacer(),
          Text(value, style: const TextStyle(fontSize: 20, fontFamily: 'monospace', fontWeight: FontWeight.bold)),
          IconButton(
            icon: const Icon(Icons.copy, size: 20),
            tooltip: 'Copy',
            onPressed: () {
              if (value.isNotEmpty && value != '...') {
                Clipboard.setData(ClipboardData(text: value));
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(content: Text('$label result copied to clipboard')),
                );
              }
            },
          ),
        ],
      ),
    );
  }

  @override
  void dispose() {
    _operandAController.dispose();
    _operandBController.dispose();
    super.dispose();
  }
}