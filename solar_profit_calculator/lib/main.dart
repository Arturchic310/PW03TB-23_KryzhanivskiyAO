import 'dart:math' as math;

import 'package:flutter/material.dart';

void main() {
  runApp(const SolarProfitCalculatorApp());
}

class SolarProfitCalculatorApp extends StatelessWidget {
  const SolarProfitCalculatorApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Калькулятор прибутку СЕС',
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.orange),
        useMaterial3: true,
      ),
      home: const SolarCalculatorPage(),
    );
  }
}

class SolarCalculatorPage extends StatefulWidget {
  const SolarCalculatorPage({super.key});

  @override
  State<SolarCalculatorPage> createState() => _SolarCalculatorPageState();
}

class _SolarCalculatorPageState extends State<SolarCalculatorPage> {
  final _formKey = GlobalKey<FormState>();

  final _pcController = TextEditingController(text: '5');
  final _sigma1Controller = TextEditingController(text: '1');
  final _sigma2Controller = TextEditingController(text: '0.25');
  final _tariffController = TextEditingController(text: '7');
  final _deltaController = TextEditingController(text: '5');

  CalculationResult? result;

  @override
  void dispose() {
    _pcController.dispose();
    _sigma1Controller.dispose();
    _sigma2Controller.dispose();
    _tariffController.dispose();
    _deltaController.dispose();
    super.dispose();
  }

  double? _parsePositive(String value) {
    final normalized = value.replaceAll(',', '.').trim();
    final number = double.tryParse(normalized);
    if (number == null || number <= 0) {
      return null;
    }
    return number;
  }

  void _calculate() {
    if (!_formKey.currentState!.validate()) return;

    final pc = _parsePositive(_pcController.text)!;
    final sigma1 = _parsePositive(_sigma1Controller.text)!;
    final sigma2 = _parsePositive(_sigma2Controller.text)!;
    final tariff = _parsePositive(_tariffController.text)!;
    final deltaPercent = _parsePositive(_deltaController.text)!;

    setState(() {
      result = SolarCalculator.calculate(
        pcMw: pc,
        sigma1Mw: sigma1,
        sigma2Mw: sigma2,
        tariffPerKwh: tariff,
        tolerancePercent: deltaPercent,
      );
    });
  }

  void _fillExample() {
    setState(() {
      _pcController.text = '5';
      _sigma1Controller.text = '1';
      _sigma2Controller.text = '0.25';
      _tariffController.text = '7';
      _deltaController.text = '5';
    });
    _calculate();
  }

  String _money(double value) {
    return value.toStringAsFixed(2);
  }

  String _percent(double value) {
    return (value * 100).toStringAsFixed(2);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Калькулятор прибутку СЕС'),
        centerTitle: true,
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Form(
                    key: _formKey,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          'Вхідні дані',
                          style: TextStyle(
                            fontSize: 20,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        const SizedBox(height: 12),
                        _numberField(
                          controller: _pcController,
                          label: 'Середньодобова потужність Pc, МВт',
                        ),
                        _numberField(
                          controller: _sigma1Controller,
                          label: 'Початкове σ₁, МВт',
                        ),
                        _numberField(
                          controller: _sigma2Controller,
                          label: 'Покращене σ₂, МВт',
                        ),
                        _numberField(
                          controller: _tariffController,
                          label: 'Вартість електроенергії B, грн/кВт·год',
                        ),
                        _numberField(
                          controller: _deltaController,
                          label: 'Допустима похибка δ, %',
                        ),
                        const SizedBox(height: 12),
                        Wrap(
                          spacing: 12,
                          runSpacing: 12,
                          children: [
                            FilledButton.icon(
                              onPressed: _calculate,
                              icon: const Icon(Icons.calculate_outlined),
                              label: const Text('Розрахувати'),
                            ),
                            OutlinedButton.icon(
                              onPressed: _fillExample,
                              icon: const Icon(Icons.auto_fix_high_outlined),
                              label: const Text('Заповнити приклад'),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 16),
              if (result != null) ...[
                Card(
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          'Підсумкові результати',
                          style: TextStyle(
                            fontSize: 20,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        const SizedBox(height: 12),
                        _resultTile(
                          'Частка енергії без небалансів (до покращення)',
                          '${_percent(result!.share1)} %',
                        ),
                        _resultTile(
                          'Частка енергії без небалансів (після покращення)',
                          '${_percent(result!.share2)} %',
                        ),
                        _resultTile(
                          'Добовий прибуток/збиток до покращення',
                          '${_money(result!.netProfit1)} грн',
                        ),
                        _resultTile(
                          'Добовий прибуток/збиток після покращення',
                          '${_money(result!.netProfit2)} грн',
                        ),
                        _resultTile(
                          'Додатковий прибуток від вдосконалення',
                          '${_money(result!.benefit)} грн',
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 16),
                Card(
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          'Деталізація розрахунку',
                          style: TextStyle(
                            fontSize: 20,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        const SizedBox(height: 12),
                        Text('Діапазон допустимої потужності: '
                            '${result!.lowerBound.toStringAsFixed(3)} ... ${result!.upperBound.toStringAsFixed(3)} МВт'),
                        const SizedBox(height: 8),
                        Text('Добова генерація: ${result!.dailyEnergyMwh.toStringAsFixed(3)} МВт·год'),
                        const Divider(height: 24),
                        Text(
                          'До покращення прогнозу',
                          style: Theme.of(context).textTheme.titleMedium,
                        ),
                        const SizedBox(height: 8),
                        Text('Енергія без небалансів: ${result!.goodEnergy1.toStringAsFixed(3)} МВт·год'),
                        Text('Енергія з небалансами: ${result!.badEnergy1.toStringAsFixed(3)} МВт·год'),
                        Text('Дохід: ${_money(result!.revenue1)} грн'),
                        Text('Штраф: ${_money(result!.penalty1)} грн'),
                        const Divider(height: 24),
                        Text(
                          'Після покращення прогнозу',
                          style: Theme.of(context).textTheme.titleMedium,
                        ),
                        const SizedBox(height: 8),
                        Text('Енергія без небалансів: ${result!.goodEnergy2.toStringAsFixed(3)} МВт·год'),
                        Text('Енергія з небалансами: ${result!.badEnergy2.toStringAsFixed(3)} МВт·год'),
                        Text('Дохід: ${_money(result!.revenue2)} грн'),
                        Text('Штраф: ${_money(result!.penalty2)} грн'),
                      ],
                    ),
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }

  Widget _numberField({
    required TextEditingController controller,
    required String label,
  }) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: TextFormField(
        controller: controller,
        keyboardType: const TextInputType.numberWithOptions(decimal: true),
        decoration: InputDecoration(
          labelText: label,
          border: const OutlineInputBorder(),
        ),
        validator: (value) {
          final number = _parsePositive(value ?? '');
          if (number == null) {
            return 'Введіть додатне число';
          }
          return null;
        },
      ),
    );
  }

  Widget _resultTile(String title, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            flex: 3,
            child: Text(title),
          ),
          const SizedBox(width: 12),
          Expanded(
            flex: 2,
            child: Text(
              value,
              textAlign: TextAlign.end,
              style: const TextStyle(fontWeight: FontWeight.bold),
            ),
          ),
        ],
      ),
    );
  }
}

class SolarCalculator {
  static CalculationResult calculate({
    required double pcMw,
    required double sigma1Mw,
    required double sigma2Mw,
    required double tariffPerKwh,
    required double tolerancePercent,
  }) {
    final tolerance = tolerancePercent / 100.0;
    final lowerBound = pcMw * (1 - tolerance);
    final upperBound = pcMw * (1 + tolerance);
    final dailyEnergyMwh = pcMw * 24.0;

    final share1 = _normalIntervalProbability(
      mean: pcMw,
      sigma: sigma1Mw,
      lower: lowerBound,
      upper: upperBound,
    );

    final share2 = _normalIntervalProbability(
      mean: pcMw,
      sigma: sigma2Mw,
      lower: lowerBound,
      upper: upperBound,
    );

    final goodEnergy1 = dailyEnergyMwh * share1;
    final badEnergy1 = dailyEnergyMwh * (1 - share1);
    final revenue1 = goodEnergy1 * 1000 * tariffPerKwh;
    final penalty1 = badEnergy1 * 1000 * tariffPerKwh;
    final netProfit1 = revenue1 - penalty1;

    final goodEnergy2 = dailyEnergyMwh * share2;
    final badEnergy2 = dailyEnergyMwh * (1 - share2);
    final revenue2 = goodEnergy2 * 1000 * tariffPerKwh;
    final penalty2 = badEnergy2 * 1000 * tariffPerKwh;
    final netProfit2 = revenue2 - penalty2;

    return CalculationResult(
      lowerBound: lowerBound,
      upperBound: upperBound,
      dailyEnergyMwh: dailyEnergyMwh,
      share1: share1,
      share2: share2,
      goodEnergy1: goodEnergy1,
      badEnergy1: badEnergy1,
      revenue1: revenue1,
      penalty1: penalty1,
      netProfit1: netProfit1,
      goodEnergy2: goodEnergy2,
      badEnergy2: badEnergy2,
      revenue2: revenue2,
      penalty2: penalty2,
      netProfit2: netProfit2,
      benefit: netProfit2 - netProfit1,
    );
  }

  static double _normalIntervalProbability({
    required double mean,
    required double sigma,
    required double lower,
    required double upper,
  }) {
    final zUpper = (upper - mean) / sigma;
    final zLower = (lower - mean) / sigma;
    return _normalCdf(zUpper) - _normalCdf(zLower);
  }

  static double _normalCdf(double z) {
    return 0.5 * (1 + _erf(z / 1.4142135623730951));
  }

  static double _erf(double x) {
    final sign = x < 0 ? -1.0 : 1.0;
    final ax = x.abs();

    const a1 = 0.254829592;
    const a2 = -0.284496736;
    const a3 = 1.421413741;
    const a4 = -1.453152027;
    const a5 = 1.061405429;
    const p = 0.3275911;

    final t = 1.0 / (1.0 + p * ax);
    final y = 1.0 -
        (((((a5 * t + a4) * t + a3) * t + a2) * t + a1) * t) *
            _exp(-ax * ax);

    return sign * y;
  }

  static double _exp(double x) {
    return math.exp(x);
  }
}

class CalculationResult {
  final double lowerBound;
  final double upperBound;
  final double dailyEnergyMwh;
  final double share1;
  final double share2;
  final double goodEnergy1;
  final double badEnergy1;
  final double revenue1;
  final double penalty1;
  final double netProfit1;
  final double goodEnergy2;
  final double badEnergy2;
  final double revenue2;
  final double penalty2;
  final double netProfit2;
  final double benefit;

  CalculationResult({
    required this.lowerBound,
    required this.upperBound,
    required this.dailyEnergyMwh,
    required this.share1,
    required this.share2,
    required this.goodEnergy1,
    required this.badEnergy1,
    required this.revenue1,
    required this.penalty1,
    required this.netProfit1,
    required this.goodEnergy2,
    required this.badEnergy2,
    required this.revenue2,
    required this.penalty2,
    required this.netProfit2,
    required this.benefit,
  });
}
