workspace "Контур регрессионной оценки AI-агентов" "Демонстрационный стенд настройки и проверки поведения" {
    model {
        analyst = person "Аналитик" "Формулирует сценарии и ожидаемое поведение."
        tuner = person "Настройщик" "Изменяет конфигурации, запускает сравнение."
        expert = person "Эксперт" "Разрешает спорные содержательные оценки."
        approver = person "Ответственный" "Принимает решение о допуске версии."
        modelApi = softwareSystem "LLM API" "Модель, выбранная и зафиксированная в manifest." {
            tags "External"
        }
        identity = softwareSystem "Сервис идентификации" "Раздельные роли настройки, экспертизы и допуска." {
            tags "External"
        }
        qualitySys = softwareSystem "Контур регрессионной оценки AI-агентов" "Демонстрационный стенд настройки и проверки поведения" {
            ui = container "Интерфейс контура" "Редактирование кейсов, отчёт и решение допуска." "Web"
            control = container "Сервис управления прогоном" "Версионирование, manifest, сравнение и gate." "REST API" {
                manifest = component "Сборщик manifest" "Проверяет сопоставимость версий и число повторов."
                rules = component "Валидатор инвариантов" "Проверяет схему, outcome, права, trace."
                review = component "Управление экспертной оценкой" "Сохраняет рубрику и основание."
                gate = component "Gate допуска" "Проверяет полноту, регрессии и критические нарушения."
            }
            runner = container "Runner" "Исполняет синтетические сценарии и сохраняет трассы." "Worker"
            mock = container "Тестовые адаптеры" "Имитация чтений и записей; без маршрута в продуктивную среду." "Mock API"
            store = container "Хранилище конфигураций и результатов" "Неизменяемые версии и результаты попыток." "SQL" {
                tags "Database"
            }
            events = container "Журнал решений" "Решения экспертизы и допуска." "SQL" {
                tags "Database"
            }
        }
        analyst -> qualitySys "Формирует критерии"
        tuner -> qualitySys "Настраивает и запускает"
        expert -> qualitySys "Оценивает спорные ответы"
        approver -> qualitySys "Подтверждает допуск"
        qualitySys -> modelApi "Тестовый инференс"
        qualitySys -> identity "Проверяет разрешения"
        analyst -> ui "Ведёт кейсы"
        tuner -> ui "Настраивает конфигурацию"
        expert -> ui "Проводит экспертизу"
        approver -> ui "Просматривает gate"
        ui -> control "REST"
        control -> identity "Проверяет разрешения"
        control -> runner "Передаёт manifest"
        runner -> modelApi "Инференс"
        runner -> mock "Только тестовые вызовы"
        runner -> store "Сохраняет трассы"
        control -> store "Версии и результаты"
        control -> events "Пишет решения"
        ui -> manifest "Запрос сравнения"
        manifest -> identity "Проверка права"
        manifest -> store "Закрепляет версии"
        manifest -> runner "Запускает прогон"
        runner -> rules "Передаёт ответ и trace"
        rules -> store "Сохраняет результат"
        rules -> review "Создаёт спорную оценку"
        review -> events "Пишет основание"
        review -> gate "Разрешённая оценка"
        rules -> gate "Инварианты"
        gate -> store "Проверяет manifest и полноту"
        gate -> events "Фиксирует решение"
    }
    views {
        systemContext qualitySys "Context" {
            include *
            autolayout lr
        }
        container qualitySys "Containers" {
            include *
            autolayout lr
        }
        component control "Components" {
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
