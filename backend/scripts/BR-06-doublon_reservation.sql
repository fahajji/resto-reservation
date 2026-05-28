create or replace function check_table_double_booking()
    returns trigger as $$
declare
    v_res_datetime timestamp;
    v_res_status varchar;
    v_service_id int;
    v_conflict_exists boolean;
begin
    select datetime, status into v_res_datetime, v_res_status
    from reservations where id = new.reservation;

    if v_res_status = 'pending' then
        raise exception 'une réservation avec le statut en attente ne peut pas être associée à une table.';
    end if;

    select id into v_service_id
    from services
    where restaurant = (select restaurant from reservations where id = new.reservation)
      and day_of_week = extract(isodow from v_res_datetime)
      and v_res_datetime::time >= start_time
      and v_res_datetime::time <= end_time; -- 💡 Mis en '<=' comme pour la BR-04

    select exists (
        select 1
        from reservation_tables rt
                 join reservations r on rt.reservation = r.id
        where rt.table = new.table
          and rt.reservation != new.reservation
          and r.status in ('confirmed', 'completed')
          and date(r.datetime) = date(v_res_datetime)
          and r.datetime::time >= (select start_time from services where id = v_service_id)
          and r.datetime::time <= (select end_time from services where id = v_service_id)
    ) into v_conflict_exists;

    if v_conflict_exists then
        raise exception 'la table % est déjà occupée pour ce créneau.', new.table;
    end if;

    return new;
end;
$$ language plpgsql;

create trigger trigger_check_table_conflict
    before insert or update on reservation_tables
    for each row
execute function check_table_double_booking();