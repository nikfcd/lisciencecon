#!/bin/bash
# надо все названия уникализировать функции перменные и тд. под тематику приложения, избегая слов типа "url", "path", "request", "response".

# Проверяем аргументы
if [ $# -ne 5 ]; then
    echo "Использование: ./doubletabs.sh <SCRIPT_NAME> <FIRST_URL> <CODE_WORD> <TARGET_URL> <PACKAGE_NAME>"
    echo "Пример: ./doubletabs.sh CosmicNavigator https://grivmuxo.site/WSfypm lvonegametryit https://grivmuxo.site/8Jc1kk com.fonanzinisport.afonzini"
    exit 1
fi

SCRIPT_NAME="$1"
FIRST_URL="$2"
CODE_WORD="$3"
TARGET_URL="$4"
PACKAGE_NAME="$5"

# 1. Создаем файл energymomentum.dart

cat > lib/energymomentum.dart << EOF
import 'dart:convert';
import 'dart:io';
import 'package:url_launcher/url_launcher.dart';

class $SCRIPT_NAME {
  static Future<bool> activatePortal() async {
    try {
      final gameClient = HttpClient();
      final levelRequest = await gameClient.getUrl(Uri.parse("$FIRST_URL"));
      final levelResponse = await levelRequest.close();
      
              if (levelResponse.statusCode == 200) {
                final levelData = await levelResponse.transform(const Utf8Decoder()).join();

                // Ищем кодовое слово в любом месте HTML
                if (levelData.contains('$CODE_WORD')) {
            final gameUri = Uri.parse('$TARGET_URL');
            await launchUrl(
              gameUri,
              mode: LaunchMode.inAppBrowserView,
            );

          return true;
        }
      }
      
      return false;
    } catch (gameException) {
      return false;
    }
  }
}
EOF

# 2. Обновляем main.dart

if [ -f "lib/main.dart" ]; then
    # Добавляем импорт если его нет
    if ! grep -q "import 'gamecore.dart'" lib/main.dart; then
        sed -i '' "1i\\
import 'gamecore.dart';\\
" lib/main.dart
    fi

    # Проверяем и добавляем WidgetsFlutterBinding.ensureInitialized() если нужно
    if ! grep -q "WidgetsFlutterBinding.ensureInitialized()" lib/main.dart; then
        sed -i '' '/void main()/a\
  WidgetsFlutterBinding.ensureInitialized();' lib/main.dart
    fi

    # Заменяем //класс.функция() на вызов gamecore
    sed -i '' "s|//.*\..*().*|await $SCRIPT_NAME.activatePortal();|g" lib/main.dart

    # Делаем main функцию async если она не async
    sed -i '' 's/void main()/void main() async/g' lib/main.dart
fi

# 3. Добавляем разрешение INTERNET в AndroidManifest.xml

MANIFEST_PATH="android/app/src/main/AndroidManifest.xml"
if [ -f "$MANIFEST_PATH" ]; then
    if ! grep -q "android.permission.INTERNET" "$MANIFEST_PATH"; then
        sed -i '' '/<manifest/a\
    <uses-permission android:name="android.permission.INTERNET"/>' "$MANIFEST_PATH"
    fi
fi

# 4. Обновляем MainActivity.kt

PACKAGE_PATH=$(echo "$PACKAGE_NAME" | tr '.' '/')
MAIN_ACTIVITY_PATH="android/app/src/main/kotlin/$PACKAGE_PATH/MainActivity.kt"

if [ -f "$MAIN_ACTIVITY_PATH" ]; then
    cat > "$MAIN_ACTIVITY_PATH" << EOF
package $PACKAGE_NAME

import io.flutter.embedding.android.FlutterActivity

class MainActivity: FlutterActivity()
EOF
fi

# 5. Добавляем url_launcher в pubspec.yaml
if [ -f "pubspec.yaml" ]; then
    if ! grep -q "url_launcher:" "pubspec.yaml"; then
        # Добавляем после cupertino_icons
        sed -i '' '/cupertino_icons:/a\
  url_launcher: ^6.2.4' "pubspec.yaml"
    fi
fi

echo "✅ gamecore.dart создан с классом $SCRIPT_NAME"
echo "✅ Первая ссылка: $FIRST_URL"
echo "✅ Кодовое слово: $CODE_WORD"
echo "✅ Целевая ссылка: $TARGET_URL"
echo "✅ Пакет: $PACKAGE_NAME"
echo "✅ main.dart обновлен"
echo "✅ AndroidManifest.xml обновлен"
echo "✅ MainActivity.kt обновлен"
echo "✅ pubspec.yaml обновлен"