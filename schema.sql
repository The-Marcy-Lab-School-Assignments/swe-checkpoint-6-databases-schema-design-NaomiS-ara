-- schema.sql
-- Checkpoint: Schema Design
--
-- Scenario: A cooking platform where chefs publish recipes.
--   - Chefs have a name, hometown, and specialty cuisine.
--   - Each chef can author many recipes.
--   - Each recipe has a title, description, and cook time in minutes.
--   - Recipes use ingredients. An ingredient has a name and a unit (e.g. 'cups', 'grams').
--   - A single recipe uses many ingredients, and the same ingredient can appear
--     in many different recipes. The association also stores the quantity used.
--
-- Your task:
--   Part 1 — Design the schema. Write DROP, CREATE, and INSERT statements below.
--   Part 2 — Write SQL queries to answer the 5 questions at the bottom of this file.
--
-- Run your file to verify it works without errors:
--   Mac:     psql -f schema.sql
--   Windows: sudo -u postgres psql -f schema.sql
--
-- Run it a second time to confirm it still works cleanly.

-- ============================================================
-- Step 1: Create the database and connect to it
-- ============================================================

DROP DATABASE IF EXISTS cooking_db;
CREATE DATABASE cooking_db;
\c cooking_db

-- ============================================================
-- Step 2: Drop tables in reverse dependency order
-- (most dependent first, so foreign key constraints aren't violated)
-- ============================================================
DROP TABLE IF EXISTS recipe_ingredients;
DROP TABLE IF EXISTS recipes;
DROP TABLE IF EXISTS ingredients;
DROP TABLE IF EXISTS chefs;


-- ============================================================
-- Step 3: Create tables in dependency order
-- (parent tables first, then tables that reference them)
--
-- Requirements:
--   [ ] Every table has a SERIAL PRIMARY KEY named after the table (e.g. chef_id)
--   [ ] All columns have appropriate data types
--   [ ] Foreign key columns use REFERENCES other_table(other_table_id)
--   [ ] The association table has UNIQUE (col1, col2) on its two foreign key columns
--   [ ] At least two columns across the schema have NOT NULL constraints
-- ============================================================
CREATE TABLE chefs (
    chef_id      SERIAL PRIMARY KEY,
    name         VARCHAR(100) NOT NULL,
    hometown     VARCHAR(100) NOT NULL,
    cuisine      VARCHAR(100)
);

CREATE TABLE recipes (
    recipe_id   SERIAL PRIMARY KEY,
    chef_id     INTEGER NOT NULL REFERENCES chefs(chef_id),
    title       VARCHAR(150) NOT NULL,
    description TEXT,
    cook_time   INTEGER  -- in minutes
);

CREATE TABLE ingredients (
    ingredient_id   SERIAL PRIMARY KEY,
    name            VARCHAR(100) NOT NULL,
    unit            VARCHAR(50)  NOT NULL
);


-- Association table: many-to-many between recipes and ingredients
CREATE TABLE recipe_ingredients (
    recipe_ingredient_id    SERIAL PRIMARY KEY,
    recipe_id               INTEGER NOT NULL REFERENCES recipes(recipe_id),
    ingredient_id           INTEGER NOT NULL REFERENCES ingredients(ingredient_id),
    quantity                NUMERIC(10, 2) NOT NULL,
    UNIQUE (recipe_id, ingredient_id)
);
 
-- ============================================================
-- Step 4: Seed each table with at least 3 rows of realistic data
-- ============================================================

 
INSERT INTO chefs (name, hometown, cuisine) VALUES
    ('Sofia Reyes',  'Mexico City, Mexico',   'Mexican'),
    ('James Park',   'Seoul, South Korea',    'Korean'),
    ('Lena Bauer',   'Munich, Germany',       'German');
 
INSERT INTO recipes (chef_id, title, description, cook_time) VALUES
    (1, 'Garlic Pasta',  'A simple, rich pasta with plenty of garlic and olive oil.',    20),
    (2, 'Fried Rice',    'Classic Korean-style fried rice with egg and soy sauce.',      15),
    (1, 'Tomato Soup',   'Smooth, hearty tomato soup simmered with onion and broth.',    35),
    (3, 'Jollof Rice',   'West-African-inspired spiced rice cooked in tomato sauce.',    45),
    (2, 'Kimchi Stew',   'Spicy, warming stew built on a base of fermented kimchi.',     30),
    (3, 'Lentil Curry',  'Creamy red-lentil curry with warm spices and coconut milk.',   40);
 
INSERT INTO ingredients (name, unit) VALUES
    ('pasta',           'ounces'),
    ('garlic',          'cloves'),
    ('olive oil',       'tablespoons'),
    ('rice',            'cups'),
    ('eggs',            'whole'),
    ('soy sauce',       'tablespoons'),
    ('tomatoes',        'whole'),
    ('onion',           'whole'),
    ('chicken broth',   'cups'),
    ('kimchi',          'cups'),
    ('red lentils',     'cups'),
    ('coconut milk',    'cups'),
    ('ginger',          'teaspoons'),
    ('vegetable broth', 'cups');
 
-- recipe_id 1  → Garlic Pasta
INSERT INTO recipe_ingredients (recipe_id, ingredient_id, quantity) VALUES
    (1, 1,  8),   -- pasta        8 oz
    (1, 2,  4),   -- garlic       4 cloves
    (1, 3,  3);   -- olive oil    3 tbsp
 
-- recipe_id 2  → Fried Rice
INSERT INTO recipe_ingredients (recipe_id, ingredient_id, quantity) VALUES
    (2, 4,  2),   -- rice         2 cups
    (2, 5,  2),   -- eggs         2 whole
    (2, 6,  2);   -- soy sauce    2 tbsp
 
-- recipe_id 3  → Tomato Soup
INSERT INTO recipe_ingredients (recipe_id, ingredient_id, quantity) VALUES
    (3, 7,  4),   -- tomatoes     4 whole
    (3, 8,  1),   -- onion        1 whole
    (3, 9,  2);   -- chicken broth 2 cups
 
-- recipe_id 4  → Jollof Rice  (reuses rice, tomatoes, onion, chicken broth)
INSERT INTO recipe_ingredients (recipe_id, ingredient_id, quantity) VALUES
    (4, 4,  3),   -- rice         3 cups
    (4, 7,  5),   -- tomatoes     5 whole
    (4, 8,  2),   -- onion        2 whole
    (4, 9,  2),   -- chicken broth 2 cups
    (4, 13, 1);   -- ginger       1 tsp
 
-- recipe_id 5  → Kimchi Stew  (reuses garlic, soy sauce, onion)
INSERT INTO recipe_ingredients (recipe_id, ingredient_id, quantity) VALUES
    (5, 10, 2),   -- kimchi       2 cups
    (5, 8,  1),   -- onion        1 whole
    (5, 2,  3),   -- garlic       3 cloves
    (5, 6,  2);   -- soy sauce    2 tbsp
 
-- recipe_id 6  → Lentil Curry  (reuses garlic, onion, ginger)
INSERT INTO recipe_ingredients (recipe_id, ingredient_id, quantity) VALUES
    (6, 11, 2),   -- red lentils  2 cups
    (6, 12, 1),   -- coconut milk 1 cup
    (6, 8,  1),   -- onion        1 whole
    (6, 2,  4),   -- garlic       4 cloves
    (6, 13, 2),   -- ginger       2 tsp
    (6, 14, 2);   -- veg broth    2 cups

-- ============================================================
-- Step 5: Write queries to answer each question below
-- ============================================================

-- Question 1:
-- What recipes has the chef named 'Marcus Samuelsson' authored?
-- Show the recipe title and cook time in minutes.
SELECT
    r.title,
    r.cook_time
FROM recipes r
JOIN chefs c ON r.chef_id = c.chef_id
WHERE c.name = 'Sofia Reyes';

-- Question 2:
-- What ingredients does the recipe titled 'Jollof Rice' use?
-- Show the ingredient name, unit, and quantity.
SELECT
    i.name,
    i.unit,
    ri.quantity
FROM recipe_ingredients ri
JOIN recipes     r ON ri.recipe_id     = r.recipe_id
JOIN ingredients i ON ri.ingredient_id = i.ingredient_id
WHERE r.title = 'Jollof Rice';

-- Question 3:
-- How many recipes has each chef authored?
-- Show the chef's name and their recipe count.
-- Order by recipe count from highest to lowest.
SELECT
    c.name,
    COUNT(r.recipe_id) AS recipe_count
FROM chefs c
LEFT JOIN recipes r ON c.chef_id = r.chef_id
GROUP BY c.chef_id, c.name
ORDER BY recipe_count DESC;

-- Question 4:
-- Which ingredients are used in more than 3 recipes?
-- Show the ingredient name and the number of recipes it appears in.
SELECT
    i.name,
    COUNT(ri.recipe_id) AS recipe_count
FROM ingredients i
JOIN recipe_ingredients ri ON i.ingredient_id = ri.ingredient_id
GROUP BY i.ingredient_id, i.name
HAVING COUNT(ri.recipe_id) > 3;
 