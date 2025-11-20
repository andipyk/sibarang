import 'dart:io';
import 'dart:async';
import 'package:flutter/foundation.dart';
import 'package:path_provider/path_provider.dart';
import 'package:intl/intl.dart';

/// Log levels for the logger
enum LogLevel {
  debug,
  info,
  warning,
  error,
}

/// Logger class for application-wide logging.
/// 
/// Supports multiple log levels (debug, info, warning, error) and
/// can write logs to both console (development) and file (production).
/// 
/// Usage:
/// ```dart
/// logger.info('User logged in', tag: 'AUTH');
/// logger.error('Failed to save data', tag: 'DATABASE', stackTrace: stackTrace);
/// ```
class AppLogger {
  static AppLogger? _instance;
  static AppLogger get instance {
    _instance ??= AppLogger._();
    return _instance!;
  }

  AppLogger._();

  /// Current log level (only logs at or above this level)
  LogLevel _logLevel = LogLevel.debug;
  
  /// Maximum log file size in bytes (10MB)
  static const int maxLogFileSize = 10 * 1024 * 1024;
  
  /// Maximum number of log files to keep
  static const int maxLogFiles = 5;
  
  /// Log file path
  File? _logFile;
  
  /// Log file stream controller
  final _logController = StreamController<String>.broadcast();
  
  /// Initialize logger
  Future<void> initialize({LogLevel? logLevel, bool enableFileLogging = true}) async {
    _logLevel = logLevel ?? (kDebugMode ? LogLevel.debug : LogLevel.info);
    
    if (enableFileLogging) {
      await _setupLogFile();
    }
  }
  
  /// Setup log file
  Future<void> _setupLogFile() async {
    try {
      final directory = await getApplicationDocumentsDirectory();
      final logsDir = Directory('${directory.path}/logs');
      
      if (!await logsDir.exists()) {
        await logsDir.create(recursive: true);
      }
      
      _logFile = File('${logsDir.path}/app.log');
      
      // Rotate log file if it's too large
      if (await _logFile!.exists()) {
        final fileSize = await _logFile!.length();
        if (fileSize > maxLogFileSize) {
          await _rotateLogFile();
        }
      }
    } catch (e) {
      // If file logging fails, continue with console logging only
      debug('Failed to setup log file: $e');
    }
  }
  
  /// Rotate log files
  Future<void> _rotateLogFile() async {
    try {
      final directory = await getApplicationDocumentsDirectory();
      final logsDir = Directory('${directory.path}/logs');
      
      // Move existing log files
      for (int i = maxLogFiles - 1; i >= 1; i--) {
        final oldFile = File('${logsDir.path}/app.log.$i');
        final newFile = File('${logsDir.path}/app.log.${i + 1}');
        
        if (await oldFile.exists()) {
          if (i + 1 >= maxLogFiles) {
            await oldFile.delete();
          } else {
            await oldFile.rename(newFile.path);
          }
        }
      }
      
      // Move current log to .1
      if (await _logFile!.exists()) {
        final rotatedFile = File('${logsDir.path}/app.log.1');
        await _logFile!.rename(rotatedFile.path);
      }
    } catch (e) {
      debug('Failed to rotate log file: $e');
    }
  }
  
  /// Write log to file
  Future<void> _writeToFile(String logEntry) async {
    if (_logFile == null) return;
    
    try {
      await _logFile!.writeAsString(
        '$logEntry\n',
        mode: FileMode.append,
        flush: true,
      );
    } catch (e) {
      // Silently fail if file writing fails
    }
  }
  
  /// Format log entry
  String _formatLog(LogLevel level, String tag, String message, [StackTrace? stackTrace]) {
    final timestamp = DateFormat('yyyy-MM-dd HH:mm:ss.SSS').format(DateTime.now());
    final levelStr = level.name.toUpperCase().padRight(7);
    final logEntry = '[$levelStr] [$timestamp] [$tag] $message';
    
    if (stackTrace != null && level == LogLevel.error) {
      return '$logEntry\n$stackTrace';
    }
    
    return logEntry;
  }
  
  /// Log message
  void _log(LogLevel level, String tag, String message, [StackTrace? stackTrace]) {
    // Check if we should log this level
    if (level.index < _logLevel.index) {
      return;
    }
    
    final logEntry = _formatLog(level, tag, message, stackTrace);
    
    // Console output (always in debug mode)
    if (kDebugMode) {
      print(logEntry);
    }
    
    // File output (for info, warning, error)
    if (level != LogLevel.debug) {
      _writeToFile(logEntry);
    }
    
    // Stream output for listeners
    _logController.add(logEntry);
  }
  
  /// Log debug message
  void debug(String message, {String tag = 'DEBUG'}) {
    _log(LogLevel.debug, tag, message);
  }
  
  /// Log info message
  void info(String message, {String tag = 'INFO'}) {
    _log(LogLevel.info, tag, message);
  }
  
  /// Log warning message
  void warning(String message, {String tag = 'WARNING'}) {
    _log(LogLevel.warning, tag, message);
  }
  
  /// Log error message
  void error(String message, {String tag = 'ERROR', StackTrace? stackTrace}) {
    _log(LogLevel.error, tag, message, stackTrace);
  }
  
  /// Log exception
  void logException(dynamic exception, StackTrace? stackTrace, {String tag = 'EXCEPTION'}) {
    final message = exception.toString();
    error(message, tag: tag, stackTrace: stackTrace);
  }
  
  /// Get log stream
  Stream<String> get logStream => _logController.stream;
  
  /// Dispose logger
  void dispose() {
    _logController.close();
  }
}

/// Global logger instance
final logger = AppLogger.instance;

