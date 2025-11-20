import 'dart:io';
import 'package:path_provider/path_provider.dart';

/// Utility class for viewing and exporting logs
class LogViewer {
  /// Get log file path
  static Future<File?> getLogFile() async {
    try {
      final directory = await getApplicationDocumentsDirectory();
      final logFile = File('${directory.path}/logs/app.log');
      
      if (await logFile.exists()) {
        return logFile;
      }
      
      return null;
    } catch (e) {
      return null;
    }
  }
  
  /// Read all log entries
  static Future<List<String>> readLogs({int? maxLines}) async {
    final logFile = await getLogFile();
    
    if (logFile == null) {
      return [];
    }
    
    try {
      final content = await logFile.readAsString();
      final lines = content.split('\n').where((line) => line.isNotEmpty).toList();
      
      if (maxLines != null && lines.length > maxLines) {
        return lines.sublist(lines.length - maxLines);
      }
      
      return lines;
    } catch (e) {
      return [];
    }
  }
  
  /// Read recent log entries
  static Future<List<String>> readRecentLogs({int lines = 100}) async {
    return readLogs(maxLines: lines);
  }
  
  /// Get log file size
  static Future<int> getLogFileSize() async {
    final logFile = await getLogFile();
    
    if (logFile == null) {
      return 0;
    }
    
    try {
      return await logFile.length();
    } catch (e) {
      return 0;
    }
  }
  
  /// Clear log file
  static Future<bool> clearLogs() async {
    final logFile = await getLogFile();
    
    if (logFile == null) {
      return false;
    }
    
    try {
      await logFile.writeAsString('');
      return true;
    } catch (e) {
      return false;
    }
  }
  
  /// Export logs (returns file path for sharing)
  static Future<String?> getLogFilePath() async {
    final logFile = await getLogFile();
    
    if (logFile == null || !await logFile.exists()) {
      return null;
    }
    
    return logFile.path;
  }
  
  /// Get log directory path
  static Future<String?> getLogDirectoryPath() async {
    try {
      final directory = await getApplicationDocumentsDirectory();
      return '${directory.path}/logs';
    } catch (e) {
      return null;
    }
  }
}

