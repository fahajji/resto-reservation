create or replace function check_reservation_client_role()
    returns trigger as $$
begin
    if exists (
        select 1
        from reservations r
                 join users u on r.client = u.id
        where u.role != 'client'
    ) then
        raise exception 'BR-01 : une réservation doit être associée à un utilisateur ayant le rôle de client.';
    end if;

    return null;
end;
$$ language plpgsql security definer;


drop trigger if exists trigger_br01_validate_reservation on reservations;
create trigger trigger_br01_validate_reservation
    after insert or update of client on reservations
    for each row
execute function check_reservation_client_role();

drop trigger if exists trigger_br01_validate_user_role on users;
create trigger trigger_br01_validate_user_role
    after update of role on users
    for each row
execute function check_reservation_client_role();