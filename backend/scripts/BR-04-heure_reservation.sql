create or replace function check_time_reservation()
    returns trigger as $$
declare
    v_day_week int;
    v_res_time time;
    v_service_id int;
begin
    if new.status = 'cancelled' then
        return new;
    end if;

    v_day_week := extract(isodow from new.datetime);
    v_res_time := new.datetime::time;

    select id into v_service_id
    from services
    where restaurant = new.restaurant
      and day_of_week = v_day_week
      and v_res_time >= start_time
      and v_res_time < end_time;

    if v_service_id is null then
        raise exception 'Il n''existe pas de service pour l''heure de réservation choisie';
    end if;

    if exists (
        select 1
        from reservations r
                 join services s on s.restaurant = r.restaurant
        where r.client = new.client
          and r.id <> coalesce(new.id, 0)
          and r.status in ('pending', 'confirmed', 'completed')
          and date(r.datetime) = date(new.datetime)
          and s.day_of_week = extract(isodow from r.datetime)
          and r.datetime::time >= s.start_time
          and r.datetime::time < s.end_time
          and s.id = v_service_id -- C'est exactement le même service
    ) then
        raise exception 'un client ne peut pas avoir deux réservations pour le même service le même jour.';
    end if;

    return new;
end;
$$ language plpgsql;

create trigger trigger_check_time_reservation
    before insert or update on reservations
    for each row execute function check_time_reservation();