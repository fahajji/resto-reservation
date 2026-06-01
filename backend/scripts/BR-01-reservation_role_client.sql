create or replace function role_client_in_reservation()
returns trigger as $$
declare
       v_user_role text;
begin
    select role into v_user_role
    from users
    where id = new.client;

    if v_user_role is null or v_user_role != 'client' then
        raise exception 'BR-01 : Une réservation doit être associée à un utilisateur ayant le rôle de client.';
    end if;
    return new;
end
$$ language plpgsql;

create trigger trigger_check_client_role
before insert or update on reservations
for each row
execute function role_client_in_reservation();
