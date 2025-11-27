import 'package:flutter/material.dart';
import 'dart:math';
import '../nexus_core/chromatic_palette.dart';
import '../quantum_widgets/parallax_backdrop.dart';

class CascadePlinkoArenaView extends StatefulWidget {
  const CascadePlinkoArenaView({super.key});
  
  @override
  State<CascadePlinkoArenaView> createState() => _CascadePlinkoArenaViewState();
}

class _CascadePlinkoArenaViewState extends State<CascadePlinkoArenaView> {
  String _displayValue = '0';
  String _expression = '';
  double? _firstOperand;
  String? _operator;
  bool _shouldResetDisplay = false;
  
  void _onDigitPress(String digit) {
    setState(() {
      if (_shouldResetDisplay || _displayValue == '0') {
        _displayValue = digit;
        _shouldResetDisplay = false;
      } else if (_displayValue.length < 12) {
        _displayValue += digit;
      }
    });
  }
  
  void _onDecimalPress() {
    setState(() {
      if (_shouldResetDisplay) {
        _displayValue = '0.';
        _shouldResetDisplay = false;
      } else if (!_displayValue.contains('.')) {
        _displayValue += '.';
      }
    });
  }
  
  void _onOperatorPress(String op) {
    setState(() {
      _firstOperand = double.tryParse(_displayValue);
      _operator = op;
      _expression = '$_displayValue $op';
      _shouldResetDisplay = true;
    });
  }
  
  void _onEqualsPress() {
    if (_firstOperand == null || _operator == null) return;
    
    final secondOperand = double.tryParse(_displayValue);
    if (secondOperand == null) return;
    
    double result = 0;
    
    switch (_operator) {
      case '+':
        result = _firstOperand! + secondOperand;
        break;
      case '−':
        result = _firstOperand! - secondOperand;
        break;
      case '×':
        result = _firstOperand! * secondOperand;
        break;
      case '÷':
        if (secondOperand != 0) {
          result = _firstOperand! / secondOperand;
        } else {
          setState(() {
            _displayValue = 'Error';
            _expression = '';
            _firstOperand = null;
            _operator = null;
          });
          return;
        }
        break;
      case '^':
        result = pow(_firstOperand!, secondOperand).toDouble();
        break;
    }
    
    setState(() {
      _displayValue = _formatResult(result);
      _expression = '';
      _firstOperand = null;
      _operator = null;
      _shouldResetDisplay = true;
    });
  }
  
  String _formatResult(double value) {
    if (value == value.toInt().toDouble()) {
      return value.toInt().toString();
    }
    String result = value.toStringAsFixed(8);
    result = result.replaceAll(RegExp(r'0+$'), '');
    if (result.endsWith('.')) {
      result = result.substring(0, result.length - 1);
    }
    if (result.length > 12) {
      return value.toStringAsExponential(4);
    }
    return result;
  }
  
  void _onClearPress() {
    setState(() {
      _displayValue = '0';
      _expression = '';
      _firstOperand = null;
      _operator = null;
      _shouldResetDisplay = false;
    });
  }
  
  void _onBackspacePress() {
    setState(() {
      if (_displayValue.length > 1) {
        _displayValue = _displayValue.substring(0, _displayValue.length - 1);
      } else {
        _displayValue = '0';
      }
    });
  }
  
  void _onScientificFunction(String func) {
    final value = double.tryParse(_displayValue);
    if (value == null) return;
    
    double result = 0;
    
    switch (func) {
      case 'sin':
        result = sin(value * pi / 180);
        break;
      case 'cos':
        result = cos(value * pi / 180);
        break;
      case 'tan':
        result = tan(value * pi / 180);
        break;
      case '√':
        if (value >= 0) {
          result = sqrt(value);
        } else {
          setState(() => _displayValue = 'Error');
          return;
        }
        break;
      case 'log':
        if (value > 0) {
          result = log(value) / ln10;
        } else {
          setState(() => _displayValue = 'Error');
          return;
        }
        break;
      case 'ln':
        if (value > 0) {
          result = log(value);
        } else {
          setState(() => _displayValue = 'Error');
          return;
        }
        break;
      case 'x²':
        result = value * value;
        break;
      case '±':
        result = -value;
        break;
      case 'π':
        result = pi;
        break;
      case 'e':
        result = e;
        break;
    }
    
    setState(() {
      _displayValue = _formatResult(result);
      _shouldResetDisplay = true;
    });
  }
  
  @override
  Widget build(BuildContext context) {
    final screenSize = MediaQuery.of(context).size;
    final isCompact = screenSize.width < 600;
    
    return Scaffold(
      appBar: AppBar(
        backgroundColor: ChromaticPalette.deepCobalt,
        foregroundColor: ChromaticPalette.arcticWhite,
        title: const Text(
          'Scientific Calculator',
          style: TextStyle(fontWeight: FontWeight.w700),
        ),
        elevation: 0,
      ),
      body: ParallaxBackdrop(
        assetPath: 'assets/images/lab_bg_1.png',
        overlayOpacity: 0.9,
        child: SafeArea(
          child: Column(
            children: [
              _buildDisplay(isCompact),
              Expanded(
                child: _buildKeypad(isCompact),
              ),
            ],
          ),
        ),
      ),
    );
  }
  
  Widget _buildDisplay(bool isCompact) {
    return Container(
      width: double.infinity,
      margin: EdgeInsets.all(isCompact ? 12 : 20),
      padding: EdgeInsets.all(isCompact ? 16 : 24),
      decoration: BoxDecoration(
        color: ChromaticPalette.midnightSteel,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: ChromaticPalette.deepCobalt.withValues(alpha: 0.3),
            blurRadius: 15,
            offset: const Offset(0, 5),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.end,
        children: [
          Text(
            _expression,
            style: TextStyle(
              color: ChromaticPalette.silverMist,
              fontSize: isCompact ? 16 : 20,
            ),
          ),
          const SizedBox(height: 8),
          FittedBox(
            fit: BoxFit.scaleDown,
            alignment: Alignment.centerRight,
            child: Text(
              _displayValue,
              style: TextStyle(
                color: ChromaticPalette.arcticWhite,
                fontSize: isCompact ? 42 : 56,
                fontWeight: FontWeight.w300,
                letterSpacing: 2,
              ),
            ),
          ),
        ],
      ),
    );
  }
  
  Widget _buildKeypad(bool isCompact) {
    return Container(
      margin: EdgeInsets.symmetric(horizontal: isCompact ? 8 : 16),
      child: Column(
        children: [
          _buildScientificRow(['sin', 'cos', 'tan', '√', 'log'], isCompact),
          const SizedBox(height: 6),
          _buildScientificRow(['ln', 'x²', '^', 'π', 'e'], isCompact),
          const SizedBox(height: 10),
          Expanded(
            child: Column(
              children: [
                _buildButtonRow(['C', '⌫', '±', '÷'], isCompact),
                _buildButtonRow(['7', '8', '9', '×'], isCompact),
                _buildButtonRow(['4', '5', '6', '−'], isCompact),
                _buildButtonRow(['1', '2', '3', '+'], isCompact),
                _buildButtonRow(['0', '.', '=', ''], isCompact, lastRow: true),
              ].expand((row) => [row, const SizedBox(height: 8)]).toList()
                ..removeLast(),
            ),
          ),
          const SizedBox(height: 12),
        ],
      ),
    );
  }
  
  Widget _buildScientificRow(List<String> buttons, bool isCompact) {
    return Row(
      children: buttons.map((btn) {
        return Expanded(
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 3),
            child: _buildScientificButton(btn, isCompact),
          ),
        );
      }).toList(),
    );
  }
  
  Widget _buildScientificButton(String label, bool isCompact) {
    return Material(
      color: ChromaticPalette.primaryAzure.withValues(alpha: 0.15),
      borderRadius: BorderRadius.circular(10),
      child: InkWell(
        onTap: () => _onScientificFunction(label),
        borderRadius: BorderRadius.circular(10),
        child: Container(
          padding: EdgeInsets.symmetric(vertical: isCompact ? 10 : 14),
          child: Center(
            child: Text(
              label,
              style: TextStyle(
                color: ChromaticPalette.primaryAzure,
                fontSize: isCompact ? 14 : 16,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ),
      ),
    );
  }
  
  Widget _buildButtonRow(List<String> buttons, bool isCompact, {bool lastRow = false}) {
    return Expanded(
      child: Row(
        children: buttons.asMap().entries.map((entry) {
          final index = entry.key;
          final btn = entry.value;
          
          if (btn.isEmpty) return const SizedBox.shrink();
          
          final isZero = lastRow && index == 0;
          
          return Expanded(
            flex: isZero ? 2 : 1,
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 4),
              child: _buildButton(btn, isCompact),
            ),
          );
        }).toList(),
      ),
    );
  }
  
  Widget _buildButton(String label, bool isCompact) {
    final isOperator = ['÷', '×', '−', '+', '='].contains(label);
    final isFunction = ['C', '⌫', '±'].contains(label);
    
    Color bgColor;
    Color textColor;
    
    if (isOperator) {
      bgColor = ChromaticPalette.primaryAzure;
      textColor = ChromaticPalette.arcticWhite;
    } else if (isFunction) {
      bgColor = ChromaticPalette.celestialBlue.withValues(alpha: 0.3);
      textColor = ChromaticPalette.deepCobalt;
    } else {
      bgColor = ChromaticPalette.arcticWhite;
      textColor = ChromaticPalette.midnightSteel;
    }
    
    return Material(
      color: bgColor,
      borderRadius: BorderRadius.circular(16),
      elevation: isOperator ? 4 : 2,
      shadowColor: isOperator 
          ? ChromaticPalette.primaryAzure.withValues(alpha: 0.4)
          : Colors.black12,
      child: InkWell(
        onTap: () => _onButtonPress(label),
        borderRadius: BorderRadius.circular(16),
        child: Container(
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(16),
            border: isOperator ? null : Border.all(
              color: ChromaticPalette.crystalIce,
              width: 1,
            ),
          ),
          child: Center(
            child: Text(
              label,
              style: TextStyle(
                color: textColor,
                fontSize: isCompact ? 24 : 28,
                fontWeight: isOperator ? FontWeight.w600 : FontWeight.w500,
              ),
            ),
          ),
        ),
      ),
    );
  }
  
  void _onButtonPress(String label) {
    if (RegExp(r'[0-9]').hasMatch(label)) {
      _onDigitPress(label);
    } else if (label == '.') {
      _onDecimalPress();
    } else if (['+', '−', '×', '÷', '^'].contains(label)) {
      _onOperatorPress(label);
    } else if (label == '=') {
      _onEqualsPress();
    } else if (label == 'C') {
      _onClearPress();
    } else if (label == '⌫') {
      _onBackspacePress();
    } else if (label == '±') {
      _onScientificFunction('±');
    }
  }
}
