# CASE 18 — Event Management System (Іс-шаралар ұйымдастыру)

SQL және деректер қорын басқару пәні бойынша қорытынды жоба.
ДҚБЖ: PostgreSQL 18. Деректер кезеңі: 2026 жыл (36 іс-шара).

## Жоба құрылымы

```
event-management-system/
├── README.md
├── docs/
│   ├── Technical_Documentation.docx  — №1 Техникалық құжаттама
│   ├── ERD_diagram.pdf               — №2 ER-диаграмма (pgAdmin)
│   └── Final_Business_Report.docx    — №7 Қорытынды бизнес-есеп
├── database/
│   ├── 01_create_tables.sql      — №3 Кестелер құрылымы (15 кесте, DDL)
│   └── 02_insert_data.sql        — №4 Тест деректері (INSERT INTO)
├── queries/
│   └── queries.sql               — №5 Аналитикалық сұраулар
├── screenshots/
│   └── Execution_Screenshots.pdf — №6 Сұраулардың скриншоттары
└── presentation/                 — №8 Презентация
```

## Іске қосу реті (pgAdmin)

1. `CREATE DATABASE event_management;`
2. `event_management` базасында Query Tool ашып, `database/01_create_tables.sql` орындау (F5).
3. `database/02_insert_data.sql` орындау (F5).
4. `queries/queries.sql` ішіндегі сұрауларды бір-бірлеп орындау.
   Соңғы бөлім (ALTER, UPDATE, DELETE, DROP) деректерді өзгертеді — оны ең соңында орындау керек.

## Деректер көлемі

event_categories 10, venues 12, halls 28, employees 30, sponsors 25, participants 280,
events 36, ticket_types 95, registrations 820, tickets 714, payments 676,
event_sponsors 85, event_expenses 205, event_staff 216, feedback 225.
