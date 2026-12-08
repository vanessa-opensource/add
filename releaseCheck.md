# Требования к выпуску релизов

Перед выпуском релиза нужно выполнить операции по следующему чек-листу:

- Выполнить разборку всех файлов на исходники
- Изменить номер версии в строке `ВерсияПакета = "Х.Х.Х";` в файле [packagedef](./packagedef)
- Изменить номер версии в методе `ПолучитьВерсиюОбработки()` [модуля обработки](./epf/bddRunner/bddRunner/Ext/ObjectModule.bsl) `bddRunner.epf`
- Изменить номер версии в методе `Версия()` [модуля обработки](./epf/xddTestRunner/xddTestRunner/Ext/ObjectModule.bsl) `xddTestRunner.epf`
- Изменить номер версии в методе `Версия()` [модуля обработки](./plugins/СериализаторMXL/СериализаторMXL/Ext/ObjectModule.bsl) `Plugins/СериализаторMXL.epf`
- Изменить номер версии в метаданных конфигураций для 8.2 и 8.3 из каталога `lib/CF`
  - выполнить команды для заполнения поля `<Version>` в xml-исходниках
    - `vrunner set-version --src lib/CF --new-version X.Y.Z`
    - `vrunner set-version --src lib/cfe --new-version X.Y.Z`
  * далее поменять версию в синониме конфигурации, в поле `<Synonym>`
  * [bdd 83](./lib/CF/83/Configuration.xml)
  * [bdd 83 NoSync](./lib/CF/83NoSync/Configuration.xml)
  * [xdd 83](./lib/CF/83xdd/Configuration.xml)
  * [xdd 83 NoSync](./lib/CF/83xddNoSync/Configuration.xml)
- убедиться, что изменено минимум 14 файлов - 3 модуля, 1 packagedef и 10 xml
- Выполнить commit и push для своих изменений
- Выполнить все тесты из папки `tests`. Ошибок быть не должно.
- Выполнить все фичи из папки `features/libraries`. Ошибок быть не должно.
- Дождаться завершения сборки на CI
- Описать все изменения версии в файле [history.md](doc/history.MD)
- Убедиться, что в задачах/issues на Гитхабе для нового релиза/milestone не осталось невыполненных задач.
- Если все-таки есть незавершенные задачи, их нужно перенести из нового релиза/milestone в следующий релиз.
- Выполнить коммит с установкой тега нового релиза
- Выполнить пуш в origin
  - ветки master и develop
- Выполнить пуш в oscript-library
  - ветки master и develop
- Проверить результат задания «Публикация OSPX в OneScript Hub» в GitHub Actions.

## Публикация из GitHub Actions

Каждый push в `master` или `develop`, включая merge pull request, запускает сборку обработок, упаковку OPM, xUnit и smoke на Windows и Ubuntu, а также проверку покрытия. После успеха всех проверок хаб получает тот же файл `.ospx`, который собрала Ubuntu. Номер берётся из `packagedef`.

| Ветка | Файл при версии 6.10.2 | Повторная публикация |
| --- | --- | --- |
| `master` | `add-6.10.2.ospx` | Для изменённого пакета нужен новый номер. Повтор отправки того же файла распознаётся по SHA-256. |
| `develop` | `add-6.10.2-SNAPSHOT.ospx` | Текущая сборка ветки заменяет предыдущую сборку с тем же номером. |

У `vanessa-runner` в публичном хабе встречаются версии `SNAPSHOT` и `3.1.0-rc1`. Пакет `oscript-ui` публикует отдельные сборки с порядковым номером, например `0.13.0-dev.10`. Для `add` используем суффикс `-SNAPSHOT` после номера. Такая версия попадает под правило `develop`, которое разрешает замену. Отдельная версия `SNAPSHOT` требует собственного правила для повторных публикаций. [Версии vanessa-runner](https://hub.oscript.io/api/v1/pools/default/packages/vanessa-runner/versions) · [Версии oscript-ui](https://hub.oscript.io/api/v1/pools/default/packages/oscript-ui/versions) · [Правила пакета add](https://hub.oscript.io/api/v1/pools/default/packages/add) · [Теги и каналы OpenHub](https://github.com/Segate-ekb/openhub/blob/main/docs/теги-и-каналы.md)

`vanessa-runner` отправляет релиз через `opm push`, а `opm` вызывает общий workflow Autumn. Для ADD используем поддерживаемую OpenHub доверенную публикацию по короткоживущему токену GitHub Actions. [Workflow vanessa-runner](https://github.com/vanessa-opensource/vanessa-runner/blob/develop/.github/workflows/release.yml) · [Workflow opm](https://github.com/oscript-library/opm/blob/develop/.github/workflows/release.yml) · [Доверенная публикация OpenHub](https://github.com/Segate-ekb/openhub/blob/main/docs/доверенная-публикация.md)

### Подключение хаба

1. По умолчанию workflow публикует в пул `default` на `https://hub.oscript.io`. Для корпоративного хаба задайте в GitHub **Settings → Secrets and variables → Actions → Variables** переменную `OSCRIPT_HUB_URL` с адресом HTTPS и, если нужно, `OSCRIPT_HUB_POOL` с именем пула. Адрес должен быть доступен с GitHub-hosted runner.
2. Мейнтейнер открывает в выбранном пуле **add → Настройки → Доверенная публикация** и добавляет две записи GitHub Actions для `vanessa-opensource/add`, файл `1c-pilot.yml`, вид рефа «ветка». В первой записи укажите ветку `master`, во второй — `develop`. Аудитория OIDC должна совпадать с адресом хаба без завершающего слеша. В новом пуле сначала заведите пакет по процедуре первой публикации OpenHub. [Настройка доверия в OpenHub](https://github.com/Segate-ekb/openhub/blob/main/docs/доверенная-публикация.md)
3. В pull request Windows проверяет стабильный пакет, Ubuntu проверяет SNAPSHOT. Оба файла доступны в артефактах GitHub Actions. В задании публикации на `master` и `develop` успех означает, что пакет доступен в хабе. Если хаб поставил его на модерацию или отклонил, причина появится в журнале задания.
