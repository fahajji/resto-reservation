create or replace function check_past_reservation()
returns trigger as $$
declare
    v_current_time timestamp;
begin
    select simulated_time into v_current_time
    from system_time limit 1;

    if v_current_time is null then
        v_current_time := current_timestamp;
    end if;

    if new.datetime < v_current_time then
        raise exception 'BR-14 : Une réservation ne peut pas être créée dans le passé.';
    end if;
    return new;
end;
$$ language plpgsql;

create trigger trigger_past_reservation
    before insert on reservations
    for each row
execute function check_past_reservation();