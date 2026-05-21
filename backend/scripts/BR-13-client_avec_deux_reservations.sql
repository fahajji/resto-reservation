create or replace function check_client_double_reservation()
    returns trigger as $$
declare
    v_exists boolean;
begin
    select exists (
        select 1
        from reservations r
                 join services s on s.restaurant = r.restaurant
        where r.client = new.client
          and r.id != new.id
          and r.status in ('pending', 'confirmed', 'completed')
          and extract(isodow from r.datetime) = extract(isodow from new.datetime)
          and r.datetime::time >= s.start_time
          and r.datetime::time < s.end_time
          and new.datetime::time >= s.start_time
          and new.datetime::time < s.end_time
    ) into v_exists;

    if v_exists then
        raise exception 'un client ne peut pas avoir deux réservations pour le même service le même jour.';
    end if;

    return new;
end;
$$ language plpgsql;

create trigger trigger_check_client_double_reservation
    before insert or update of datetime, client, status
    on reservations
    for each row
execute function check_client_double_reservation();