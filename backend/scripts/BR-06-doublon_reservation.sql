create or replace function fn_check_table_double_booking()
    returns trigger as $$
declare
    v_conflict_exists boolean;
begin
    select exists (
        select 1
        from reservation_tables rt
                 join reservations r on rt.reservation = r.id
        where rt.table = new.table
          and rt.reservation != new.reservation
          and r.datetime = (select datetime from reservations where id = new.reservation) -- même instant
          and r.status in ('confirmed', 'completed')
    ) into v_conflict_exists;

    if v_conflict_exists then
        raise exception 'la table % est déjà occupée pour ce créneau (réservation confirmée ou terminée).', new.table;
    end if;

    return new;
end;
$$ language plpgsql;

create trigger trg_check_table_conflict
    before insert or update on reservation_tables
    for each row
execute function fn_check_table_double_booking();