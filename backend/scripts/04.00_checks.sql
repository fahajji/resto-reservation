set search_path to public;

-- ============================================================================
-- 1. CONTRAINTES DE LA TABLE : users
-- ============================================================================

-- Vérification du nom complet (min 3 caractères après trim)
alter table users
    add constraint users_full_name_min_length
        check (length(trim(full_name)) >= 3);

-- Vérification de la longueur du mot de passe (min 8 caractères)
alter table users
    add constraint user_password_length
        check (length(password) >= 8);

-- Vérification du contenu du mot de passe (via une regex SIMILAR TO)
alter table users
    add constraint user_password_complexity
        check (
            password similar to '%[0-9]%' and                       -- Au moins un chiffre
            password similar to '%[A-Z]%' and                       -- Au moins une majuscule
            password similar to '%[a-z]%' and                       -- Au moins une minuscule
            password similar to '%[,;.:!?/$%&@#.]%'                 -- Au moins un caractère spécial
            );


-- ============================================================================
-- 2. CONTRAINTES DE LA TABLE : restaurants
-- ============================================================================

-- Nom du restaurant (min 5 car. après trim)
alter table restaurants
    add constraint restaurants_name_min_length
        check (length(trim(name)) >= 5);

-- Adresse du restaurant (min 5 car. après trim)
alter table restaurants
    add constraint restaurants_address_min_length
        check (length(trim(address)) >= 5);

-- Nom de la ville (min 3 car. après trim)
alter table restaurants
    add constraint restaurants_city_min_length
        check (length(trim(city)) >= 3);


-- ============================================================================
-- 3. CONTRAINTES DE LA TABLE : services
-- ============================================================================

-- Suppression préventive pour éviter les erreurs de doublons si tu réexécutes le script
alter table services drop constraint if exists chk_service_duration_min_1h;

-- Validation de la durée du service (min 1 heure entre l'ouverture et la fermeture)
alter table services
    add constraint chk_service_duration_min_1h
        check (end_time - start_time >= interval '1 hour');