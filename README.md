# OroCranium

[English](#english)

## Русский

OroCranium — офлайн-атлас головы и шеи для студентов стоматологии. Можно
вращать 3D-модель, скрывать или делать прозрачными слои тканей, искать структуры
по русскому, латинскому и английскому названиям. Стоматологические виды охватывают
ВНЧС, зубы с нумерацией FDI, тройничный и лицевой нервы, околоушную железу и
лимфоотток. В приложении есть отдельный атлас зубов и тесты на распознавание
структур. Русская номенклатура предварительная.

### Запуск на Windows

Скачайте и распакуйте архив из [Releases](https://github.com/Lightko/OroCranium/releases).
Запустите `OroCranium.exe`. Файл `OroCranium.pck` должен находиться рядом.
Управление и режимы описаны в [руководстве](docs/USER_GUIDE_RU.txt).

### Исходники и сборка

Откройте `app/project.godot` в Godot 3.6.1, дождитесь импорта моделей и нажмите F5.
Для автономной сборки Windows x64 установите Python 3.11 или новее и выполните
`python tools/setup_runtime.py`, затем `python tools/build_windows.py`.
Архив появится в `build/`.

## English

OroCranium is an offline 3D head and neck atlas for dental students.
Rotate the model, hide tissue layers or adjust their opacity, and find
structures by Russian, Latin, or English name. Dental views cover the TMJ,
FDI-numbered teeth, trigeminal and facial nerves, parotid gland, and lymphatic
drainage. The app includes a separate tooth atlas and structure identification
quizzes. The Russian labels are provisional.

### Run on Windows

Download and extract the archive from [Releases](https://github.com/Lightko/OroCranium/releases).
Run `OroCranium.exe` with `OroCranium.pck` in the same directory.
Drag with the left mouse button to rotate, drag with the right or middle button
to pan, and scroll to zoom. Press R to reset, H to hide, I to isolate, X to
toggle X-ray view, F to focus, or Esc to clear selection.

### Source and build

Open `app/project.godot` in Godot 3.6.1, wait for asset import, then press F5.
For a portable Windows x64 build, install Python 3.11 or later, run
`python tools/setup_runtime.py`, then run `python tools/build_windows.py`.
The archive appears in `build/`.

## Attribution / Источники

Application by [Lightko](https://github.com/Lightko). The atlas adapts Z-Anatomy
and BodyParts3D anatomy and uses tooth and lymphatic models from the University
of Dundee. The Dundee lymphatic vessel meshes retain their CC BY-NC-SA 4.0
terms. Details, source links and licence notices are in
[LICENSES](LICENSES/) and [the model provenance record](docs/SOURCES_AND_LICENSES.md).

The public build contains 882 selectable structures. Three spinal cord meshes
with unspecified upstream terms are excluded. / В публичной сборке 882
выбираемые структуры. Три модели спинного мозга с неуказанными условиями
распространения исключены.
