create or replace function check role_client_in_reservation
returns trigger as $$
declare
       user_role TEXT;
begin
    select role into user_role
    from users
    where new.user_id
    if user_role != 'client' then
        raise exception 'Une réservation doit être associée à un utilisateur ayant le rôle de client.';
    end if
end
$$ LANGUAGE plpgsql;

create trigger br01_check_client_role
before insert or update on reservations
for each row
execute function check role_client_in_reservation;
