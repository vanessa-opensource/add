# language: ru

Функционал: Пакетный запуск пустого набора xUnit-тестов

Сценарий: Если обработка не зарегистрировала ни одного теста, возвращается код 0
    Дано я подготовил репозиторий и рабочий каталог проекта
    И Я копирую каталог "xdd_test" из каталога "tests/fixtures" проекта в подкаталог "build" рабочего каталога
    И Я копирую файл "xUnitParams.json" из каталога "tests/fixtures" проекта в подкаталог "build" рабочего каталога
    И Я создаю файл "build/env.json" с текстом
        """
        {
            "xunit": {
                "--db-user": "",
                "--db-pwd": ""
            }
        }
        """
    И Я создаю файл "build/xdd_test/xdd_test/Ext/ObjectModule.bsl" с текстом
        """
        Процедура ЗаполнитьНаборТестов(НаборТестов) Экспорт
        КонецПроцедуры
        """

    И Я очищаю параметры команды "vrunner" в контексте
    Когда Я выполняю команду "vrunner" с параметрами "init-dev --src <КаталогПроекта>/tests/fixtures/cf --nocacheuse --ibconnection /Fbuild/ib --settings build/env.json"
    И Код возврата команды "vrunner" равен 0
    Когда Я выполняю команду "vrunner" с параметрами "compileepf build/xdd_test build --ibconnection /Fbuild/ib --language ru --settings build/env.json"
    И Код возврата команды "vrunner" равен 0

    Когда Я выполняю команду "vrunner" с параметрами "xunit build/xdd_test.epf --ibconnection /Fbuild/ib --settings build/env.json --xddConfig build/xUnitParams.json --xddExitCodePath build/xddExitCodePath.txt --language ru"
    Тогда Файл "build/log-xunit.txt" содержит "Не найдено загруженных тестов"
    И Файл "build/xddExitCodePath.txt" содержит "0"
    И Код возврата команды "vrunner" равен 0

    Когда Я выполняю команду "vrunner" с параметрами "xunit build/xdd_test.epf --ibconnection /Fbuild/ib --settings build/env.json --xddConfig build/xUnitParams.json --xddExitCodePath build/junit-exit.txt --reportsxunit ГенераторОтчетаJUnitXML{build/junit.xml} --language ru"
    Тогда Код возврата команды "vrunner" равен 0
    И Файл "build/junit-exit.txt" содержит "0"
    И Файл "build/junit.xml" содержит "<skipped"
    И Файл "build/junit.xml" содержит "0 тестов"
