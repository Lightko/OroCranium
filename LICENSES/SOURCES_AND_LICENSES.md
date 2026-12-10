# Источники, загрузка и авторство

Проверено 22 октября 2026 года. Документы источников — данные о происхождении
и условиях использования; инструкции по установке из upstream README автоматически не выполнялись.

## Скачанная основа: Z-Anatomy

- Репозиторий PC-версии: https://github.com/LluisV/Z-Anatomy/tree/PC-Version
- FBX: https://github.com/LluisV/Z-Anatomy/tree/PC-Version/Resources/Models/FBX
- Закреплённая версия дерева: `6c7f9016bd5899ac8edafd31b9900c151df42ed6`.
- Оригинальный проект моделей: https://github.com/Z-Anatomy/Models-of-human-anatomy

Скачано 9 FBX, общий объём файлов моделей 232 547 436 байт.
Вместе с четырьмя README/лицензионными документами: 232 570 705 байт.
Дополнительно локально сохранены upstream-tree.json и download-manifest.json.
Позже скачаны две таблицы переводов из той же закреплённой версии; обе проверены
по Git blob SHA-1, отдельный манифест — translation-manifest.json. Латинские
подписи прототипа взяты из таблицы PC-версии; русские составлены как черновые.

Подготовка региональной версии: отобраны структуры, удалены служебные маркеры,
геометрия обрезана на нижней/боковых границах, триангулирована; крупные кости,
мышцы и органы выборочно упрощены. Названия объектов заменены стабильными ID,
сопоставление с исходными именами сохранено в catalog.json. Добавлены материалы
систем и русские подписи. Отчёт — docs/preparation-report.json.

| Файл | Содержание по названию источника | Размер, байт |
|---|---|---:|
| SkeletalSystem100.fbx | Скелет, зубы, костные ориентиры | 41 339 660 |
| MuscularSystem100.fbx | Мышцы и часть фасций | 37 343 180 |
| NervousSystem100.fbx | Нервная система | 53 887 724 |
| CardioVascular41.fbx | Сердечно-сосудистая система | 64 889 388 |
| Joints100.fbx | Суставы и связки | 9 804 796 |
| VisceralSystem100.fbx | Внутренние органы | 18 401 708 |
| LymphoidOrgans100.fbx | Лимфоидные органы | 2 130 876 |
| Regions of human body100.fbx | Области тела | 4 433 260 |
| References100.fbx | Вспомогательные ориентиры | 316 844 |

Каждый скачанный файл проверен по размеру и Git blob SHA-1 из upstream-дерева;
локально также рассчитан SHA-256. Это проверка целостности, не медицинская валидация.
Исходники сохранены без изменения, никаких программ из них не запускалось.

## Условия и атрибуция

Upstream указывает CC BY-SA 4.0 для Z-Anatomy. В поставке сохранить исходные
LICENSE и Resources/Models/License.txt, указать авторов и сделанные изменения;
изменённые модельные материалы распространять с соблюдением ShareAlike.
Новые собственные исходники приложения учитывать отдельно от лицензий геометрии;
при использовании кода upstream учитывать его лицензию отдельно.

Строки атрибуции, приведённые в скачанном источнике:

- BodyParts3D — The Database Center for Life Science — CC-BY-SA 2.1 Japan.
- Z-Anatomy — The open source atlas of anatomy — CC-BY-SA 4.0.

Среди авторов upstream перечислены Kousaku Okubo, Gauthier Kervyn,
Marcin Zielinski, Lluis Vinent и другие участники; полный исходный README сохранён.

**Важная деталь комплекта:** upstream отдельно перечисляет включённые/адаптированные
сторонние материалы с иными условиями:

- Brainder и White matter — University of Washington.
- Cranial Nerves and Foramina — University of Dundee, CAHID — CC BY 4.0.
- Anatomy of the Inner Ear — University of Dundee School of Medicine — CC BY-NC-SA 4.0.
- Kidney — lissiecowley — CC BY-NC 4.0.

Не следует объявлять весь комплект без исключений однородным CC BY-SA.
Перед передачей выбранной головы/шеи сопоставить включённые объекты и их источники.
Внутреннее ухо может оказаться внутри нужной области; почки должны уйти при отборе региона.
Условия NC нельзя игнорировать при возможном коммерческом распространении.
Происхождение UW-объектов и точные условия также уточнить, если эти объекты сохраняются.

В публичном каталоге исключены передний и задний рога и белое вещество
спинного мозга. В исходном FBX эти три объекта помечены материалами
`Brain-Inner` или `White matter`. Сопоставление сделано по исходным именам
объектов и идентификаторам каталога. Условия этих материалов обсуждаются в
[Z-Anatomy #10](https://github.com/Z-Anatomy/Models-of-human-anatomy/issues/10).
The public build omits these three spinal cord meshes pending clarification
of their upstream terms.

Первичные страницы:

- https://github.com/LluisV/Z-Anatomy/blob/PC-Version/Resources/Models/License.txt
- https://github.com/Z-Anatomy/Models-of-human-anatomy/blob/master/Readme.md

## Альтернативы

**BodyParts3D напрямую.** Отдельные OBJ, таблицы ID и названий; есть сильно
упрощённые архивы. Подходит как запасной источник и для сравнения, но качество
мелких деталей после 99% сокращения полигонов нужно проверять. На официальной
странице лицензии, обновлённой 27.02.2025, указана CC BY 4.0. Это не отменяет
условий доработок Z-Anatomy и его сторонних компонентов.

- https://dbarchive.biosciencedbc.jp/en/bodyparts3d/download.html
- https://dbarchive.biosciencedbc.jp/en/bodyparts3d/lic.html

**SPL / Open Anatomy, Head and Neck Atlas.** Другой источник головы/шеи,
полученный из КТ. Резерв для сопоставления и недостающих структур. Сначала проверить
перечень объектов, детализацию и условия конкретной загрузки. Пока не скачан.

- https://nac.spl.harvard.edu/downloads
- https://www.openanatomy.org/

**Коммерческие атласы и случайные модели с маркетплейсов.** Возможность смотреть
модель на сайте не означает разрешения скачивать геометрию и включать её в EXE.
Для каждого дополнительного ассета проверять право на модификацию и перераспространение.


## University of Dundee — lymphatic vessels

"Lymphatics of head and neck" (https://sketchfab.com/3d-models/lymphatics-of-head-and-neck-5abcaca1574248c0860ae1d81b06998d)
by University of Dundee, School of Dentistry (https://sketchfab.com/DundeeDental), licensed under
CC BY-NC-SA 4.0 (http://creativecommons.org/licenses/by-nc-sa/4.0/).
Changes: only the lymphatic vessel meshes are used; scaled and aligned to the Z-Anatomy skull by
similarity ICP (tools/register_dundee.py); node spheres removed; meshes simplified; clipped to the bust.
These adapted meshes are distributed under the same licence (non-commercial, share alike).


## University of Dundee — tooth atlas (29 specimens)

Individual permanent and primary teeth, the permanent dentition and the maxilla with palatine bones
by University of Dundee, School of Dentistry (https://sketchfab.com/DundeeDental), each licensed
under CC BY 4.0 (http://creativecommons.org/licenses/by/4.0/). The list with links is in
docs/DUNDEE_MODELS.md. Changes: texture colours baked into vertex colours, objects joined, centred
and scaled to a common height, heavy meshes simplified (tools/prepare_specimens.py).
Russian titles and descriptions are a draft by the application author.
