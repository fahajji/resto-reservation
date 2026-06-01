create or replace function check_time_services_alignment()
    returns trigger as $$
declare
    v_slot_duration int;
    v_minute_start int;
    v_minute_end int;
begin
    select slot_duration into v_slot_duration
    from restaurants
    where id = new.restaurant;

    v_minute_start := extract(minute from new.start_time)::int;
    v_minute_end := extract(minute from new.end_time)::int;

    if (v_minute_start % v_slot_duration != 0 or v_minute_end % v_slot_duration != 0) then
        raise exception 'BR-08 : les heures de début et de fin du service doivent être alignées sur les créneaux de % minutes du restaurant.', v_slot_duration;
    end if;

    return new;
end;
$$ language plpgsql;

create trigger trigger_time_service_alignment
    before insert or update of start_time, end_time
    on services
    for each row
execute function check_time_services_alignment();