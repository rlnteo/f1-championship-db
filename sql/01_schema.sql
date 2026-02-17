--CLEAN DROP--
DROP TABLE IF EXISTS lap CASCADE;
DROP TABLE IF EXISTS result CASCADE;
DROP TABLE IF EXISTS driver_contract CASCADE;
DROP TABLE IF EXISTS race CASCADE;
DROP TABLE IF EXISTS circuit CASCADE;
DROP TABLE IF EXISTS season CASCADE;
DROP TABLE IF EXISTS team CASCADE;
DROP TABLE IF EXISTS driver CASCADE;

--TABLES--
CREATE TABLE driver(
    driver_id SERIAL PRIMARY KEY,
    first_name VARCHAR(50) NOT NULL,
    last_name VARCHAR(50) NOT NULL,
    birth_date DATE,
    nationality VARCHAR(50),
    UNIQUE (first_name, last_name, birth_date)
);

CREATE TABLE team(
    team_id SERIAL PRIMARY KEY,
    name VARCHAR(100) NOT NULL,
    country VARCHAR(50) NOT NULL,
    founded_year INT CHECK(founded_year BETWEEN 1950 AND 2100),
    team_principal VARCHAR(100)
);

CREATE TABLE season(
    season_id SERIAL PRIMARY KEY,
    year INT NOT NULL UNIQUE CHECK(year >= 1950)
);

CREATE TABLE driver_contract(
    season_id INT NOT NULL REFERENCES season(season_id) ON DELETE CASCADE,
    driver_id INT NOT NULL REFERENCES driver(driver_id) ON DELETE CASCADE,
    team_id INT NOT NULL REFERENCES team(team_id) ON DELETE CASCADE,
    car_number INT CHECK (car_number BETWEEN 1 AND 99),
    PRIMARY KEY (season_id, driver_id),
    UNIQUE (season_id, team_id, car_number)
);

CREATE TABLE circuit(
    circuit_id SERIAL PRIMARY KEY,
    name VARCHAR(100) NOT NULL UNIQUE,
    country VARCHAR(50) NOT NULL,
    length_km NUMERIC(5, 3) CHECK (length_km > 0)
);

CREATE TABLE race(
    race_id SERIAL PRIMARY KEY,
    season_id INT NOT NULL REFERENCES season(season_id) ON DELETE CASCADE,
    circuit_id INT NOT NULL REFERENCES circuit(circuit_id),
    name VARCHAR(120) NOT NULL,
    race_date DATE NOT NULL,
    round INT NOT NULL CHECK(round > 0),
    UNIQUE (season_id, round)
);

CREATE TABLE result(
    race_id INT NOT NULL REFERENCES race(race_id) ON DELETE CASCADE,
    driver_id INT NOT NULL REFERENCES driver(driver_id) ON DELETE CASCADE,
    team_id INT NOT NULL REFERENCES team(team_id) ON DELETE CASCADE,
    position INT CHECK(position >= 1),
    points NUMERIC(4,1) DEFAULT 0 CHECK (points >= 0),
    status VARCHAR(30) NOT NULL DEFAULT 'Finished',
    total_time_ms BIGINT CHECK (total_time_ms > 0),
    PRIMARY KEY (race_id, driver_id),
    UNIQUE (race_id, position)
);

CREATE TABLE lap (
    lap_id SERIAL PRIMARY KEY,
    race_id INT REFERENCES race(race_id) ON DELETE CASCADE,
    driver_id INT REFERENCES driver(driver_id) ON DELETE CASCADE,
    lap_number INT NOT NULL CHECK (lap_number > 0),
    lap_time_ms INT NOT NULL CHECK (lap_time_ms > 0),
    UNIQUE (race_id, driver_id, lap_number)
);

CREATE TABLE pit_stop(
    pit_stop_id SERIAL PRIMARY KEY,
    race_id INT NOT NULL REFERENCES race(race_id) ON DELETE CASCADE ,
    driver_id INT NOT NULL REFERENCES driver(driver_id) ON DELETE CASCADE,
    stop_number INT NOT NULL CHECK (stop_number > 0),
    lap_number INT NOT NULL CHECK (lap_number > 0),
    duration_ms INT NOT NULL CHECK (duration_ms > 0),
    UNIQUE (race_id, driver_id, stop_number)
);

CREATE TABLE qualifying(
    race_id INT NOT NULL REFERENCES race(race_id) ON DELETE CASCADE,
    driver_id INT NOT NULL REFERENCES driver(driver_id) ON DELETE CASCADE,
    team_id INT NOT NULL REFERENCES team(team_id) ON DELETE CASCADE,
    q1_ms INT CHECK (q1_ms > 0),
    q2_ms INT CHECK (q2_ms > 0),
    q3_ms INT CHECK (q3_ms > 0),
    grid_pos INT CHECK (grid_pos > 0),
    PRIMARY KEY (race_id, driver_id),
    UNIQUE (race_id, grid_pos)
);

CREATE TABLE penalty(
    penalty_id SERIAL PRIMARY KEY,
    race_id INT NOT NULL REFERENCES race(race_id) ON DELETE CASCADE,
    driver_id INT NOT NULL REFERENCES driver(driver_id) ON DELETE CASCADE,
    team_id INT NOT NULL REFERENCES team(team_id) ON DELETE CASCADE,
    type VARCHAR(10) NOT NULL CHECK (type IN ('TIME', 'GRID', 'POINTS', 'DSQ')),
    seconds INT CHECK (seconds >= 0),       --TIME penalties
    grid_places INT CHECK (grid_places >= 0), --GRID penalties
    points INT CHECK (points >= 0), --POINTS penalties
    reason VARCHAR(500),
    issued_at TIMESTAMP NOT NULL DEFAULT NOW()
);

CREATE TABLE sprint_result(
    race_id INT NOT NULL REFERENCES race(race_id) ON DELETE CASCADE,
    driver_id INT NOT NULL REFERENCES driver(driver_id) ON DELETE CASCADE,
    team_id INT NOT NULL REFERENCES team(team_id) ON DELETE CASCADE,
    position INT CHECK (position >= 1),
    points NUMERIC(4, 1) DEFAULT 0 CHECK (points >= 0),
    status VARCHAR(30) NOT NULL DEFAULT 'Finished',
    PRIMARY KEY (race_id, driver_id),
    UNIQUE (race_id, position)
);
