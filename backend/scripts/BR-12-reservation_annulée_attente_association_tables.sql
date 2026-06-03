create or replace function check_table_association_rules()
    returns trigger
    set search_path from current as $$
begin
    if exists (
        select 1
        from reservation_tables rt
                 join reservations r on rt.reservation = r.id
        where r.status = 'pending'
    ) then
        raise exception 'BR-12 : une réservation avec le statut en attente ne peut pas être associée à une table.';
    end if;

    if exists (
        select 1
        from reservation_tables rt
                 join reservations r on rt.reservation = r.id
        where r.status = 'cancelled'
    ) then
        raise exception 'BR-12 : une réservation avec le statut annulé ne peut pas être associée à une table.';
    end if;

    return null;
end;
$$ language plpgsql security definer;

create constraint trigger trigger_tables_integrity
    after insert or update or delete
    on reservation_tables
    deferrable initially deferred
    for each row
execute procedure check_table_association_rules();

create constraint trigger trigger_reservations_integrity
    after update of status
    on reservations
    deferrable initially deferred
    for each row
execute procedure check_table_association_rules();