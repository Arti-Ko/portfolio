# BPMN 2.0 — AI-агент обработки заявок

Первая диаграмма описывает подготовку и подтверждение черновика.
Вторая показывает, как проверить результат записи после потери ответа.

## 1. Подготовка черновика и передача на подтверждение

**Файл:** [diagrams/01-draft-and-approval.bpmn](diagrams/01-draft-and-approval.bpmn)

<!-- diagram:01-draft-and-approval -->
```mermaid
flowchart LR
    subgraph Lane_operator["Оператор"]
        direction LR
        Start_req(("Получено сообщение"))
        T_answer["Уточнить поле"]
        T_review["Просмотреть черновик"]
        G_approve{"Подтвердить?"}
        End_confirm(("Переход к операции<br/>подтверждения"))
        End_cancel(("Отменено без записи"))
    end
    subgraph Lane_svc["Сервис заявок"]
        direction LR
        T_schema["Проверить схему<br/>и область действий"]
        G_valid{"Схема и право корректны?"}
        G_complete{"Данные полные?"}
        T_block["Сообщить причину<br/>без чужих данных"]
        T_question["Запросить уточнение"]
        End_block(("Ручной маршрут"))
        G_result{"Результат поиска?"}
        T_show["Показать проверенный<br/>черновик READY"]
        T_exists["Показать существующее<br/>обращение"]
        T_unavailable["Сообщить о сбое поиска"]
        End_exist(("Без новой записи"))
        End_wait(("Не готов к записи"))
    end
    subgraph Lane_model["LLM-сервис"]
        direction LR
        T_parse["Предложить intent и поля"]
    end
    subgraph Lane_registry["Реестр"]
        direction LR
        T_find["Найти открытую заявку"]
    end
    Start_req --> T_parse
    T_parse --> T_schema
    T_schema --> G_valid
    G_valid -- "да" --> G_complete
    G_valid -- "нет" --> T_block
    T_block --> End_block
    G_complete -- "нет" --> T_question
    T_question --> T_answer
    T_answer -- "повтор" --> T_parse
    G_complete -- "да" --> T_find
    T_find --> G_result
    G_result -- "совпадение" --> T_exists
    T_exists --> End_exist
    G_result -- "сбой" --> T_unavailable
    T_unavailable --> End_wait
    G_result -- "не найдено" --> T_show
    T_show --> T_review
    T_review --> G_approve
    G_approve -- "нет" --> End_cancel
    G_approve -- "да" --> End_confirm
    classDef evStart fill:#1f7a3f,stroke:#0f4523,color:#ffffff
    classDef evEnd fill:#8a1f1f,stroke:#4a0f0f,color:#ffffff
    classDef gw fill:#e0a800,stroke:#8a6800,color:#1a1a1a
    classDef userTask fill:#2b5d8a,stroke:#143349,color:#ffffff
    classDef svcTask fill:#3a3f4b,stroke:#1b1e24,color:#ffffff
    classDef msgTask fill:#5a3a7a,stroke:#2e1c40,color:#ffffff
    class Start_req evStart
    class T_parse,T_schema,T_find svcTask
    class G_valid,G_complete,G_result,G_approve gw
    class T_block,T_question,T_exists,T_unavailable,T_show msgTask
    class End_block,End_exist,End_wait,End_cancel,End_confirm evEnd
    class T_answer,T_review userTask
```
<!-- /diagram -->

Модель классифицирует запрос и предлагает параметры. Сервер проверяет
формат, разрешение на объект и наличие обязательных полей (идентификатор
объекта, категория неисправности, краткое описание). При отсутствии
необходимых данных оператору задаётся конкретный вопрос. Ответ не
создаёт заявку автоматически.

Проверка открытых заявок по объекту выполняется до подтверждения. При
совпадении показывается существующая запись; новый запрос завершает
маршрут без создания. При недоступности поиска черновик не должен
считаться проверенным. Отказ оператора завершает сценарий без записи.

## 2. Подтверждение записи и сверка результата

**Файл:** [diagrams/02-write-reconciliation.bpmn](diagrams/02-write-reconciliation.bpmn)

<!-- diagram:02-write-reconciliation -->
```mermaid
flowchart LR
    subgraph Lane_operator["Оператор"]
        direction LR
        Start_confirm(("Подтверждена версия"))
        End_success(("Успех подтверждён"))
    end
    subgraph Lane_svc["Сервис заявок"]
        direction LR
        T_check["Проверить состояние,<br/>право, версию и ключ"]
        G_check{"Итог проверки?"}
        T_commit["Атомарно создать<br/>операцию ACCEPTED"]
        T_return["Вернуть существующую<br/>операцию"]
        T_reject["Вернуть код ошибки"]
        End_repeat(("Дубль не создан"))
        End_reject(("Отклонено"))
        G_write{"Фактический исход?"}
        G_resolve{"Источник подтвердил?"}
        T_success["Зафиксировать SUCCEEDED<br/>с ticketId и аудитом"]
        T_fail["Зафиксировать FAILED"]
        T_pending["Зафиксировать RECONCILING<br/>и запланировать сверку"]
        End_failed(("Подтверждён отказ"))
        End_pending(("Ожидание сверки"))
    end
    subgraph Lane_registry["Реестр"]
        direction LR
        T_write["Записать по ключу"]
        T_resolve["Сверить результат<br/>по ключу"]
    end
    Start_confirm --> T_check
    T_check --> G_check
    G_check -- "отказ" --> T_reject
    T_reject --> End_reject
    G_check -- "точный повтор" --> T_return
    T_return --> End_repeat
    G_check -- "новый" --> T_commit
    T_commit --> T_write
    T_write --> G_write
    G_write -- "успех" --> T_success
    G_write -- "отказ" --> T_fail
    G_write -- "неизвестно" --> T_resolve
    T_resolve --> G_resolve
    G_resolve -- "успех" --> T_success
    G_resolve -- "отказ" --> T_fail
    G_resolve -- "неизвестно" --> T_pending
    T_pending --> End_pending
    T_fail --> End_failed
    T_success --> End_success
    classDef evStart fill:#1f7a3f,stroke:#0f4523,color:#ffffff
    classDef evEnd fill:#8a1f1f,stroke:#4a0f0f,color:#ffffff
    classDef gw fill:#e0a800,stroke:#8a6800,color:#1a1a1a
    classDef svcTask fill:#3a3f4b,stroke:#1b1e24,color:#ffffff
    classDef msgTask fill:#5a3a7a,stroke:#2e1c40,color:#ffffff
    class Start_confirm evStart
    class T_check,T_commit,T_write,T_resolve,T_pending,T_fail,T_success svcTask
    class G_check,G_write,G_resolve gw
    class T_reject,T_return msgTask
    class End_reject,End_repeat,End_pending,End_failed,End_success evEnd
```
<!-- /diagram -->

При нажатии «Подтвердить» сервер атомарно привязывает операцию к версии
черновика и ключу идемпотентности. При повторном запросе возвращается
ранее зарегистрированное состояние. Сервер повторно проверяет права и
версию перед записью.

Успешный ответ интеграции содержит идентификатор заявки. Если результат
неизвестен (таймаут после отправки), выполняется чтение статуса по ключу.
Если источник не подтверждает состояние, заявка остаётся в
`RECONCILING`; оператор видит честный статус, а сверка продолжается
отдельно. Нельзя повторять неидемпотентную запись или сообщать об успехе
на основании текста LLM.

## Что не покрывают модели

Выдачу прав, физический ремонт, сервисное обслуживание самой LLM и
обучение её весов. В BPMN показана логика взаимодействия и обработки
исходов, а не оркестрация конкретного программного продукта.
