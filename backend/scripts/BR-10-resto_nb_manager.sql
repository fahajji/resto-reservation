create or replace function fn_check_at_least_one_manager()
    returns trigger as $$
declare
    v_count int;
begin
    select count(*) into v_count
    from restaurant_managers
    where restaurant = old.restaurant;

    if (v_count <= 1) then
        raise exception 'BR-10 : impossible de supprimer : un restaurant doit avoir au moins un manager.';
    end if;

    return old;
end;
$$ language plpgsql;

create trigger trg_check_min_manager
    before delete on restaurant_managers
    for each row
execute function fn_check_at_least_one_manager();