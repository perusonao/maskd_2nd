import 'dart:io';
import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:maskd_2nd/app/theme/app_theme.dart';

/// OpenType の cmap を読み、収録されているコードポイントを返す。
Set<int> _codepoints(String path) {
  final data = ByteData.sublistView(File(path).readAsBytesSync());
  int u16(int offset) => data.getUint16(offset);
  int u32(int offset) => data.getUint32(offset);

  var cmap = 0;
  for (var i = 0; i < u16(4); i++) {
    final record = 12 + i * 16;
    if (u32(record) == 0x636d6170) cmap = u32(record + 8); // 'cmap'
  }
  final result = <int>{};
  for (var i = 0; i < u16(cmap + 2); i++) {
    final table = cmap + u32(cmap + 4 + i * 8 + 4);
    final format = u16(table);
    if (format == 4) {
      final segments = u16(table + 6) ~/ 2;
      for (var s = 0; s < segments; s++) {
        final end = u16(table + 14 + s * 2);
        final start = u16(table + 16 + segments * 2 + s * 2);
        for (var c = start; c <= end && c != 0xFFFF; c++) {
          result.add(c);
        }
      }
    } else if (format == 12) {
      for (var g = 0; g < u32(table + 12); g++) {
        final group = table + 16 + g * 12;
        for (var c = u32(group); c <= u32(group + 4); c++) {
          result.add(c);
        }
      }
    }
  }
  return result;
}

void main() {
  test('同梱フォントはlib内の全ての非ASCII文字を収録している', () {
    final used = <int>{
      for (final file in Directory('lib').listSync(recursive: true))
        if (file is File && file.path.endsWith('.dart'))
          ...file.readAsStringSync().runes.where((rune) => rune > 0x7F),
    };
    for (final weight in ['Regular', 'Bold']) {
      final covered = _codepoints('assets/fonts/NotoSansJP-$weight-subset.otf');
      expect(
        String.fromCharCodes(used.difference(covered)),
        isEmpty,
        reason: '$weight に不足。python3 tool/subset_fonts.py を実行してください',
      );
    }
  });

  test('テーマは日本語の代替フォントに同梱フォントを指定する', () {
    final theme = AppTheme.light;
    for (final style in [
      theme.textTheme.bodyMedium,
      theme.textTheme.titleLarge,
      theme.textTheme.labelLarge,
      theme.snackBarTheme.contentTextStyle,
    ]) {
      expect(style?.fontFamilyFallback, AppTheme.japaneseFontFallback);
    }
  });
}
