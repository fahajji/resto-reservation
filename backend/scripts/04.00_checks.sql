set search_path to public;

/* Table USERS */

-- check full name length 
alter table USERS -- vs code met USERS en maj mais intellij laisse ne min, est-ce que ca change quelque chose? Ask teacher or check it out --
    add constraint users_full_name_min_length
    check (length(full_name) >= 3);


-- check password_length (min 8)
alter table users 
    add constraint user_password_length 
    check (length(passwprd) >= 8);


-- check password_content (chiffre, maj, min, caractère spec parmis ,;.:!?/$%&@#)



/* Table Restaurants */

-- check resto name length 
alter table restaurants 
    add constraint restaurants_name_min_length
        check (length(name) >= 5);


-- check resto adress (min 5)
alter table restaurants 
    add constraint restaurants_address_min_length 
  check (length(address) >= 5);


-- check ville du resto (min 3)

alter table restaurants 
    add constraint restaurants_city_min_length 
  check (length(address) >= 3);