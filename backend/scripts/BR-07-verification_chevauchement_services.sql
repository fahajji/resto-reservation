create or replace function check_overlap_service()
    returns trigger as $$
declare
    v_overlap_exist boolean;
begin
    select exists (
        select 1
        from services
        where restaurant = new.restaurant
        and id != new.id
        and day_of_week = new.day_of_week
        and new.start_time < end_time
        and start_time < new.end_time

    ) into v_overlap_exist;

    if v_overlap_exist then
        raise exception 'BR-07 : les services d''''un restaurant ne peuvent pas se chevaucher pour un même jour.';
    end if;

    return new;
end;
$$ language plpgsql;

create trigger trigger_check_services
    before insert or update of day_of_week, start_time, end_time
    on services
    for each row
execute function check_overlap_service();
