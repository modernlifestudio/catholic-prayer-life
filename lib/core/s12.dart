import 'strings_v12.dart';
import 'ui_copy.dart';

/// Strings added in 1.2.0, in every language the app offers.
class S12 {
  const S12._();

  static String t(String key, [List<Object> args = const <Object>[]]) {
    String s = v12Strings[UiCopy.code]?[key] ?? v12Strings['en']![key] ?? key;
    for (int i = 0; i < args.length; i++) {
      s = s.replaceAll('{$i}', '${args[i]}');
    }
    return s;
  }
}
