import 'package:diacritic/diacritic.dart';

String normalizeForSearch(String text) => removeDiacritics(
      text.toLowerCase().replaceAll('ß', 'ss').replaceAll('ð', 'd'),
    );
