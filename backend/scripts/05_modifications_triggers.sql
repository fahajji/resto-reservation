


-- Empêcher modification du restaurant d'une reservaiton

create or replace function check_no_update_restaurant_in_reservation()
    returns trigger as $$
begin
    if old.restaurant != new.restaurant then
        raise exception 'le restaurant d''une réservation ne peut pas être modifié.';
end if;
return new;
end;
$$ language plpgsql;

create trigger trigger_no_update_restaurant_in_reservation
    before update of restaurant on reservations
    for each row
    execute function check_no_update_restaurant_in_reservation();


-- Empêcher la modification du client d'une réservation


create or replace function check_no_update_client_in_reservation()
    returns trigger as $$
begin
    if old.client != new.client then
        raise exception 'le client d''une réservation ne peut pas être modifié.';
end if;
return new;
end;
$$ language plpgsql;

create trigger trigger_no_update_client_in_reservation
    before update of client on reservations
    for each row
    execute function check_no_update_client_in_reservation();



-- Empêcher la modification du rôle d'un utilisateur

create or replace function check_no_update_user_role()
    returns trigger as $$
begin
    if old.role != new.role then
        raise exception 'le rôle d''un utilisateur ne peut pas être modifié.';
end if;
return new;
end;
$$ language plpgsql;

create trigger trigger_no_update_user_role
    before update of role on users
    for each row
    execute function check_no_update_user_role();


-- Empêcher la modification du restaurant d'une table

create or replace function check_no_update_restaurant_in_table()
    returns trigger as $$
begin
    if old.restaurant != new.restaurant then
        raise exception 'le restaurant d''une table ne peut pas être modifié.';
end if;
return new;
end;
$$ language plpgsql;

create trigger trigger_no_update_restaurant_in_table
    before update of restaurant on tables
    for each row
    execute function check_no_update_restaurant_in_table();


-- Empêcher la modification du restaurant d'un service

create or replace function check_no_update_restaurant_in_service()
    returns trigger as $$
begin
    if old.restaurant != new.restaurant then
        raise exception 'le restaurant d''un service ne peut pas être modifié.';
end if;
return new;
end;
$$ language plpgsql;

create trigger trigger_no_update_restaurant_in_service
    before update of restaurant on services
    for each row
    execute function check_no_update_restaurant_in_service();