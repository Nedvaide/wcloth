-- Table catalogue de vêtements
CREATE TABLE IF NOT EXISTS clothes_catalogue (
    id          INT AUTO_INCREMENT PRIMARY KEY,
    article_id  VARCHAR(64) NOT NULL UNIQUE,   -- identifiant technique (ex: "hoodie_black_01")
    label       VARCHAR(128) NOT NULL,         -- nom affiché (ex: "Hoodie noir")
    gender      ENUM('m','f','u') DEFAULT 'u', -- m = male, f = female, u = unisexe
    category    ENUM('top','pants','shoes','acc','hat','mask','bag') NOT NULL,
    component   TINYINT UNSIGNED NOT NULL,     -- 11 = top, 4 = pants, etc.
    drawable    INT NOT NULL,                  -- index du modèle
    texture     INT NOT NULL DEFAULT 0,        -- index de variation
    palette     INT NOT NULL DEFAULT 0,
    price       INT NOT NULL DEFAULT 0,
    shop        VARCHAR(64) DEFAULT NULL,      -- optionnel: magasin lié
    is_active   TINYINT(1) NOT NULL DEFAULT 1  -- activer/désactiver l’article
);

-- Quelques exemples (à adapter à ton pack)
INSERT INTO clothes_catalogue (article_id, label, gender, category, component, drawable, texture, price, shop)
VALUES
('hoodie_black_01', 'Hoodie noir simple', 'u', 'top',   11, 15, 0, 450, 'suburban'),
('hoodie_white_01', 'Hoodie blanc',       'u', 'top',   11, 16, 0, 450, 'suburban'),
('jean_blue_01',    'Jean bleu',          'u', 'pants', 4,  10, 0, 350, 'suburban'),
('shoes_white_01',  'Basket blanches',    'u', 'shoes', 6,  5,  0, 250, 'suburban');
