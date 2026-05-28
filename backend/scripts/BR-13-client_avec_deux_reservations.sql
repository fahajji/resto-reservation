create or replace function check_client_double_reservation()
    returns trigger as $$
declare
    v_service_id int;
    v_exists boolean;
begin
    if new.status = 'cancelled' then
        return new;
    end if;

    select id into v_service_id
    from services
    where restaurant = new.restaurant
      and day_of_week = extract(isodow from new.datetime)
      and new.datetime::time >= start_time
      and new.datetime::time <= end_time;

    select exists (
        select 1
        from reservations r
        where r.client = new.client
          and r.id != coalesce(new.id, 0)
          and r.status in ('pending', 'confirmed', 'completed')
          and date(r.datetime) = date(new.datetime) -- Même jour calendaire
          -- L'ancienne réservation tombe-t-elle dans les horaires du même service ?
          and r.datetime::time >= (select start_time from services where id = v_service_id)
          and r.datetime::time <= (select end_time from services where id = v_service_id)
    ) into v_exists;

    if v_exists then
        raise exception 'un client ne peut pas avoir deux réservations pour le même service le même jour.';
    end if;

    return new;
end;
$$ language plpgsql;

drop trigger if exists trigger_check_client_double_reservation on reservations;
create trigger trigger_check_client_double_reservation
    before insert or update on reservations
    for each row
execute function check_client_double_reservation();