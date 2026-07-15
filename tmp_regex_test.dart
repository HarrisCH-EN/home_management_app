void main() {
  final datePattern = RegExp(r'(20\d{2})\s*[./-年]\s*(\d{1,2})\s*[./-月]\s*(\d{1,2})\s*(?:日)?');
  final line = '有效期至2026-12-31';
  final match = datePattern.firstMatch(line);
  print(match?.group(0));
  print(line.contains('有效期至'));
}
