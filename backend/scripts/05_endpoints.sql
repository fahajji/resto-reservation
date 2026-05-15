drop function if exists get_my_reservations() cascade;
drop function if exists reservation_type cascade;

create type reservation_type as (
                                id int,
                                client int,
                                restaurant int,
                                datetime timestamp,
                                number_of_guests int,
                                status text,
                                special_resquests text,
                                restaurant_name text,
                                restaurant_city text
                                );


/**************************************************************
  Function reset
 **************************************************************/

create or replace function reset_database()
returns text as $$
begin

end;
$$ language plpgsql security definer;

grant execute on function reset_database() to public;

/**************************************************************
  Function get_my_reservations
 **************************************************************/

create or replace function get_my_reservations()
returns setof reservation_type as $$
declare
    current_user_id int := auth.id();
begin

    if current_user_id is null then
        return;
    end if;

    return query
    select
        r.id,
        r.client,
        r.restaurant,
        r.datetime,
        r.number_of_guests,
        r.status::text,
        r.special_requests,
        res.name::text,
        res.city::text
    from reservations r
    join restaurants res on r.restaurant = res.id
    where r.client = current_user_id;
end;
$$ language plpgsql stable security definer;

grant execute on function get_my_reservations() to authenticated;