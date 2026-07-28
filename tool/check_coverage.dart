import 'dart:io';

void main(List<String> arguments) {
  if (arguments.length != 2) {
    stderr.writeln(
      'Usage: dart run tool/check_coverage.dart '
      '<lcov-file> <minimum-percent>',
    );
    exitCode = 64;
    return;
  }

  final minimum = double.tryParse(arguments[1]);
  if (minimum == null || minimum < 0 || minimum > 100) {
    stderr.writeln('Minimum coverage must be a number from 0 to 100.');
    exitCode = 64;
    return;
  }

  final report = File(arguments[0]);
  if (!report.existsSync()) {
    stderr.writeln('Coverage report not found: ${report.path}');
    exitCode = 66;
    return;
  }

  var linesFound = 0;
  var linesHit = 0;

  for (final line in report.readAsLinesSync()) {
    if (line.startsWith('LF:')) {
      linesFound += int.parse(line.substring(3));
    } else if (line.startsWith('LH:')) {
      linesHit += int.parse(line.substring(3));
    }
  }

  if (linesFound == 0) {
    stderr.writeln('Coverage report contains no executable lines.');
    exitCode = 65;
    return;
  }

  final coverage = linesHit * 100 / linesFound;
  stdout.writeln(
    'Line coverage: ${coverage.toStringAsFixed(2)}% '
    '($linesHit/$linesFound), required: ${minimum.toStringAsFixed(2)}%',
  );

  if (coverage < minimum) {
    stderr.writeln('Coverage is below the required threshold.');
    exitCode = 1;
  }
}
