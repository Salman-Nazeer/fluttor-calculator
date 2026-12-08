import 'package:flutter/material.dart';

import '../constants/app_colors.dart';
import '../widgets/calculator_button.dart';
import '../widgets/calculator_display.dart';

class CalculatorScreen extends StatefulWidget {
  const CalculatorScreen({super.key});

  @override
  State<CalculatorScreen> createState() {
    return _CalculatorScreenState();
  }
}

class _CalculatorScreenState extends State<CalculatorScreen> {
  String displayValue = '0';
  String history = '';

  double? firstNumber;
  String? selectedOperator;

  bool startNewNumber = true;

  void addDigit(String number) {
    setState(() {
      if (displayValue == 'Error' || startNewNumber || displayValue == '0') {
        displayValue = number;
        startNewNumber = false;
      } else {
        displayValue += number;
      }
    });
  }

  void addDecimal() {
    setState(() {
      if (displayValue == 'Error' || startNewNumber || displayValue == '0') {
        displayValue = '0.';
        startNewNumber = false;
      } else if (!displayValue.contains('.')) {
        displayValue += '.';
      }
    });
  }

  void selectOperator(String operation) {
    if (displayValue == 'Error') {
      return;
    }

    double? currentNumber = double.tryParse(displayValue);

    if (currentNumber == null) {
      return;
    }

    setState(() {
      if (firstNumber != null && selectedOperator != null && !startNewNumber) {
        double? intermediateResult = performCalculation(number1: firstNumber!, number2: currentNumber, operation: selectedOperator!);

        if (intermediateResult == null) {
          setError();
          return;
        }

        firstNumber = intermediateResult;
        displayValue = formatResult(intermediateResult);
      } else {
        firstNumber = currentNumber;
      }

      selectedOperator = operation;

      history = '${formatResult(firstNumber!)} $operation';

      startNewNumber = true;
    });
  }

  void calculateResult() {
    if (displayValue == 'Error' || firstNumber == null || selectedOperator == null || startNewNumber) {
      return;
    }

    double? secondNumber = double.tryParse(displayValue);

    if (secondNumber == null) {
      return;
    }

    setState(() {
      double storedFirstNumber = firstNumber!;
      String storedOperator = selectedOperator!;

      double? answer = performCalculation(
        number1: storedFirstNumber,
        number2: secondNumber,
        operation: storedOperator,
      );

      history =
          '${formatResult(storedFirstNumber)} '
          '$storedOperator '
          '${formatResult(secondNumber)} =';

      if (answer == null) {
        setError();
        return;
      }

      displayValue = formatResult(answer);

      firstNumber = null;
      selectedOperator = null;
      startNewNumber = true;
    });
  }

  double? performCalculation({required double number1, required double number2, required String operation}) {
    switch (operation) {
      case '+':
        return number1 + number2;
      case '−':
        return number1 - number2;
      case '×':
        return number1 * number2;
      case '÷':
        if (number2 == 0) {
          return null;
        }
        return number1 / number2;
      default:
        return null;
    }
  }

  void clearAll() {
    setState(() {
      displayValue = '0';
      history = '';
      firstNumber = null;
      selectedOperator = null;
      startNewNumber = true;
    });
  }

  void deleteLast() {
    if (displayValue == 'Error' || startNewNumber) {
      return;
    }

    setState(() {
      if (displayValue.length <= 1) {
        displayValue = '0';
        startNewNumber = true;
      } else if (displayValue.startsWith('-') && displayValue.length == 2) {
        displayValue = '0';
        startNewNumber = true;
      } else {
        displayValue = displayValue.substring(0, displayValue.length - 1);
      }
    });
  }

  void changeSign() {
    if (displayValue == 'Error' || displayValue == '0' || startNewNumber) {
      return;
    }

    setState(() {
      if (displayValue.startsWith('-')) {
        displayValue = displayValue.substring(1);
      } else {
        displayValue = '-$displayValue';
      }
    });
  }

  void setError() {
    displayValue = 'Error';
    firstNumber = null;
    selectedOperator = null;
    startNewNumber = true;
  }

  String formatResult(double number) {
    if (!number.isFinite) {
      return 'Error';
    }

    if (number == number.truncateToDouble()) {
      return number.toInt().toString();
    }

    String formattedNumber = number.toStringAsFixed(8);

    while (formattedNumber.endsWith('0')) {
      formattedNumber = formattedNumber.substring(0, formattedNumber.length - 1);
    }

    if (formattedNumber.endsWith('.')) {
      formattedNumber = formattedNumber.substring(0, formattedNumber.length - 1);
    }

    return formattedNumber;
  }

  Widget buildButton({
    required String label,
    required VoidCallback onPressed,
    required Color color,
    int flex = 1,
  }) {
    return Expanded(
      flex: flex,
      child: Padding(
        padding: const EdgeInsets.all(5),
        child: CalculatorButton(label: label, backgroundColor: color, onPressed: onPressed),
      ),
    );
  }

  Widget buildButtonRow(List<Widget> buttons) {
    return Expanded(
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: buttons,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.backgroundColor,
      appBar: AppBar(
        title: const Text(
          'My Calculator',
          style: TextStyle(color: Colors.white, fontWeight: FontWeight.w600),
        ),
        centerTitle: true,
        elevation: 0,
        backgroundColor: AppColors.backgroundColor,
      ),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(12),
          child: Column(
            children: [
              Expanded(
                flex: 3,
                child: CalculatorDisplay(history: history, displayValue: displayValue),
              ),
              Expanded(
                flex: 7,
                child: Column(
                  children: [
                    buildButtonRow([
                      buildButton(label: 'AC', onPressed: clearAll, color: AppColors.actionButtonColor),
                      buildButton(label: 'C', onPressed: deleteLast, color: AppColors.actionButtonColor),
                      buildButton(label: '+/−', onPressed: changeSign, color: AppColors.actionButtonColor),
                      buildButton(
                        label: '÷',
                        onPressed: () {
                          selectOperator('÷');
                        },
                        color: AppColors.operatorButtonColor,
                      ),
                    ]),
                    buildButtonRow([
                      buildButton(
                        label: '7',
                        onPressed: () {
                          addDigit('7');
                        },
                        color: AppColors.numberButtonColor,
                      ),
                      buildButton(
                        label: '8',
                        onPressed: () {
                          addDigit('8');
                        },
                        color: AppColors.numberButtonColor,
                      ),
                      buildButton(
                        label: '9',
                        onPressed: () {
                          addDigit('9');
                        },
                        color: AppColors.numberButtonColor,
                      ),
                      buildButton(
                        label: '×',
                        onPressed: () {
                          selectOperator('×');
                        },
                        color: AppColors.operatorButtonColor,
                      ),
                    ]),
                    buildButtonRow([
                      buildButton(
                        label: '4',
                        onPressed: () {
                          addDigit('4');
                        },
                        color: AppColors.numberButtonColor,
                      ),
                      buildButton(
                        label: '5',
                        onPressed: () {
                          addDigit('5');
                        },
                        color: AppColors.numberButtonColor,
                      ),
                      buildButton(
                        label: '6',
                        onPressed: () {
                          addDigit('6');
                        },
                        color: AppColors.numberButtonColor,
                      ),
                      buildButton(
                        label: '−',
                        onPressed: () {
                          selectOperator('−');
                        },
                        color: AppColors.operatorButtonColor,
                      ),
                    ]),
                    buildButtonRow([
                      buildButton(
                        label: '1',
                        onPressed: () {
                          addDigit('1');
                        },
                        color: AppColors.numberButtonColor,
                      ),
                      buildButton(
                        label: '2',
                        onPressed: () {
                          addDigit('2');
                        },
                        color: AppColors.numberButtonColor,
                      ),
                      buildButton(
                        label: '3',
                        onPressed: () {
                          addDigit('3');
                        },
                        color: AppColors.numberButtonColor,
                      ),
                      buildButton(
                        label: '+',
                        onPressed: () {
                          selectOperator('+');
                        },
                        color: AppColors.operatorButtonColor,
                      ),
                    ]),
                    buildButtonRow([
                      buildButton(
                        label: '0',
                        flex: 2,
                        onPressed: () {
                          addDigit('0');
                        },
                        color: AppColors.numberButtonColor,
                      ),
                      buildButton(label: '.', onPressed: addDecimal, color: AppColors.numberButtonColor),
                      buildButton(label: '=', onPressed: calculateResult, color: AppColors.operatorButtonColor),
                    ]),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
