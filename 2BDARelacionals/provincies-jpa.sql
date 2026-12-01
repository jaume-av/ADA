PRAGMA foreign_keys = ON;

BEGIN;

CREATE TABLE Pais (
    id INTEGER PRIMARY KEY AUTOINCREMENT,
    nom TEXT NOT NULL UNIQUE
);

CREATE TABLE Provincia (
    id INTEGER PRIMARY KEY AUTOINCREMENT,
    nom TEXT NOT NULL,
    pais_id INTEGER NOT NULL REFERENCES Pais(id),
    UNIQUE (pais_id, nom)
);

CREATE TABLE Ciutat (
    id INTEGER PRIMARY KEY AUTOINCREMENT,
    nom TEXT NOT NULL,
    poblacio INTEGER NOT NULL CHECK (poblacio >= 0),
    descripcio TEXT,
    imatge TEXT,
    provincia_id INTEGER NOT NULL REFERENCES Provincia(id),
    UNIQUE (provincia_id, nom)
);

CREATE TABLE FitxaTuristica (
    id INTEGER PRIMARY KEY AUTOINCREMENT,
    ciutat_id INTEGER NOT NULL UNIQUE REFERENCES Ciutat(id),
    lema TEXT NOT NULL,
    web TEXT
);

CREATE TABLE Franquicia (
    id INTEGER PRIMARY KEY AUTOINCREMENT,
    nomfranquicia TEXT NOT NULL UNIQUE,
    descripcio TEXT
);

-- Escenari A. La fila només identifica la parella.
CREATE TABLE CiutatFranquiciaDirecta (
    ciutat_id INTEGER NOT NULL REFERENCES Ciutat(id),
    franquicia_id INTEGER NOT NULL REFERENCES Franquicia(id),
    PRIMARY KEY (ciutat_id, franquicia_id)
);

-- Escenari B. La fila també guarda dades de l'obertura.
CREATE TABLE CiutatFranquicia (
    id INTEGER PRIMARY KEY AUTOINCREMENT,
    ciutat_id INTEGER NOT NULL REFERENCES Ciutat(id),
    franquicia_id INTEGER NOT NULL REFERENCES Franquicia(id),
    data_obertura TEXT NOT NULL,
    estat TEXT NOT NULL CHECK (estat IN ('ACTIVA', 'TANCADA')),
    UNIQUE (ciutat_id, franquicia_id)
);

INSERT INTO Pais (id, nom) VALUES (1, 'Espanya'), (2, 'Itàlia');

INSERT INTO Provincia (id, nom, pais_id) VALUES
    (1, 'València', 1), (2, 'Granada', 1), (3, 'Roma', 2);

-- Les xifres de població són dades de prova.
INSERT INTO Ciutat (id, nom, poblacio, provincia_id) VALUES
    (1, 'València', 800000, 1), (2, 'Gandia', 80000, 1),
    (3, 'Granada', 230000, 2), (4, 'Roma', 2750000, 3);

INSERT INTO FitxaTuristica (id, ciutat_id, lema, web) VALUES
    (1, 1, 'Una ciutat oberta a la mar', NULL),
    (2, 4, 'Descobrix la ciutat eterna', NULL);

INSERT INTO Franquicia (id, nomfranquicia, descripcio) VALUES
    (1, 'Cafés del Món', 'Cafeteries'),
    (2, 'Llibres Oberts', 'Llibreries');

INSERT INTO CiutatFranquiciaDirecta (ciutat_id, franquicia_id) VALUES
    (1, 1), (1, 2), (2, 1);

INSERT INTO CiutatFranquicia (ciutat_id, franquicia_id, data_obertura, estat) VALUES
    (1, 1, '2024-03-05', 'ACTIVA'),
    (1, 2, '2025-01-15', 'ACTIVA'),
    (2, 1, '2023-06-10', 'TANCADA');

COMMIT;
