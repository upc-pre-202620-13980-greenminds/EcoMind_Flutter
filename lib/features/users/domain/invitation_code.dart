// Same format as the backend: 8 capital letters or digits, without 0, O, 1 and I
class InvitationCode {
  static final RegExp _format = RegExp(r'^[A-HJ-NP-Z2-9]{8}$');
  static const int _groupSize = 4;

  // The code is shown with a space ("K7MP 4QXZ"), so spaces and lower case are removed
  static String normalize(String input) {
    return input.replaceAll(RegExp(r'\s'), '').toUpperCase();
  }

  static bool isValid(String code) => _format.hasMatch(code);

  static String display(String code) {
    if (code.length <= _groupSize) {
      return code;
    }
    return '${code.substring(0, _groupSize)} ${code.substring(_groupSize)}';
  }
}
