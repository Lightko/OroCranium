"""Editable Russian label draft. Latin equivalents come from the upstream table."""
from pathlib import Path
import json
ROOT = Path(__file__).resolve().parents[1]
TEXT = '''
Frontal bone|Лобная кость
Parietal bone|Теменная кость
Temporal bone|Височная кость
Occipital bone|Затылочная кость
Sphenoid bone|Клиновидная кость
Ethmoid bone|Решётчатая кость
Mandible|Нижняя челюсть
Maxilla|Верхняя челюсть
Zygomatic bone|Скуловая кость
Nasal bone|Носовая кость
Lacrimal bone|Слёзная кость
Palatine bone|Нёбная кость
Vomer|Сошник
Inferior nasal concha bone|Нижняя носовая раковина
Hyoid bone|Подъязычная кость
Atlas (C1)|Атлант (C1)
Axis (C2)|Осевой позвонок (C2)
Clavicle|Ключица
Scapula|Лопатка
Humerus|Плечевая кость
First rib|Первое ребро
Costal cartilage of first rib|Хрящ первого ребра
Manubrium of sternum|Рукоятка грудины
Thyroid cartilage|Щитовидный хрящ
Cricoid cartilage|Перстневидный хрящ
Arytenoid cartilage|Черпаловидный хрящ
Corniculate cartilage|Рожковидный хрящ
Nasal septal cartilage|Хрящ перегородки носа
Major alar cartilage|Большой хрящ крыла носа
Lateral process of nasal septal cartilage|Латеральный отросток хряща перегородки носа
Anterior cells of ethmoid bone|Передние решётчатые ячейки
Middle cells of ethmoid bone|Средние решётчатые ячейки
Posterior cells of ethmoid bone|Задние решётчатые ячейки
Sinus of frontal bone|Лобная пазуха
Sinus of sphenoid bone|Клиновидная пазуха
Superficial part of masseter|Поверхностная часть жевательной мышцы
Deep part of masseter|Глубокая часть жевательной мышцы
Temporalis muscle|Височная мышца
Medial pterygoid muscle|Медиальная крыловидная мышца
Inferior head of lateral pterygoid muscle|Нижняя головка латеральной крыловидной мышцы
Superior head of lateral pterygoid muscle|Верхняя головка латеральной крыловидной мышцы
Bucinator|Щёчная мышца
Orbicularis oris muscle|Круговая мышца рта
Orbital part of orbicularis oculi|Глазничная часть круговой мышцы глаза
Palpebral part of orbicularis oculi|Вековая часть круговой мышцы глаза
Zygomaticus major muscle|Большая скуловая мышца
Zygomaticus minor muscle|Малая скуловая мышца
Risorius muscle|Мышца смеха
Mentalis muscle|Подбородочная мышца
Depressor anguli oris|Мышца, опускающая угол рта
Depressor labii inferioris|Мышца, опускающая нижнюю губу
Levator anguli oris|Мышца, поднимающая угол рта
Levator labii superioris|Мышца, поднимающая верхнюю губу
Levator nasolabialis|Мышца, поднимающая верхнюю губу и крыло носа
Nasalis muscle|Носовая мышца
Depressor septi nasi|Мышца, опускающая перегородку носа
Procerus muscle|Мышца гордецов
Corrugator supercilii|Мышца, сморщивающая бровь
Frontalis muscle|Лобное брюшко надчерепной мышцы
Occipitalis muscle|Затылочное брюшко надчерепной мышцы
Temporoparietalis muscle|Височно-теменная мышца
Platysma|Подкожная мышца шеи
Sternocleidomastoid muscle|Грудино-ключично-сосцевидная мышца
Anterior belly of digastric muscle|Переднее брюшко двубрюшной мышцы
Posterior belly of digastric muscle|Заднее брюшко двубрюшной мышцы
Intermediate tendon of digastric muscle|Промежуточное сухожилие двубрюшной мышцы
Stylohyoid muscle|Шилоподъязычная мышца
Mylohyoid muscle|Челюстно-подъязычная мышца
Geniohyoid muscle|Подбородочно-подъязычная мышца
Genioglossus muscle|Подбородочно-язычная мышца
Hyoglossus muscle|Подъязычно-язычная мышца
Styloglossus muscle|Шилоязычная мышца
Sternohyoid muscle|Грудино-подъязычная мышца
Sternothyroid muscle|Грудино-щитовидная мышца
Thyrohyoid muscle|Щитоподъязычная мышца
Omohyoid muscle|Лопаточно-подъязычная мышца
Scalenus anterior muscle|Передняя лестничная мышца
Scalenus medius muscle|Средняя лестничная мышца
Scalenus posterior muscle|Задняя лестничная мышца
Longus capitis muscle|Длинная мышца головы
Longus colli muscle|Длинная мышца шеи
Splenius capitis muscle|Ременная мышца головы
Splenius colli muscle|Ременная мышца шеи
Semispinalis colli muscle|Полуостистая мышца шеи
Multifidus colli muscle|Многораздельные мышцы шеи
Longissimus capitis muscle|Длиннейшая мышца головы
Longissimus colli muscle|Длиннейшая мышца шеи
Spinalis capitis muscle|Остистая мышца головы
Spinalis colli muscle|Остистая мышца шеи
Iliocostalis colli muscle|Подвздошно-рёберная мышца шеи
Interspinales colli muscles|Межостистые мышцы шеи
Rotatores|Мышцы-вращатели
Rectus anterior capitis muscle|Передняя прямая мышца головы
Rectus lateralis capitis muscle|Латеральная прямая мышца головы
Rectus posterior major capitis muscle|Большая задняя прямая мышца головы
Rectus posterior minor capitis muscle|Малая задняя прямая мышца головы
Obliquus inferior capitis muscle|Нижняя косая мышца головы
Obliquus superior capitis muscle|Верхняя косая мышца головы
Descending part of trapezius muscle|Нисходящая часть трапециевидной мышцы
Transverse part of trapezius muscle|Поперечная часть трапециевидной мышцы
Levator scapulae|Мышца, поднимающая лопатку
Acromial part of deltoid muscle|Акромиальная часть дельтовидной мышцы
Clavicular part of deltoid muscle|Ключичная часть дельтовидной мышцы
Scapular spinal part of deltoid muscle|Остистая часть дельтовидной мышцы
Clavicular head of pectoralis major muscle|Ключичная головка большой грудной мышцы
Sternocostal head of pectoralis major muscle|Грудино-рёберная головка большой грудной мышцы
Pectoralis minor muscle|Малая грудная мышца
Subclavius muscle|Подключичная мышца
Superior pharyngeal constrictor|Верхний констриктор глотки
Middle pharyngeal constrictor|Средний констриктор глотки
Inferior pharyngeal constrictor|Нижний констриктор глотки
Stylopharyngeus muscle|Шилоглоточная мышца
Palatopharyngeus muscle|Нёбно-глоточная мышца
Superior rectus muscle|Верхняя прямая мышца глаза
Inferior rectus muscle|Нижняя прямая мышца глаза
Medial rectus muscle|Медиальная прямая мышца глаза
Lateral rectus muscle|Латеральная прямая мышца глаза
Superior oblique muscle|Верхняя косая мышца глаза
Inferior oblique muscle|Нижняя косая мышца глаза
Levator palpebrae superioris|Мышца, поднимающая верхнее веко
Common tendinous ring|Общее сухожильное кольцо
Trochlea of superior oblique muscle|Блок верхней косой мышцы
Superior tarsus|Верхний хрящ века
Inferior tarsus|Нижний хрящ века
Lateral crico-arytenoid muscle|Латеральная перстнечерпаловидная мышца
Posterior crico-arytenoid muscle|Задняя перстнечерпаловидная мышца
Transverse arytenoid muscle|Поперечная черпаловидная мышца
External part of thyro-arytenoid muscle|Наружная часть щиточерпаловидной мышцы
Thyro-epiglottic part of thyro-arytenoid muscle|Щитонадгортанная часть щиточерпаловидной мышцы
Ary-epiglottic part of oblique arytenoid muscle|Черпалонадгортанная часть косой черпаловидной мышцы
Oblique part of cricothyroid muscle|Косая часть перстнещитовидной мышцы
Straight part of cricothyroid muscle|Прямая часть перстнещитовидной мышцы
Epicranial aponeurosis|Надчерепной апоневроз
Masseteric fascia|Жевательная фасция
Superficial layer of temporal fascia|Поверхностная пластинка височной фасции
Superficial investing cervical fascia|Поверхностная охватывающая фасция шеи
Pectoral fascia|Грудная фасция
Clavipectoral fascia|Ключично-грудная фасция
Deltoid fascia|Дельтовидная фасция
Articular capsule of temporomandibular joint|Капсула височно-нижнечелюстного сустава
Articular disc of temporomandibular joint|Диск височно-нижнечелюстного сустава
Lateral temporomandibular ligament|Латеральная связка ВНЧС
Sphenomandibular ligament|Клиновидно-нижнечелюстная связка
Stylomandibular ligament|Шилонижнечелюстная связка
Stylohyoid ligament|Шилоподъязычная связка
Pterygospinous ligament|Крыловидно-остистая связка
Anterior longitudinal ligament|Передняя продольная связка
Posterior longitudinal ligament|Задняя продольная связка
Nuchal ligament|Выйная связка
Ligamenta flava|Жёлтые связки
Interspinous ligaments|Межостистые связки
Supraspinous ligament|Надостистая связка
Intertransverse ligaments|Межпоперечные связки
Acromioclavicular ligament|Акромиально-ключичная связка
Articular capsule of acromioclavicular joint|Капсула акромиально-ключичного сустава
Articular disc of acromioclavicular joint|Диск акромиально-ключичного сустава
Articular capsule of sternoclavicular joint|Капсула грудино-ключичного сустава
Articular disc of sternoclavicular joint|Диск грудино-ключичного сустава
Anterior sternoclavicular ligament|Передняя грудино-ключичная связка
Posterior sternoclavicular ligament|Задняя грудино-ключичная связка
Interclavicular ligament|Межключичная связка
Costoclavicular ligament|Рёберно-ключичная связка
Conoid ligament|Конусовидная связка
Trapezoid ligament|Трапециевидная связка
Coraco-acromial ligament|Клювовидно-акромиальная связка
Superior transverse scapular ligament|Верхняя поперечная связка лопатки
Median cricothyroid ligament|Срединная перстнещитовидная связка
Median thyrohyoid ligament|Срединная щитоподъязычная связка
Lateral thyrohyoid ligament|Латеральная щитоподъязычная связка
Cricopharyngeal ligament|Перстнеглоточная связка
Quadrangular membrane|Четырёхугольная мембрана
Trigeminal nerve (V)|Тройничный нерв (V)
Facial nerve (VII)|Лицевой нерв (VII)
Maxillary nerve|Верхнечелюстной нерв (V2)
Ophthalmic nerve|Глазной нерв (V1)
Anterior division of mandibular nerve|Передний отдел нижнечелюстного нерва (V3)
Posterior division of mandibular nerve|Задний отдел нижнечелюстного нерва (V3)
Inferior alveolar nerve|Нижний альвеолярный нерв
Lingual nerve|Язычный нерв
Mental nerve|Подбородочный нерв
Buccal nerve|Щёчный нерв
Nerve to mylohyoid muscle|Челюстно-подъязычный нерв
Sensory root of trigeminal nerve|Чувствительный корешок тройничного нерва
Motor root of trigeminal nerve|Двигательный корешок тройничного нерва
Meningeal branch of maxillary nerve|Менингеальная ветвь верхнечелюстного нерва
Olfactory nerve (I)|Обонятельный нерв (I)
Optic nerve (II)|Зрительный нерв (II)
Oculomotor nerve (III)|Глазодвигательный нерв (III)
Trochlear nerve (IV)|Блоковый нерв (IV)
Abducens nerve (VI)|Отводящий нерв (VI)
Glossopharyngeal nerve (IX)|Языкоглоточный нерв (IX)
Vagus nerve (X)|Блуждающий нерв (X)
Accessory nerve (XI)|Добавочный нерв (XI)
Hypoglossal nerve (XII)|Подъязычный нерв (XII)
Chorda tympani|Барабанная струна
Spinal ganglion|Спинномозговой узел
Sympathetic trunk|Симпатический ствол
Ganglia of sympathetic trunk|Узлы симпатического ствола
Sympathetic nerves|Симпатические нервы
Anterior root of spinal nerve|Передний корешок спинномозгового нерва
Posterior root of spinal nerve|Задний корешок спинномозгового нерва
Anterior horn of spinal cord|Передний рог спинного мозга
Posterior horn of spinal cord|Задний рог спинного мозга
White matter of spinal cord|Белое вещество спинного мозга
Roots of brachial plexus|Корешки плечевого сплетения
Superior trunk of brachial plexus|Верхний ствол плечевого сплетения
Middle trunk of brachial plexus|Средний ствол плечевого сплетения
Inferior trunk of brachial plexus|Нижний ствол плечевого сплетения
Anterior division of superior trunk of brachial plexus|Передний отдел верхнего ствола плечевого сплетения
Anterior division of middle trunk of brachial plexus|Передний отдел среднего ствола плечевого сплетения
Anterior division of inferior trunk of brachial plexus|Передний отдел нижнего ствола плечевого сплетения
Posterior division of superior trunk of brachial plexus|Задний отдел верхнего ствола плечевого сплетения
Posterior division of middle trunk of brachial plexus|Задний отдел среднего ствола плечевого сплетения
Posterior division of inferior trunk of brachial plexus|Задний отдел нижнего ствола плечевого сплетения
Posterior cord of brachial plexus|Задний пучок плечевого сплетения
Dorsal scapular nerve|Дорсальный нерв лопатки
Suprascapular nerve|Надлопаточный нерв
Subclavian nerve|Подключичный нерв
Tongue|Язык
Gingiva|Десна
Parotid gland|Околоушная слюнная железа
(Accessory parotid gland)|Добавочная околоушная железа
Submandibular gland|Поднижнечелюстная слюнная железа
Sublingual gland|Подъязычная слюнная железа
Parotid duct|Околоушный проток
Submandibular duct|Поднижнечелюстной проток
Thyroid gland|Щитовидная железа
Superior parathyroid gland|Верхняя паращитовидная железа
Inferior parathyroid gland|Нижняя паращитовидная железа
Soft palate|Мягкое нёбо
Uvula of palate|Нёбный язычок
Epiglottis|Надгортанник
Nasopharynx|Носовая часть глотки
Oropharynx|Ротовая часть глотки
Laryngopharynx|Гортанная часть глотки
Mucosa of nasal cavity|Слизистая оболочка полости носа
Trachea|Трахея
Oesophagus|Пищевод
Sclera|Склера
Iris|Радужка
Cornea|Роговица
Lens|Хрусталик
'''
labels = dict(line.split('|', 1) for line in TEXT.strip().splitlines())
for level in ['C3','C4','C5','C6','C7','T1']:
    labels['Vertebra ' + level] = ('Шейный позвонок ' if level.startswith('C') else 'Грудной позвонок ') + level
for a,b in [('C2','C3'),('C3','C4'),('C4','C5'),('C5','C6'),('C6','C7'),('C7','T1')]:
    labels[f'Intervertebral disc {a}-{b}'] = f'Межпозвоночный диск {a}–{b}'
for arch, ru_arch in [('Upper','Верхний'),('Lower','Нижний')]:
    for tooth, russian in [('medial incisor','центральный резец'),('lateral incisor','боковой резец'),('canine','клык'),('first premolar','первый премоляр'),('second premolar','второй премоляр'),('first molar tooth','первый моляр'),('second molar tooth','второй моляр')]:
        labels[arch + ' ' + tooth] = ru_arch + ' ' + russian
extra_path = ROOT / 'app/labels_extra_ru.json'
if extra_path.exists():
    labels.update(json.loads(extra_path.read_text(encoding='utf-8')))
(ROOT / 'app/labels_ru.json').write_text(json.dumps(labels, ensure_ascii=False, indent=2), encoding='utf-8')
catalog_path = ROOT / 'app/assets/catalog.json'
if catalog_path.exists():
    catalog = json.loads(catalog_path.read_text(encoding='utf-8'))
    for entry in catalog:
        entry['ru'] = labels.get(entry['english'], '')
        entry['label_status'] = 'draft' if entry['ru'] else 'source_only'
    catalog_path.write_text(json.dumps(catalog, ensure_ascii=False, indent=2), encoding='utf-8')
    missing = sorted(set(e['english'] for e in catalog if not e['ru']))
    (ROOT / 'docs/labels-missing.txt').write_text('\n'.join(missing), encoding='utf-8')
    print('Russian labels:', sum(bool(e['ru']) for e in catalog), '/', len(catalog), '; missing distinct:',len(missing))
