create or replace function check_table_double_booking()
    returns trigger as $$
declare
    v_res_datetime timestamp;
    v_res_status status_type;
    v_conflict_exists boolean;
begin
    select datetime, status into v_res_datetime, v_res_status
    from reservations
    where id = new.reservation;

    if v_res_status not in ('confirmed', 'completed') then
        return new;
    end if;

    select exists (
        select 1
        from reservation_tables rt
                 join reservations r on rt.reservation = r.id
        where rt."table" = new."table"
          and rt.reservation != new.reservation
          and r.status in ('confirmed', 'completed')
          and r.datetime::date = v_res_datetime::date
          and abs(extract(epoch from (r.datetime - v_res_datetime)) / 60) < 120
    ) into v_conflict_exists;

    if v_conflict_exists then
        raise exception 'BR-06 : la table % est déjà occupée pour ce service.',
            (select table_number from tables where id = new."table");
    end if;

    return new;
end;
$$ language plpgsql security definer;

drop trigger if exists trigger_check_table_double_booking on reservation_tables;

create constraint trigger trigger_check_table_double_booking
    after insert or update of "table"
    on reservation_tables
    deferrable initially deferred
    for each row
execute function check_table_double_booking();