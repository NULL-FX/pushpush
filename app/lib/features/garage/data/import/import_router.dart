import '../../domain/entities/garage_entities.dart';
import 'ac_json_parser.dart';
import 'acc_json_parser.dart';
import 'csv_parser.dart';
import 'lmu_xml_parser.dart';
import 'parser_support.dart';

/// 按扩展名 + 内容特征选择解析器。
class ImportRouter {
  ImportRouter({List<SessionFileParser>? parsers})
      : parsers = parsers ??
            const [
              CsvSessionParser(),
              AccJsonParser(),
              AcJsonParser(),
              LmuXmlParser(),
            ];

  final List<SessionFileParser> parsers;

  ImportPreview parse(
    String fileName,
    String content, {
    DateTime? modifiedAt,
    String? playerName,
    String? gameRoot,
  }) {
    for (final parser in parsers) {
      if (parser.supports(fileName, content)) {
        return parser.parse(
          content,
          fileName,
          modifiedAt: modifiedAt,
          playerName: playerName,
          gameRoot: gameRoot,
        );
      }
    }
    return ImportPreview(
      format: 'unknown',
      errors: [
        ImportIssue(code: 'IMPORT_PARSE', message: '无法识别文件格式：$fileName'),
      ],
    );
  }
}
