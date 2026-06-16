-- ============================================================
-- Transfermarkt Football Analytics — Schema
-- Source: https://www.kaggle.com/datasets/davidcariboo/player-scores
-- Database: MySQL 8.0+
-- ============================================================

CREATE DATABASE IF NOT EXISTS transfermarkt;
USE transfermarkt;

-- ============================================================
-- COMPETITIONS
-- ============================================================
CREATE TABLE competitions (
    competition_id          VARCHAR(20)  PRIMARY KEY,
    competition_code        VARCHAR(100),
    name                    VARCHAR(100),
    sub_type                VARCHAR(50),
    type                    VARCHAR(50),
    country_id              INT,
    country_name            VARCHAR(100),
    domestic_league_code    VARCHAR(20),
    confederation           VARCHAR(50),
    total_clubs             INT,
    url                     VARCHAR(255)
);

-- ============================================================
-- CLUBS
-- ============================================================
CREATE TABLE clubs (
    club_id                 INT          PRIMARY KEY,
    club_code               VARCHAR(100),
    name                    VARCHAR(100),
    domestic_competition_id VARCHAR(20),
    total_market_value      BIGINT,
    squad_size              INT,
    average_age             FLOAT,
    foreigners_number       INT,
    foreigners_percentage   FLOAT,
    national_team_players   INT,
    stadium_name            VARCHAR(100),
    stadium_seats           INT,
    net_transfer_record     VARCHAR(50),
    coach_name              VARCHAR(100),
    last_season             INT,
    filename                VARCHAR(255),
    url                     VARCHAR(255)
);

-- ============================================================
-- PLAYERS
-- ============================================================
CREATE TABLE players (
    player_id                           INT          PRIMARY KEY,
    first_name                          VARCHAR(100),
    last_name                           VARCHAR(100),
    name                                VARCHAR(100),
    last_season                         INT,
    current_club_id                     INT,
    player_code                         VARCHAR(100),
    country_of_birth                    VARCHAR(100),
    city_of_birth                       VARCHAR(100),
    country_of_citizenship              VARCHAR(100),
    date_of_birth                       DATETIME,
    sub_position                        VARCHAR(100),
    position                            VARCHAR(50),
    foot                                VARCHAR(20),
    height_in_cm                        INT,
    contract_expiration_date            VARCHAR(50),
    agent_name                          VARCHAR(100),
    image_url                           VARCHAR(255),
    international_caps                  INT,
    international_goals                 INT,
    current_national_team_id            INT,
    url                                 VARCHAR(255),
    current_club_domestic_competition_id VARCHAR(20),
    current_club_name                   VARCHAR(100),
    market_value_in_eur                 BIGINT,
    highest_market_value_in_eur         BIGINT
);

-- ============================================================
-- TRANSFERS
-- ============================================================
CREATE TABLE transfers (
    player_id           INT,
    transfer_date       DATE,
    transfer_season     VARCHAR(20),
    from_club_id        INT,
    to_club_id          INT,
    from_club_name      VARCHAR(100),
    to_club_name        VARCHAR(100),
    transfer_fee        DECIMAL(15,3),
    market_value_in_eur DECIMAL(15,3),
    player_name         VARCHAR(100)
);

-- ============================================================
-- PLAYER VALUATIONS
-- ============================================================
CREATE TABLE player_valuations (
    player_id                           INT,
    date                                DATE,
    market_value_in_eur                 BIGINT,
    current_club_name                   VARCHAR(100),
    current_club_id                     INT,
    player_club_domestic_competition_id VARCHAR(20)
);

-- ============================================================
-- APPEARANCES
-- ============================================================
CREATE TABLE appearances (
    appearance_id           VARCHAR(50) PRIMARY KEY,
    game_id                 INT,
    player_id               INT,
    player_club_id          INT,
    player_current_club_id  INT,
    date                    DATE,
    player_name             VARCHAR(100),
    competition_id          VARCHAR(20),
    yellow_cards            INT,
    red_cards               INT,
    goals                   INT,
    assists                 INT,
    minutes_played          INT
);
