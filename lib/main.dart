import 'package:flutter/material.dart';
import 'package:number_to_words_english/number_to_words_english.dart';

void main() => runApp(MyApp());

class MyApp extends StatefulWidget {
  @override
  MyAppState createState() => MyAppState();
}

class MyAppState extends State<MyApp> {
  final TextEditingController _controller = TextEditingController();
  String _result = "";
  bool _isArabic = false;

  int _totalMillimesFromInput(String text) {
    if (text == null) return -1;
    text = text.trim();
    if (text.isEmpty) return -1;

    text = text.replaceAll(',', '.');

    text = text.replaceAll(' ', '');

    if (text.startsWith('-')) return -1;

    final parts = text.split('.');
    int intPart = 0;
    int fracPart = 0;

    // integer part
    try {
      intPart = int.parse(parts[0]);
    } catch (e) {
      return -1;
    }

    // fractional -> millimes (3 decimal places)
    if (parts.length > 1) {
      String frac = parts[1];
      // truncate or pad to 3 digits (millimes)
      if (frac.length > 3) frac = frac.substring(0, 3);
      if (frac.length < 3) frac = frac.padRight(3, '0');
      try {
        fracPart = int.parse(frac);
      } catch (e) {
        return -1;
      }
    } else {
      fracPart = 0;
    }

    return intPart * 1000 + fracPart;
  }

  // ---------- English conversion ----------
  String _convertToEnglishText(String input) {
    final totalMillimes = _totalMillimesFromInput(input);
    if (totalMillimes < 0) return "Invalid number";

    final dinars = totalMillimes ~/ 1000;
    final millimes = totalMillimes % 1000;

    String parts = "";

    if (dinars > 0) {
      String dinarsWords = NumberToWordsEnglish.convert(dinars);
      parts = "$dinarsWords ${dinars == 1 ? 'dinar' : 'dinars'}";
    }

    if (millimes > 0) {
      String millimesWords = NumberToWordsEnglish.convert(millimes);
      final millimePart =
          "$millimesWords ${millimes == 1 ? 'millime' : 'millimes'}";
      if (parts.isNotEmpty) {
        parts = "$parts and $millimePart";
      } else {
        parts = millimePart;
      }
    }

    if (parts.isEmpty) return "zero dinars";

    return parts;
  }

  // ---------- Arabic conversion ----------
  // simple mappings
  static const Map<int, String> _units = {
    0: 'صفر',
    1: 'واحد',
    2: 'اثنان',
    3: 'ثلاثة',
    4: 'أربعة',
    5: 'خمسة',
    6: 'ستة',
    7: 'سبعة',
    8: 'ثمانية',
    9: 'تسعة',
    10: 'عشرة',
    11: 'أحد عشر',
    12: 'اثنا عشر',
    13: 'ثلاثة عشر',
    14: 'أربعة عشر',
    15: 'خمسة عشر',
    16: 'ستة عشر',
    17: 'سبعة عشر',
    18: 'ثمانية عشر',
    19: 'تسعة عشر',
  };

  static const Map<int, String> _tens = {
    20: 'عشرون',
    30: 'ثلاثون',
    40: 'أربعون',
    50: 'خمسون',
    60: 'ستون',
    70: 'سبعون',
    80: 'ثمانون',
    90: 'تسعون',
  };

  static const Map<int, String> _hundreds = {
    100: 'مائة',
    200: 'مائتان',
    300: 'ثلاثمائة',
    400: 'أربعمائة',
    500: 'خمسمائة',
    600: 'ستمائة',
    700: 'سبعمائة',
    800: 'ثمانمائة',
    900: 'تسعمائة',
  };

  String _arabicHundreds(int n) {
    if (n == 0) return '';
    if (n < 20) return _units[n]!;
    if (n < 100) {
      int tens = (n ~/ 10) * 10;
      int unit = n % 10;
      if (unit == 0) return _tens[tens]!;
      return '${_units[unit]} و ${_tens[tens]}';
    }
    // 100..999
    int h = (n ~/ 100) * 100;
    int rem = n % 100;
    String s = _hundreds[h] ?? '';
    if (rem > 0) {
      final remWords = _arabicHundreds(rem);
      if (remWords.isNotEmpty) s = '$s و $remWords';
    }
    return s;
  }

  String _arabicNumberToWords(int n) {
    if (n == 0) return _units[0]!;
    final parts = <String>[];

    int millions = n ~/ 1000000;
    n = n % 1000000;
    int thousands = n ~/ 1000;
    int remainder = n % 1000;

    if (millions > 0) {
      if (millions == 1)
        parts.add('مليون');
      else if (millions == 2)
        parts.add('مليونان');
      else
        parts.add('${_arabicHundreds(millions)} مليون');
    }

    if (thousands > 0) {
      if (thousands == 1)
        parts.add('ألف');
      else if (thousands == 2)
        parts.add('ألفان');
      else
        parts.add('${_arabicHundreds(thousands)} ألف');
    }

    if (remainder > 0) {
      parts.add(_arabicHundreds(remainder));
    }

    // join with Arabic conjunction "و"
    return parts.join(' و ');
  }

  String _convertToArabicText(String input) {
    final totalMillimes = _totalMillimesFromInput(input);
    if (totalMillimes < 0) return "رقم غير صالح";

    final dinars = totalMillimes ~/ 1000;
    final millimes = totalMillimes % 1000;

    final parts = <String>[];
    if (dinars > 0) {
      final dWords = _arabicNumberToWords(dinars);
      parts.add('$dWords دينار');
    }

    if (millimes > 0) {
      final mWords = _arabicNumberToWords(millimes);
      parts.add('$mWords مليم');
    }

    if (parts.isEmpty) return 'صفر دينار';

    return parts.join(' و ');
  }

  // ---------- UI handlers ----------
  void _onConvertEnglish() {
    setState(() {
      _result = _convertToEnglishText(_controller.text);
      _isArabic = false;
    });
  }

  void _onConvertArabic() {
    setState(() {
      _result = _convertToArabicText(_controller.text);
      _isArabic = true;
    });
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Numbers to words',
      debugShowCheckedModeBanner: false,
      home: Scaffold(
        appBar: AppBar(
          backgroundColor: Colors.blue,
          title: Text('Number to words', style: TextStyle(color: Colors.white)),
        ),
        body: SingleChildScrollView(
          child: Center(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                children: [
                  // Workshop banner
                  Container(
                    padding: EdgeInsets.symmetric(vertical: 8, horizontal: 20),
                    decoration: BoxDecoration(
                      color: Colors.purple.shade100,
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Text("Workshop 2",
                        style: TextStyle(
                            fontSize: 22,
                            fontWeight: FontWeight.bold,
                            color: Colors.purple.shade700)),
                  ),
                  SizedBox(height: 16),

                  // Input field
                  TextField(
                    controller: _controller,
                    keyboardType:
                        const TextInputType.numberWithOptions(decimal: true),
                    decoration: InputDecoration(
                      hintText: "450.982",
                      enabledBorder: OutlineInputBorder(
                        borderSide: BorderSide(color: Colors.green),
                        borderRadius: BorderRadius.circular(6),
                      ),
                      focusedBorder: OutlineInputBorder(
                        borderSide: BorderSide(color: Colors.blue),
                        borderRadius: BorderRadius.circular(6),
                      ),
                    ),
                  ),
                  SizedBox(height: 12),

                  // Show computed numeric display (for debugging/visual feedback)
                  Builder(builder: (context) {
                    final total = _totalMillimesFromInput(_controller.text);
                    if (total < 0) {
                      return Text("Enter a valid number",
                          style: TextStyle(color: Colors.red));
                    } else {
                      final dinars = total ~/ 1000;
                      final millimes = total % 1000;
                      return Column(
                        children: [
                          Text("$dinars.${millimes.toString().padLeft(3, '0')}",
                              style: TextStyle(
                                  fontSize: 20, fontWeight: FontWeight.bold)),
                          SizedBox(height: 8),
                        ],
                      );
                    }
                  }),

                  SizedBox(height: 8),

                  // Buttons
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      ElevatedButton(
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.yellow,
                          foregroundColor: Colors.black,
                        ),
                        onPressed: _onConvertArabic,
                        child: Text("Convert to arabic"),
                      ),
                      SizedBox(width: 12),
                      ElevatedButton(
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.purple,
                          foregroundColor: Colors.white,
                        ),
                        onPressed: _onConvertEnglish,
                        child: Text("Convert to english"),
                      ),
                    ],
                  ),

                  SizedBox(height: 24),

                  // Result card
                  if (_result.isNotEmpty)
                    Container(
                      width: double.infinity,
                      padding: EdgeInsets.all(14),
                      decoration: BoxDecoration(
                        color: Colors.grey.shade100,
                        borderRadius: BorderRadius.circular(12),
                        boxShadow: [
                          BoxShadow(
                              color: Colors.black26,
                              blurRadius: 4,
                              offset: Offset(2, 2))
                        ],
                      ),
                      child: Directionality(
                        textDirection:
                            _isArabic ? TextDirection.rtl : TextDirection.ltr,
                        child: Text(
                          _result,
                          textAlign: TextAlign.center,
                          style: TextStyle(
                              fontSize: 18,
                              color: _isArabic
                                  ? Colors.blue.shade900
                                  : Colors.black87,
                              fontWeight: FontWeight.w500,
                              height: 1.6),
                        ),
                      ),
                    ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
