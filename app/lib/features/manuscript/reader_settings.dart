import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:novelist_app/core/preferences.dart';

enum ReadingWidth {
  narrow(560),
  medium(720),
  wide(920);

  const ReadingWidth(this.maxWidth);
  final double maxWidth;
}

/// How prose is shown for reading, kept on this device.
class ReaderSettings {
  const ReaderSettings({this.fontSize = 18, this.width = ReadingWidth.medium});

  static const minSize = 14.0;
  static const maxSize = 32.0;

  final double fontSize;
  final ReadingWidth width;

  ReaderSettings copyWith({double? fontSize, ReadingWidth? width}) =>
      ReaderSettings(
        fontSize: (fontSize ?? this.fontSize).clamp(minSize, maxSize),
        width: width ?? this.width,
      );
}

const _sizeKey = 'reader.size';
const _widthKey = 'reader.width';

class ReaderSettingsNotifier extends Notifier<ReaderSettings> {
  @override
  ReaderSettings build() {
    final prefs = ref.read(sharedPreferencesProvider);
    final size = prefs.getDouble(_sizeKey);
    final width = ReadingWidth.values.asNameMap()[prefs.getString(_widthKey)];
    return ReaderSettings().copyWith(
      fontSize: size != null && size.isFinite ? size : null,
      width: width,
    );
  }

  Future<void> setFontSize(double size) async {
    state = state.copyWith(fontSize: size);
    await ref
        .read(sharedPreferencesProvider)
        .setDouble(_sizeKey, state.fontSize);
  }

  Future<void> setWidth(ReadingWidth width) async {
    state = state.copyWith(width: width);
    await ref.read(sharedPreferencesProvider).setString(_widthKey, width.name);
  }
}

final readerSettingsProvider =
    NotifierProvider<ReaderSettingsNotifier, ReaderSettings>(
      ReaderSettingsNotifier.new,
    );
