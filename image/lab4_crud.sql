-- =====================================================
-- Lab 4 – CRUD et Transactions pour la base bibliotheque
-- Fichier : lab4_crud.sql
-- =====================================================

-- ==============================
-- Connexion à la base (à lancer manuellement)
-- ==============================
USE bibliotheque;

-- ==============================
-- 1. INSERT : création de données
-- ==============================

-- Ajouter des auteurs
INSERT INTO auteur (nom) VALUES 
  ('Victor Hugo'),
  ('George Orwell'),
  ('Jane Austen');

-- Ajouter des ouvrages (vérifier auteur_id au préalable)
INSERT INTO ouvrage (titre, disponible, auteur_id) VALUES
  ('Les Misérables', TRUE, 1),
  ('1984', FALSE, 2),
  ('Pride and Prejudice', TRUE, 3);

-- Ajouter des abonnés
INSERT INTO abonne (nom, email) VALUES
  ('Karim', 'karim@mail.com'),
  ('Lucie', 'lucie@mail.com');

-- Ajouter un emprunt
INSERT INTO emprunt (ouvrage_id, abonne_id, date_debut) VALUES
  (2, 1, '2025-06-18');

-- Vérification
SELECT * FROM auteur;
SELECT * FROM ouvrage;
SELECT * FROM abonne;
SELECT * FROM emprunt;

-- ==============================
-- 2. UPDATE : modification de données
-- ==============================

-- Marquer un ouvrage comme indisponible
UPDATE ouvrage
SET disponible = FALSE
WHERE titre = 'Les Misérables';

-- Mettre à jour l'email d'un abonné
UPDATE abonne
SET email = 'karim.new@mail.com'
WHERE nom = 'Karim';

-- Clôturer un emprunt
UPDATE emprunt
SET date_fin = CURDATE()
WHERE ouvrage_id = 2 AND abonne_id = 1;

-- Vérification après update
SELECT * FROM ouvrage;
SELECT * FROM abonne;
SELECT * FROM emprunt;

-- ==============================
-- 3. DELETE : suppression
-- ==============================

-- Supprimer un auteur (cascade sur ses ouvrages)
DELETE FROM auteur WHERE nom = 'George Orwell';

-- Supprimer un ouvrage emprunté (échoue si emprunt non clôturé)
DELETE FROM ouvrage WHERE id = 2;

-- Supprimer un abonné
DELETE FROM abonne WHERE nom = 'Lucie';

-- Vérification après delete
SELECT * FROM auteur;
SELECT * FROM ouvrage;
SELECT * FROM abonne;
SELECT * FROM emprunt;

-- ==============================
-- 4. TRANSACTIONS : opérations atomiques
-- ==============================

-- Début transaction
START TRANSACTION;

-- Ajouter un abonné et créer un emprunt
INSERT INTO abonne (nom, email) VALUES ('Samir', 'samir@mail.com');
INSERT INTO emprunt (ouvrage_id, abonne_id, date_debut) 
VALUES (3, LAST_INSERT_ID(), '2025-06-19');

-- Valider la transaction
COMMIT;

-- ==============================
-- 5. SELECT / filtrage / jointures
-- ==============================

-- Ouvrages disponibles
SELECT titre FROM ouvrage WHERE disponible = TRUE;

-- Abonnés Gmail
SELECT nom, email FROM abonne WHERE email LIKE '%@gmail.com';

-- Emprunts en cours
SELECT * FROM emprunt WHERE date_fin IS NULL;

-- Nom de l'abonné + titre de l'ouvrage
SELECT a.nom AS abonne, o.titre AS ouvrage
FROM emprunt e
JOIN abonne a ON e.abonne_id = a.id
JOIN ouvrage o ON e.ouvrage_id = o.id;

-- Nombre d'emprunts par abonné
SELECT a.nom AS abonne, COUNT(*) AS nb_emprunts
FROM emprunt e
JOIN abonne a ON e.abonne_id = a.id
GROUP BY a.nom;

-- ==============================
-- 6. Exercices complémentaires
-- ==============================

-- Mettre à jour la disponibilité d'un ouvrage
UPDATE ouvrage SET disponible = FALSE WHERE titre = 'Pride and Prejudice';

-- Supprimer les emprunts terminés avant le 1er janvier 2025
DELETE FROM emprunt WHERE date_fin IS NOT NULL AND date_fin < '2025-01-01';

-- Clôturer un emprunt aujourd'hui
UPDATE emprunt SET date_fin = CURDATE() WHERE ouvrage_id = 3 AND abonne_id = 3;

-- Transaction avancée : ajouter un abonné + 2 emprunts
START TRANSACTION;
INSERT INTO abonne (nom, email) VALUES ('Amine', 'amine@mail.com');
INSERT INTO emprunt (ouvrage_id, abonne_id, date_debut) VALUES (1, LAST_INSERT_ID(), '2025-06-20');
INSERT INTO emprunt (ouvrage_id, abonne_id, date_debut) VALUES (3, LAST_INSERT_ID(), '2025-06-21');
COMMIT;

-- Fin du script
