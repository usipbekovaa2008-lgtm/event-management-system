DROP TABLE IF EXISTS feedback, event_staff, event_expenses, event_sponsors, payments, tickets, ticket_types,
    registrations, events, participants, sponsors, employees, halls, venues, event_categories CASCADE;

CREATE TABLE event_categories (
    category_id   SERIAL       PRIMARY KEY,
    category_name VARCHAR(60)  NOT NULL UNIQUE,
    description   TEXT,
    is_active     BOOLEAN      NOT NULL DEFAULT TRUE
);

CREATE TABLE venues (
    venue_id      SERIAL       PRIMARY KEY,
    venue_name    VARCHAR(120) NOT NULL UNIQUE,
    city          VARCHAR(60)  NOT NULL,
    address       VARCHAR(200) NOT NULL,
    total_capacity INT         NOT NULL CHECK (total_capacity > 0),
    contact_phone VARCHAR(20)  NOT NULL
);

CREATE TABLE halls (
    hall_id       SERIAL        PRIMARY KEY,
    venue_id      INT           NOT NULL REFERENCES venues(venue_id) ON DELETE CASCADE,
    hall_name     VARCHAR(80)   NOT NULL,
    hall_type     VARCHAR(20)   NOT NULL CHECK (hall_type IN ('Concert', 'Conference', 'Expo', 'Meeting')),
    capacity      INT           NOT NULL CHECK (capacity > 0),
    hourly_rate   NUMERIC(10,2) NOT NULL CHECK (hourly_rate >= 0),
    UNIQUE (venue_id, hall_name)
);

CREATE TABLE employees (
    employee_id   SERIAL        PRIMARY KEY,
    full_name     VARCHAR(120)  NOT NULL,
    email         VARCHAR(120)  NOT NULL UNIQUE,
    phone         VARCHAR(20)   NOT NULL UNIQUE,
    position      VARCHAR(30)   NOT NULL
                  CHECK (position IN ('Manager', 'Coordinator', 'Technician', 'Security', 'Marketing', 'Host')),
    salary        NUMERIC(12,2) NOT NULL CHECK (salary > 0),
    hired_at      DATE          NOT NULL,
    is_active     BOOLEAN       NOT NULL DEFAULT TRUE
);

CREATE TABLE sponsors (
    sponsor_id     SERIAL       PRIMARY KEY,
    company_name   VARCHAR(120) NOT NULL UNIQUE,
    industry       VARCHAR(60)  NOT NULL,
    contact_person VARCHAR(120) NOT NULL,
    email          VARCHAR(120) NOT NULL UNIQUE,
    phone          VARCHAR(20)  NOT NULL
);

CREATE TABLE participants (
    participant_id SERIAL       PRIMARY KEY,
    full_name      VARCHAR(120) NOT NULL,
    email          VARCHAR(120) NOT NULL UNIQUE,
    phone          VARCHAR(20)  NOT NULL UNIQUE,
    city           VARCHAR(60)  NOT NULL,
    birth_date     DATE,
    registered_at  DATE         NOT NULL DEFAULT CURRENT_DATE
);

CREATE TABLE events (
    event_id      SERIAL        PRIMARY KEY,
    category_id   INT           NOT NULL REFERENCES event_categories(category_id),
    hall_id       INT           NOT NULL REFERENCES halls(hall_id),
    manager_id    INT           NOT NULL REFERENCES employees(employee_id),
    event_name    VARCHAR(200)  NOT NULL,
    description   TEXT,
    start_at      TIMESTAMP     NOT NULL,
    end_at        TIMESTAMP     NOT NULL,
    status        VARCHAR(20)   NOT NULL DEFAULT 'Planned'
                  CHECK (status IN ('Planned', 'Open', 'Sold Out', 'Completed', 'Cancelled')),
    budget        NUMERIC(14,2) NOT NULL CHECK (budget >= 0),
    created_at    TIMESTAMP     NOT NULL DEFAULT CURRENT_TIMESTAMP,
    CHECK (end_at > start_at),
    CHECK (created_at < start_at)
);

CREATE TABLE ticket_types (
    ticket_type_id SERIAL        PRIMARY KEY,
    event_id       INT           NOT NULL REFERENCES events(event_id) ON DELETE CASCADE,
    type_name      VARCHAR(40)   NOT NULL,
    price          NUMERIC(10,2) NOT NULL CHECK (price >= 0),
    quota          INT           NOT NULL CHECK (quota > 0),
    sales_start    TIMESTAMP     NOT NULL,
    sales_end      TIMESTAMP     NOT NULL,
    UNIQUE (event_id, type_name),
    CHECK (sales_end > sales_start)
);

CREATE TABLE registrations (
    registration_id SERIAL      PRIMARY KEY,
    event_id        INT         NOT NULL REFERENCES events(event_id) ON DELETE CASCADE,
    participant_id  INT         NOT NULL REFERENCES participants(participant_id),
    role            VARCHAR(20) NOT NULL DEFAULT 'Attendee'
                    CHECK (role IN ('Attendee', 'Speaker', 'VIP Guest', 'Volunteer')),
    status          VARCHAR(20) NOT NULL DEFAULT 'Confirmed'
                    CHECK (status IN ('Confirmed', 'Attended', 'No Show', 'Cancelled')),
    registered_at   TIMESTAMP   NOT NULL DEFAULT CURRENT_TIMESTAMP,
    UNIQUE (event_id, participant_id)
);

CREATE TABLE tickets (
    ticket_id       SERIAL      PRIMARY KEY,
    ticket_type_id  INT         NOT NULL REFERENCES ticket_types(ticket_type_id),
    registration_id INT         NOT NULL UNIQUE REFERENCES registrations(registration_id) ON DELETE CASCADE,
    ticket_code     VARCHAR(20) NOT NULL UNIQUE,
    purchased_at    TIMESTAMP   NOT NULL,
    status          VARCHAR(20) NOT NULL DEFAULT 'Active'
                    CHECK (status IN ('Active', 'Used', 'Refunded'))
);

CREATE TABLE payments (
    payment_id     SERIAL        PRIMARY KEY,
    ticket_id      INT           NOT NULL UNIQUE REFERENCES tickets(ticket_id) ON DELETE CASCADE,
    amount         NUMERIC(10,2) NOT NULL CHECK (amount > 0),
    payment_method VARCHAR(20)   NOT NULL CHECK (payment_method IN ('Card', 'Kaspi', 'Cash', 'Bank Transfer')),
    status         VARCHAR(20)   NOT NULL DEFAULT 'Paid' CHECK (status IN ('Paid', 'Refunded')),
    paid_at        TIMESTAMP     NOT NULL
);

CREATE TABLE event_sponsors (
    event_id          INT           NOT NULL REFERENCES events(event_id) ON DELETE CASCADE,
    sponsor_id        INT           NOT NULL REFERENCES sponsors(sponsor_id),
    sponsorship_level VARCHAR(20)   NOT NULL CHECK (sponsorship_level IN ('Title', 'Gold', 'Silver', 'Bronze', 'Partner')),
    amount            NUMERIC(14,2) NOT NULL CHECK (amount > 0),
    contract_date     DATE          NOT NULL,
    PRIMARY KEY (event_id, sponsor_id)
);

CREATE TABLE event_expenses (
    expense_id    SERIAL        PRIMARY KEY,
    event_id      INT           NOT NULL REFERENCES events(event_id) ON DELETE CASCADE,
    expense_type  VARCHAR(30)   NOT NULL
                  CHECK (expense_type IN ('Venue Rent', 'Equipment', 'Marketing', 'Catering', 'Security', 'Artist Fee', 'Logistics', 'Printing')),
    amount        NUMERIC(12,2) NOT NULL CHECK (amount > 0),
    expense_date  DATE          NOT NULL,
    description   VARCHAR(200),
    approved_by   INT           NOT NULL REFERENCES employees(employee_id)
);

CREATE TABLE event_staff (
    event_id      INT          NOT NULL REFERENCES events(event_id) ON DELETE CASCADE,
    employee_id   INT          NOT NULL REFERENCES employees(employee_id),
    staff_role    VARCHAR(60)  NOT NULL,
    shift_hours   NUMERIC(4,1) NOT NULL CHECK (shift_hours > 0 AND shift_hours <= 24),
    PRIMARY KEY (event_id, employee_id)
);

CREATE TABLE feedback (
    feedback_id     SERIAL    PRIMARY KEY,
    registration_id INT       NOT NULL UNIQUE REFERENCES registrations(registration_id) ON DELETE CASCADE,
    rating          SMALLINT  NOT NULL CHECK (rating BETWEEN 1 AND 5),
    comment         TEXT,
    submitted_at    TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP
);

CREATE INDEX idx_halls_venue           ON halls (venue_id);
CREATE INDEX idx_events_category       ON events (category_id);
CREATE INDEX idx_events_hall           ON events (hall_id);
CREATE INDEX idx_events_start          ON events (start_at);
CREATE INDEX idx_ticket_types_event    ON ticket_types (event_id);
CREATE INDEX idx_registrations_event   ON registrations (event_id);
CREATE INDEX idx_registrations_part    ON registrations (participant_id);
CREATE INDEX idx_tickets_type          ON tickets (ticket_type_id);
CREATE INDEX idx_expenses_event        ON event_expenses (event_id);
CREATE INDEX idx_event_sponsors_sponsor ON event_sponsors (sponsor_id);
