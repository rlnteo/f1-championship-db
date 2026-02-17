--Triggers--
CREATE OR REPLACE FUNCTION calculate_points()
RETURNS TRIGGER AS $$
BEGIN
    NEW.points :=
        CASE NEW.position
            WHEN 1 THEN 25
            WHEN 2 THEN 18
            WHEN 3 THEN 15
            WHEN 4 THEN 12
            WHEN 5 THEN 10
            WHEN 6 THEN 8
            WHEN 7 THEN 6
            WHEN 8 THEN 4
            WHEN 9 THEN 2
            WHEN 10 THEN 1
            ELSE 0
        END;
    RETURN NEW;
END;
    $$ LANGUAGE plpgsql;

CREATE TRIGGER trg_calc_points
BEFORE INSERT OR UPDATE ON result
FOR EACH ROW
EXECUTE FUNCTION calculate_points();

CREATE OR REPLACE FUNCTION calc_sprint_points()
RETURNS TRIGGER AS $$
BEGIN
    NEW.points :=
        CASE NEW.position
            WHEN 1 THEN 8
            WHEN 2 THEN 7
            WHEN 3 THEN 6
            WHEN 4 THEN 5
            WHEN 5 THEN 4
            WHEN 6 THEN 3
            WHEN 7 THEN 2
            WHEN 8 THEN 1
            ELSE 0
        END;
    RETURN NEW;
END;
    $$LANGUAGE plpgsql;

CREATE TRIGGER trg_calc_sprint_points
BEFORE INSERT OR UPDATE ON  sprint_result
FOR EACH ROW
EXECUTE FUNCTION calc_sprint_points();

--Max 2 drivers per team
CREATE OR REPLACE FUNCTION enforce_two_drivers()
RETURNS TRIGGER AS $$
DECLARE cnt INT;
BEGIN
    SELECT COUNT(*) INTO cnt
    FROM driver_contract
    WHERE season_id = NEW.season_id
        AND team_id = NEW.team_id
        AND driver_id <> NEW.driver_id;

    IF cnt >= 2 THEN
        RAISE EXCEPTION 'Team already has 2 drivers in this season';
    END IF;
    RETURN NEW;
END;
    $$LANGUAGE plpgsql;

DROP TRIGGER IF EXISTS trg_two_drivers ON driver_contract;

CREATE TRIGGER trg_two_drivers
BEFORE INSERT OR UPDATE ON driver_contract
FOR EACH ROW
EXECUTE FUNCTION enforce_two_drivers();

--Validnost--
CREATE OR REPLACE FUNCTION validate_result_team_matches_contract()
RETURNS TRIGGER AS $$
DECLARE
    season_of_race INT;
    contract_team INT;

BEGIN
    SELECT season_id INTO season_of_race
    FROM race
    WHERE race_id = NEW.race_id;

    IF season_of_race IS NULL THEN
        RAISE EXCEPTION 'Race % does not exist', NEW.race_id;
    END IF;

    SELECT team_id INTO contract_team
    FROM driver_contract
    WHERE season_id = season_of_race
    AND driver_id = NEW.driver_id;

    IF contract_team IS NULL THEN
        RAISE EXCEPTION 'Result team_id % does not match contract team_id % for driver %  in season_id %',
            NEW.team_id, contract_team, NEW.driver_id, season_of_race;
    END IF;
    RETURN NEW;
END;
    $$LANGUAGE plpgsql;

DROP TRIGGER IF EXISTS trg_validate_result_team ON RESULT;

CREATE TRIGGER trg_validate_result_team
BEFORE INSERT OR UPDATE ON result
FOR EACH ROW
EXECUTE FUNCTION validate_result_team_matches_contract();

INSERT INTO season(year) VALUES (2026)
ON CONFLICT (year) DO NOTHING;
