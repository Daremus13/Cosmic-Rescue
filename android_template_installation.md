# Инструкция по установке Android Build Template

Для решения ошибки "Шаблон сборки Android не установлен в проекте" необходимо выполнить следующие шаги:

## 1. Скачивание официальных шаблонов Godot

1. Перейдите на официальный сайт Godot Engine: https://godotengine.org/download/
2. Скачайте "Export Templates" для вашей версии Godot (4.4.1)
3. Распакуйте скачанный архив

## 2. Копирование шаблонов в проект

В распакованном архиве найдите папку `templates/android_source` и скопируйте её содержимое в папку `android/build` вашего проекта.

Особенно важно скопировать файл `gradle/wrapper/gradle-wrapper.jar`, который является бинарным файлом и не может быть создан текстовым редактором.

## 3. Проверка структуры проекта

После копирования убедитесь, что в вашем проекте есть следующие файлы и папки:
- android/build/AndroidManifest.xml
- android/build/build.gradle
- android/build/gradle.properties
- android/build/project.properties
- android/build/gradlew
- android/build/gradle/wrapper/gradle-wrapper.properties
- android/build/gradle/wrapper/gradle-wrapper.jar
- android/build/res/values/strings.xml
- android/build/res/values/styles.xml
- android/build/src/com/godot/game/GodotApp.java

## 4. Настройка Debug Keystore

В окне экспорта на вкладке "Параметры" укажите путь к Debug Keystore:
- Для Windows: `C:/Users/ВашеИмяПользователя/.android/debug.keystore`
- Для macOS: `/Users/ВашеИмяПользователя/.android/debug.keystore`
- Для Linux: `/home/ВашеИмяПользователя/.android/debug.keystore`

Пользователь отладчика: `android`
Пароль отладчика: `android`

После выполнения этих шагов ошибка "Шаблон сборки Android не установлен в проекте" должна быть устранена, и вы сможете экспортировать APK.
