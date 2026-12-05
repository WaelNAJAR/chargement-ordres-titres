CREATE DATABASE IF NOT EXISTS titres;
USE titres;

CREATE TABLE ordres (
  id INT PRIMARY KEY,
  date_ordre DATE NOT NULL,
  client VARCHAR(10) NOT NULL,
  code_titre CHAR(12) NOT NULL,
  sens VARCHAR(5) NOT NULL,
  quantite INT NOT NULL,
  prix DECIMAL(10,2) NOT NULL
);

CREATE VIEW positions AS
SELECT client, code_titre,
       SUM(CASE WHEN sens = 'ACHAT' THEN quantite ELSE -quantite END) AS position_nette
FROM ordres
GROUP BY client, code_titre;

DELIMITER //
CREATE PROCEDURE positions_client(IN p_client VARCHAR(10))
BEGIN
  SELECT * FROM positions WHERE client = p_client ORDER BY code_titre;
END //
DELIMITER ;
