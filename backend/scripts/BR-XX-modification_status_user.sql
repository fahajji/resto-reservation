create or replace function check_update_role()
    returns trigger as $$
begin
    if old.role = 'client' and new.role = 'manager' then
        if exists(
            select 1
            from reservations
            where client = new.id) then
            raise exception 'BR-XX: Impossible de changer le role de l''utilisateur, il a une réservation avec le role de client';
        end if;
    end if;

    return new;
end;
$$ language plpgsql;


create trigger trigger_check_update_role
    before update on users
    for each row
execute function check_update_role();