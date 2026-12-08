"""Проверка поставляемых данных профилей. Native resolver/runtime проверяются отдельно в 1С."""
import json
import hashlib
from pathlib import Path

ROOT = Path(__file__).resolve().parents[3]
BASE = ROOT / 'examples/add-plus/profiles'
NEW = {
    'Тесты_ПроверкаНастроекADDPlus',
    'Тесты_ПроверкаСортировкиОбъектов',
    'Тесты_ПроверкаПринадлежностиРолиПрофилю',
    'Тесты_ПроверкаПрефиксаПредопределенныхЭлементов',
    'Тесты_ПроверкаФормНовыхОбъектовПоШаблону',
}
IDENTITY = ('ИмяКонфигурации', 'Редакция')
PREDEFINED = {'Справочники', 'ПланыВидовХарактеристик', 'ПланыСчетов', 'ПланыВидовРасчета'}
METADATA = set(('Подсистемы ОбщиеМодули ПараметрыСеанса Роли ОбщиеРеквизиты ПланыОбмена КритерииОтбора '
                'ПодпискиНаСобытия РегламентныеЗадания ФункциональныеОпции ПараметрыФункциональныхОпций '
                'ОпределяемыеТипы ХранилищаНастроек ОбщиеФормы ОбщиеКоманды ГруппыКоманд Интерфейсы '
                'ОбщиеМакеты ОбщиеКартинки ПакетыXDTO WebСервисы HTTPСервисы WSСсылки ЭлементыСтиля Стили '
                'Языки Константы Справочники Документы ЖурналыДокументов Перечисления Отчеты Обработки '
                'ПланыВидовХарактеристик ПланыСчетов ПланыВидовРасчета РегистрыСведений РегистрыНакопления '
                'РегистрыБухгалтерии РегистрыРасчета БизнесПроцессы Задачи').split())


def read(path):
    return json.loads(path.read_text(encoding='utf-8-sig'))


def check():
    manifest = read(BASE.parent / 'profiles.json')
    assert {(r['configuration']['ИмяКонфигурации'], r['configuration']['Редакция']) for r in manifest} == {
        ('БиблиотекаСтандартныхПодсистемДемо', '3.1.11.173'),
        ('УправлениеХолдингом', '3.2.10.32'),
        ('ЗарплатаИУправлениеПерсоналомКОРП', '3.1.30.230'),
        ('УправлениеХолдингомERP', '3.2.8.9'),
        ('ТутДолжнаБытьВашаКонфигурация', '0.0.0.0'),
    }
    assert len(manifest) == 5
    migration = read(ROOT / 'doc/add-plus-migration/delivery-map.json')
    assert len(migration) == 29
    keys = {row['native_settings_key'] for row in migration}
    assert len(keys) == 29
    assert {r['native_settings_key'] for r in migration if r['delivery'] == 'new sibling opt-in'} == NEW
    for row in manifest:
        directory = BASE / row['directory']
        profile = read(directory / 'smoke.json')
        assert profile['Информация'] == row['configuration'], directory
        assert keys <= profile.keys(), directory
        separate = read(directory / 'smoke-add-plus.json')
        assert set(separate) == NEW | {'Информация', 'КонфигурацияПоставщика', 'ПредопределенныеЭлементыПоставщика'}
        assert all(separate[key] == profile[key] for key in separate), directory
        for artifact in row['artifacts']:
            path = directory / artifact['path']
            assert hashlib.sha256(path.read_bytes()).hexdigest() == artifact['sha256'], path
        assert not any(k.startswith(('s1_', 's2_', 's3_')) for k in profile), directory
        for key in NEW:
            assert profile[key]['Используется'] is False, (directory, key)
        roles = profile['Тесты_ПроверкаПринадлежностиРолиПрофилю']['ИсключенияИзПроверок']
        assert set(roles) == {'Роль'} and isinstance(roles['Роль'], list), directory
        for key, filename in [('КонфигурацияПоставщика', 'Vendor.json'),
                              ('ПредопределенныеЭлементыПоставщика', 'Vendor_predefined.json')]:
            assert profile[key] == {'configpath': 'releases/' + filename}, directory
            wrapper = read(directory / 'releases' / filename)
            snapshot = wrapper[key]
            assert set(wrapper) == {key}, (directory, filename)
            assert {k: snapshot[k] for k in IDENTITY} == profile['Информация'], (directory, filename)
            categories = set(snapshot) - set(IDENTITY)
            assert categories, (directory, filename)
            if key == 'ПредопределенныеЭлементыПоставщика':
                assert categories == PREDEFINED, (directory, filename, categories)
            else:
                assert categories == METADATA, (directory, filename, categories)
            for category in categories:
                names = snapshot[category]
                assert isinstance(names, list), (directory, filename, category)
                assert all(isinstance(name, str) and name.strip() for name in names), (directory, filename, category)
        assert profile['Тесты_ПроверкаПравНаЧтениеОбъектов']['ПроверятьПросмотр'] is False
        assert profile['Тесты_ПроверкаРеквизитовДокументовКомментарийОтветственный']['ПроверятьСтандартныеТипы'] is False
        assert profile['Тесты_ПроверкаХранилищаВариантовОтчетов']['ПроверятьВариантыБСП'] is False
        for key in ['Тесты_ПроверкаСтандартныхРолей', 'Тесты_ПроверкаПраваИнтерактивногоУдаления']:
            assert 'Префикс' in profile[key] and 'ПрефиксОбъектов' not in profile[key], (directory, key)
        rls = profile['Тесты_ПроверкаПравНаЧтениеОбъектовRLS']
        assert rls['ОбъектыМетаданных'] == {} and 'Префикс' not in rls, directory
        for key in ['Тесты_ПроверкаПрефиксаПредопределенныхЭлементов', 'Тесты_ПроверкаФормНовыхОбъектовПоШаблону']:
            assert 'ВыводитьИсключения' not in profile[key], (directory, key)
        variants = profile['Тесты_ПроверкаХранилищаВариантовОтчетов']
        assert variants['ИсключенияИзПроверок'] == {'Отчет': []} and 'Исключения' not in variants, directory
        assert variants['ОтборПоПрефиксу'] is True, directory
        storage = variants['ХранилищеВариантовОтчетов']
        if row['directory'] == 'release_new':
            assert storage == '', directory
        else:
            metadata = read(directory / 'releases/Vendor.json')['КонфигурацияПоставщика']
            assert storage == 'ХранилищеВариантовОтчетов' and storage in metadata['ХранилищаНастроек'], directory

    targets = read(Path(__file__).with_name('build-targets.json'))
    for target in targets:
        assert (ROOT / target['source']).is_file(), target
        assert not target['source'].startswith('tests/xunit/'), target
        assert not target['output'].startswith('build/tests/xunit/'), target
    assert not (ROOT / 'tests/xunit/ADDPlusProfiles').exists()
    # Существующий OneScript JSON parser разрешает комментарии; здесь читаем только настройку упаковки.
    settings = read(ROOT / 'ospx/settings.json')
    assert 'tests/smoke-add-plus' in settings['opm_build']
    assert 'tools/add-plus' in settings['include'] and 'tools/add-plus' in settings['opm_build']
    assert 'examples/add-plus' in settings['opm_build']
    print(f'PASS: {len(manifest)} profiles, 29 native keys, 5 disabled additions; snapshot shape and package paths')


if __name__ == '__main__':
    check()
