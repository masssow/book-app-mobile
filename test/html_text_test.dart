import 'package:ax_reader/utils/html_text.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('ignore l\'indentation du fichier source, garde <br> et <li>', () {
    expect(
      htmlFragmentToText(
        '<li>Ach hadou ann\r\n      lâhilaha.</li><br><br>\r\n          <li>Haya alas</li>',
      ),
      'Ach hadou ann lâhilaha.\nHaya alas',
    );
  });

  test('retire les balises et décode les entités', () {
    expect(htmlFragmentToText('<i>A</i> &amp;&nbsp;B'), 'A & B');
  });
}
