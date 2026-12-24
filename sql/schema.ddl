DROP SCHEMA IF EXISTS GameLSP CASCADE;
CREATE SCHEMA GameLSP;
SET SEARCH_PATH TO GameLSP;

CREATE TYPE sectionType AS ENUM ('quest', 'dialogue', 'ui', 'store_page');
CREATE TYPE taskType AS ENUM ('translation', 'review');
CREATE TYPE taskStatus AS ENUM ('not_started', 'in_progress', 'in_review', 'done');
CREATE TYPE proficiency AS ENUM ('beginner', 'intermediate', 'advanced', 'native');

CREATE TABLE Client (
	client_id SERIAL PRIMARY KEY,
	name varchar(25) NOT NULL,
	email varchar(254) NOT NULL UNIQUE
);

CREATE TABLE Game (
	game_id SERIAL PRIMARY KEY,
	title varchar(200) NOT NULL,
	release_date date NOT NULL,
	client_id integer NOT NULL REFERENCES Client (client_id)

);

CREATE TABLE GameSection (
	section_id SERIAL PRIMARY KEY,
	name varchar(50) NOT NULL,
	section_type sectionType NOT NULL,
	word_count integer NOT NULL DEFAULT 0 CHECK (word_count >=0),
	game_id integer NOT NULL REFERENCES Game (game_id) ON DELETE CASCADE
);

CREATE TABLE GlossaryTerm (
	term_id SERIAL PRIMARY KEY,
	original_term varchar(50) NOT NULL,
	game_id integer NOT NULL REFERENCES Game (game_id) ON DELETE CASCADE,
	UNIQUE (game_id, original_term)
);

CREATE TABLE Language (
	language_id SERIAL PRIMARY KEY,
	language_code varchar(15) NOT NULL UNIQUE,
	name varchar(50) NOT NULL,
	script varchar(50) NOT NULL
);

CREATE TABLE translator (
    translator_id SERIAL PRIMARY KEY,
    name text NOT NULL,
    email text NOT NULL UNIQUE,
    salary numeric(10, 2) NOT NULL CHECK (salary >= 0)
);

CREATE TABLE LocalizationTask (
	task_id SERIAL PRIMARY KEY,
	task_type taskType NOT NULL,
	status taskStatus NOT NULL,
	due_date date NOT NULL,
	section_id integer NOT NULL REFERENCES GameSection (section_id),
	language_id integer NOT NULL REFERENCES Language (language_id)
);

-- Translator (1, N) speaks Language (0, N)
CREATE TABLE speaks (
    translator_id integer NOT NULL REFERENCES translator (translator_id) ON DELETE CASCADE,
    language_id integer NOT NULL REFERENCES language (language_id),
    proficiency_level proficiency NOT NULL,
    PRIMARY KEY (translator_id, language_id)
);

-- Task (0, N) is assigned to Translator (0, N)
CREATE TABLE assigned_to (
    task_id integer NOT NULL REFERENCES LocalizationTask (task_id) ON DELETE CASCADE,
    translator_id integer NOT NULL REFERENCES translator (translator_id),
    PRIMARY KEY (task_id, translator_id)
);

-- Glossary term (0, N) is expressed in Language (0, N)
CREATE TABLE expressed_in (
    term_id integer NOT NULL REFERENCES glossaryTerm (term_id) ON DELETE CASCADE,
    language_id integer NOT NULL REFERENCES language (language_id),
    translated_term text NOT NULL,
    PRIMARY KEY (term_id, language_id)
);

-- Other constraints that were not expressed in the schema:
--   * every client has at least one game (Client 1,N)
--   * every game has at least one section (Game 1,N)
--   * every translator speaks at least one language (Translator 1,N)
--   * a task's assigned translator must speak the task's language
