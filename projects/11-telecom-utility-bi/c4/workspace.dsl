workspace "Сквозная аналитика для оператора связи и ЖКХ" "Единый слой данных и BI поверх семи разрозненных источников, развёртывание только в контуре заказчика" {

    model {
        head = person "Руководитель направления" "Смотрит показатели своего направления, проваливается до конечного объекта."
        analyst = person "Аналитик подразделения" "Собирает срезы из доступных ему массивов данных."
        owner = person "Владелец данных" "Отвечает за источник, рассматривает заявки на доступ, разбирает расхождения."
        admin = person "Администратор платформы" "Ведёт подключения, роли и расписания загрузки."

        billing = softwareSystem "Биллинговая система" "Договоры, начисления, тарифы. Собственная БД коммерции." {
            tags "External"
        }
        crm = softwareSystem "CRM" "Клиенты, обращения. Собственная БД абонентского обслуживания." {
            tags "External"
        }
        netmon = softwareSystem "Мониторинг сети" "Узлы связи, аварии, загрузка. Доступ через API личного кабинета." {
            tags "External"
        }
        sheets = softwareSystem "Таблицы подразделений" "Маркетинг, финансы, дирекция. Excel и Google-таблицы." {
            tags "External"
        }
        journals = softwareSystem "Журналы эксплуатации" "Заявки ЖКХ, частично на бумаге. Требуют оцифровки." {
            tags "External"
        }

        platform = softwareSystem "Платформа сквозной аналитики" "Единый слой данных и управленческая отчётность поверх источников семи подразделений." {

            loader = container "Загрузчик" "Забор данных по расписанию источника, маппинг, проверки, разрешение ключей." "Python, планировщик" {
                extract = component "Забор данных" "Реплика БД, API, выгрузка по регламенту."
                mapping = component "Маппинг" "Приведение типов и справочных значений источника к целевой модели."
                quality = component "Проверки качества" "Обязательность, ссылочная целостность, диапазоны, уникальность."
                keys = component "Разрешение ключей" "Сопоставление договора, клиента и точки подключения по правилам."
                marts = component "Сборка витрин" "Пересчёт витрин предметных областей за окно пересчёта."
                schedule = component "Расписания" "Разная частота по источникам: от near-real-time до месяца."
            }

            dwh = container "Слой данных" "RAW, STAGING, CORE, MARTS и карантин." "PostgreSQL" {
                tags "Database"
            }
            quarantine = container "Карантин и отчёт качества" "Записи, не прошедшие проверки, с причиной и адресатом." "PostgreSQL" {
                tags "Database"
            }
            bi = container "BI-платформа" "Датасеты, метрики, дашборды, роли и ограничение доступа на уровне строк." "Apache Superset"
            bimeta = container "Метаданные BI" "Определения датасетов, дашбордов, ролей и прав." "PostgreSQL" {
                tags "Database"
            }
            cache = container "Кэш результатов" "Ускорение повторных выборок на тяжёлых витринах." "Redis" {
                tags "Database"
            }
        }

        # Контекст
        head -> platform "Смотрит показатели и проваливается до объекта"
        analyst -> platform "Собирает срезы под свои вопросы"
        owner -> platform "Выдаёт доступ и разбирает расхождения"
        admin -> platform "Ведёт подключения, роли и расписания"

        billing -> platform "Договоры и начисления"
        crm -> platform "Клиенты и обращения"
        netmon -> platform "Состояние узлов и аварии"
        sheets -> platform "Выгрузки по регламенту"
        journals -> platform "Заявки после оцифровки"

        # Контейнеры
        billing -> loader "Реплика БД"
        crm -> loader "Реплика БД"
        netmon -> loader "API личного кабинета"
        sheets -> loader "Выгрузка по регламенту"
        journals -> loader "Ручной ввод после оцифровки"

        loader -> dwh "Пишет сырые копии, ядро и витрины"
        loader -> quarantine "Отводит записи, не прошедшие проверки"
        owner -> quarantine "Разбирает расхождения по своему источнику"

        bi -> dwh "Читает витрины"
        bi -> bimeta "Хранит датасеты, дашборды и права"
        bi -> cache "Кэширует результаты выборок"

        head -> bi "Открывает дашборд своей роли"
        analyst -> bi "Собирает срез из доступных полей"
        admin -> bi "Настраивает подключения и роли"

        # Компоненты загрузчика
        schedule -> extract "Инициирует загрузку по окну источника"
        extract -> mapping "Передаёт сырые данные"
        mapping -> quality "Передаёт приведённые данные"
        quality -> keys "Пропускает прошедшие проверки"
        quality -> quarantine "Отводит непрошедшие с указанием причины"
        keys -> marts "Передаёт данные с разрешёнными ключами"
        marts -> dwh "Пересобирает витрины"
    }

    views {
        systemContext platform "Context" {
            include *
            autoLayout lr
        }

        container platform "Containers" {
            include *
            autoLayout lr
        }

        component loader "LoaderComponents" {
            include *
            autoLayout lr
        }

        styles {
            element "Person" {
                shape Person
                background #1f4f7a
                color #ffffff
            }
            element "Software System" {
                background #1a4d7a
                color #ffffff
            }
            element "Container" {
                background #2f3542
                color #ffffff
            }
            element "Component" {
                background #2f3542
                color #ffffff
            }
            element "Database" {
                shape Cylinder
                background #3d5a3d
                color #ffffff
            }
            element "External" {
                background #4a4f5a
                color #ffffff
            }
        }
    }
}
