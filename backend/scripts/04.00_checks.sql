set search_path to public;

/* Table USERS */

-- check full name length 
alter table USERS -- vs code met USERS en maj mais intellij laisse ne min, est-ce que ca change quelque chose? Ask teacher or check it out --
    drop constraint if exists users_full_name_min_length
    add constraint users_full_name_min_length
    check (length(full_name) >= 3);


-- check password length (min 8)
alter table users 
    drop constraint if exists user_password_length
    add constraint user_password_length 
    check (length(password) >= 8);


-- check password content (chiffre, maj, min, caractère spec parmis ,;.:!?/$%&@#)
alter table users
    drop constraint if exists users_password_content
    add constraint users_password_content
    check (
        password ~ '[0-9]'
        and password ~ '[A-Z]'
        and password ~ '[a-z]'
        and password ~ '[,;.:!?/$%&@#]'
    );


/* Table RESTAURANTS */
--done in 03_tables and data mais à vérifier

/* Table RESERVATIONS  */

-- check nbr de guests : strictement positif
alter table reservations
    drop constraint if exists reservations_positive_guests
    add constraint reservations_positive_guests
    check (number_of_guests > 0);

-- check special requests : soit null soit  min 10 caractères après trim
alter table reservations
    drop constraint if exists reservations_special_requests_min_length
    add constraint reservations_special_requests_min_length
    check (special_requests is null or length(trim(special_requests)) >= 10);

-- check status : valeurs autorisées (on check aussi dans enum, on garde pour double sécurité?? voir avec binome)
alter table reservations
    drop constraint if exists reservations_status_values
    add constraint reservations_status_values
    check (status in ('pending', 'confirmed', 'cancelled', 'completed'));




/* Table TABLES  */

-- check table number : strictement positif
alter table tables
    drop constraint if exists tables_positive_number
    add constraint tables_positive_number
    check (table_number > 0);

-- check capacity : strictement positif
alter table tables
    drop constraint if exists tables_positive_capacity
    add constraint tables_positive_capacity
    check (capacity > 0);






/* Table SERVICES */


-- check day_of_week : entre 1/lundi et 7/dimanche
alter table services
drop constraint if exists services_day_of_week_range
    add constraint services_day_of_week_range
    check (day_of_week >= 1 and day_of_week <= 7);

-- check end_time > start_time + au moins 1 heure
alter table services
    drop constraint if exists services_end_after_start_plus_one_hour
    add constraint services_end_after_start_plus_one_hour
    check (end_time > start_time + interval '1 hour');


