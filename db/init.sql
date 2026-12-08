CREATE TABLE tickets (
    id integer GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    titel varchar(200) NOT NULL,
    beschreibung text,
    status varchar(20) NOT NULL DEFAULT 'offen'
        CHECK (status IN ('offen', 'erledigt')),
    erstellt_am timestamptz NOT NULL DEFAULT now()
);

INSERT INTO tickets (titel, beschreibung, status)
VALUES
    ('Drucker im Büro 2 druckt nicht', 'Der Drucker funktioniert nicht.', 'offen'),
    ('Laptop für neuen Mitarbeiter einrichten', 'Ein neuer Laptop wird benötigt.', 'offen'),
    ('VPN-Zugang für Homeoffice', 'Der VPN-Zugang wurde eingerichtet.', 'erledigt');
