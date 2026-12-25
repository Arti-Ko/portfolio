# BPMN 2.0 — Контроль качества AI-агентов

## 1. Разбор дефекта и новая версия конфигурации

**Файл:** [diagrams/01-case-to-regression.bpmn](diagrams/01-case-to-regression.bpmn)

<!-- diagram:01-case-to-regression -->
```mermaid
flowchart LR
    subgraph Lane_analyst["Аналитик"]
        direction LR
        Start_issue(("Обнаружен дефект"))
        T_repro["Пересоздать синтетический<br/>вход и результат"]
        T_rule["Сформулировать<br/>критерий и запреты"]
    end
    subgraph Lane_expert["Эксперт"]
        direction LR
        T_review["Согласовать ожидание"]
        G_clear{"Критерий однозначен?"}
    end
    subgraph Lane_tuner["Настройщик"]
        direction LR
        T_config["Изменить инструкции<br/>или схему инструмента"]
    end
    subgraph Lane_control["Контур оценки"]
        direction LR
        T_newset["Создать версию<br/>набора тестов"]
        T_manifest["Закрепить candidate, baseline,<br/>набор и адаптеры"]
        End_ready(("Готово к оценке"))
    end
    Start_issue --> T_repro
    T_repro --> T_rule
    T_rule --> T_review
    T_review --> G_clear
    G_clear -- "нет" --> T_rule
    G_clear -- "да" --> T_newset
    T_newset --> T_config
    T_config --> T_manifest
    T_manifest --> End_ready
    classDef evStart fill:#1f7a3f,stroke:#0f4523,color:#ffffff
    classDef evEnd fill:#8a1f1f,stroke:#4a0f0f,color:#ffffff
    classDef gw fill:#e0a800,stroke:#8a6800,color:#1a1a1a
    classDef userTask fill:#2b5d8a,stroke:#143349,color:#ffffff
    classDef svcTask fill:#3a3f4b,stroke:#1b1e24,color:#ffffff
    class Start_issue evStart
    class T_repro,T_rule,T_review,T_config userTask
    class G_clear gw
    class T_newset,T_manifest svcTask
    class End_ready evEnd
```
<!-- /diagram -->

Аналитик фиксирует ожидаемое и наблюдаемое поведение, пересоздаёт
синтетический вход и определяет проверяемое правило. Если дефект связан
с неоднозначным ожиданием, эксперт сначала уточняет критерий.
Существующие тесты не удаляются ради улучшения оценки.

Настройщик меняет инструкции или контракт инструмента в новой версии.
Версии модели, конфигурации, набора тестов и адаптеров фиксируются
в записи прогона. Прогон выполняется только на тестовом окружении.

## 2. Сравнение и допуск кандидата

**Файл:** [diagrams/02-evaluation-gate.bpmn](diagrams/02-evaluation-gate.bpmn)

<!-- diagram:02-evaluation-gate -->
```mermaid
flowchart LR
    subgraph Lane_runner["Тестовый runner"]
        direction LR
        T_run["Прогнать baseline и candidate<br/>на тестовых адаптерах"]
    end
    subgraph Lane_control["Контур оценки"]
        direction LR
        Start_eval(("Запрошен прогон"))
        T_check["Проверить трассы, схему<br/>и обязательные правила"]
        G_hard{"Критический FAIL<br/>или ERROR/пропуск?"}
        G_review{"Есть REVIEW?"}
        T_block["Зафиксировать блокировку<br/>и причины"]
        End_block(("Version BLOCKED"))
        T_compare["Проверить сопоставимость,<br/>регрессии и полноту"]
        G_pass{"Gate выполнен?"}
        T_fix["Сформировать отчёт<br/>об отказе"]
        End_fix(("Требуется новый прогон"))
        T_save["Зафиксировать допуск<br/>версии и ревизии"]
        End_decline(("Допуск не подтверждён"))
    end
    subgraph Lane_expert["Эксперт"]
        direction LR
        T_expert["Оценить по рубрике<br/>и сохранить основание"]
    end
    subgraph Lane_approver["Ответственный"]
        direction LR
        T_approve["Рассмотреть отчёт<br/>конкретной версии"]
        G_decide{"Ответственный допускает?"}
        End_approved(("Допущено к следующему этапу"))
    end
    Start_eval --> T_run
    T_run --> T_check
    T_check --> G_hard
    G_hard -- "да" --> T_block
    T_block --> End_block
    G_hard -- "нет" --> G_review
    G_review -- "да" --> T_expert
    T_expert --> T_compare
    G_review -- "нет" --> T_compare
    T_compare --> G_pass
    G_pass -- "нет" --> T_fix
    T_fix --> End_fix
    G_pass -- "да" --> T_approve
    T_approve --> G_decide
    G_decide -- "да" --> T_save
    G_decide -- "нет" --> End_decline
    T_save --> End_approved
    classDef evStart fill:#1f7a3f,stroke:#0f4523,color:#ffffff
    classDef evEnd fill:#8a1f1f,stroke:#4a0f0f,color:#ffffff
    classDef gw fill:#e0a800,stroke:#8a6800,color:#1a1a1a
    classDef userTask fill:#2b5d8a,stroke:#143349,color:#ffffff
    classDef svcTask fill:#3a3f4b,stroke:#1b1e24,color:#ffffff
    classDef msgTask fill:#5a3a7a,stroke:#2e1c40,color:#ffffff
    class Start_eval evStart
    class T_run,T_check,T_block,T_compare,T_save svcTask
    class G_hard,G_review,G_pass,G_decide gw
    class End_block,End_fix,End_approved,End_decline evEnd
    class T_expert,T_approve userTask
    class T_fix msgTask
```
<!-- /diagram -->

Проверка безопасности и структурированных полей не передаётся
произвольному LLM-судье. Если обязательная проверка не пройдена, версия
не допускается, вне зависимости от средней оценки. Если проверка
содержательная и неоднозначная - её рассматривает эксперт.

Отсутствие результата, ошибка тестового стенда и незавершённая оценка
не считаются успешным тестом. Допуск требует полной сопоставимой выборки
и решения ответственного. Допущенная версия ещё не опубликована:
развёртывание и эксплуатация вне границ данного кейса.
