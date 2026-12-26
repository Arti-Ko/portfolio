workspace "AI-агент для обработки заявок" "Регистрация и проверка заявок на обслуживание оборудования" {
    model {
        operator = person "Оператор" "Подготавливает и подтверждает черновик."
        auditor = person "Аудитор" "Просматривает технические события."
        identity = softwareSystem "Сервис идентификации" "Проверяет подлинность сессии и права." {
            tags "External"
        }
        registry = softwareSystem "Реестр оборудования и заявок" "Чтение объектов, поиск совпадений, запись с ключом." {
            tags "External"
        }
        agentSys = softwareSystem "AI-агент для обработки заявок" "Регистрация и проверка заявок на обслуживание оборудования" {
            ui = container "Интерфейс оператора" "Показывает черновик, уточнения и статус операции." "Web"
            api = container "Сервис заявок" "Управляет черновиками, версиями, состояниями и правами." "REST API" {
                validator = component "Валидатор результата" "Проверяет intent и поля результата модели."
                policy = component "Проверка разрешений" "Проверяет действия и область доступа."
                drafts = component "Управление черновиком" "Создаёт версию, проверяет обязательные данные."
                operations = component "Менеджер операций" "Идемпотентное подтверждение и переходы состояний."
            }
            llm = container "LLM-сервис" "Предлагает типизированный результат; не исполняет запись." "LLM API"
            adapter = container "Адаптер реестра" "Чтение, запись с ключом и сверка результата." "REST adapter"
            store = container "Хранилище черновиков и операций" "Версии, уникальные ключи и состояния." "SQL" {
                tags "Database"
            }
            audit = container "Журнал событий" "Технические события с отдельным правом доступа." "SQL" {
                tags "Database"
            }
        }
        operator -> agentSys "Подготавливает и подтверждает заявки"
        auditor -> agentSys "Читает события"
        agentSys -> identity "Проверяет сессию и права"
        agentSys -> registry "Читает и пишет по контракту"
        operator -> ui "Работает с черновиком"
        auditor -> ui "Просматривает доступный аудит"
        ui -> api "REST"
        api -> identity "Проверяет сессию и право"
        api -> llm "Передаёт ограниченный контекст"
        api -> adapter "Вызывает разрешённые операции"
        adapter -> registry "REST, ключ идемпотентности"
        api -> store "Читает/пишет версии и операции"
        api -> audit "Фиксирует технические события"
        ui -> policy "Проверка запроса"
        policy -> identity "Проверка области доступа"
        policy -> drafts "Разрешает обработку"
        drafts -> llm "Запрашивает предложение"
        llm -> validator "Структурированный результат"
        validator -> drafts "Валидированные поля"
        drafts -> adapter "Поиск совпадений"
        drafts -> store "Сохраняет версию"
        policy -> operations "Разрешает подтверждение"
        operations -> adapter "Запись и сверка"
        operations -> store "Атомарные переходы"
        operations -> audit "События операции"
    }
    views {
        systemContext agentSys "Context" {
            include *
            autolayout lr
        }
        container agentSys "Containers" {
            include *
            autolayout lr
        }
        component api "Components" {
            include *
            autolayout lr
        }
        styles {
            element "Person" {
                shape Person
                background #2b5d8a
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
