drop function if exists get_my_reservations() cascade;
drop function if exists get_all_restaurants() cascade;
drop function if exists search_restaurants(text) cascade;
drop function if exists get_restaurant_tables(int) cascade;
drop function if exists update_service_check_impact(int, int, int, time, time, boolean) cascade;
drop function if exists get_available_slots(int, date, int, int) cascade;

drop type if exists reservation_type cascade;
drop type if exists restaurant_type cascade;
drop type if exists table_type cascade;
drop type if exists available_slot_type cascade;

create type reservation_type as (
                                    id int,
                                    client int,
                                    restaurant int,
                                    datetime timestamp,
                                    number_of_guests int,
                                    status text,
                                    special_requests text,
                                    restaurant_name text,
                                    restaurant_city text,
                                    restaurant_address text,
                                    restaurant_phone text,
                                    full_name_client text,
                                    email_client text,
                                    phone_client text
                                );

create type restaurant_type as (
                                   id int,
                                   name text,
                                   address text,
                                   city text,
                                   phone text,
                                   description text,
                                   rating double precision,
                                   price_range int,
                                   slot_duration int,
                                   services_json json,
                                   start_time time,
                                   end_time time,
                                   last_reservation_date timestamp,
                                   last_reservation_status text,
                                   has_pending_res boolean,
                                   pending_res_count int
                               );

create type table_type as (
                              id int,
                              restaurant int,
                              table_number int,
                              capacity int,
                              is_occupied boolean,
                              is_number_duplicate boolean,
                              min_required_capacity int
                          );

create type available_slot_type as (
                                       slot_time time,
                                       is_available boolean,
                                       reason text
                                   );
/**************************************************************
  Function get_simulated_time()
 **************************************************************/
create or replace function get_simulated_time()
    returns timestamp
    set search_path from current as
$$
declare
    v_time timestamp;
begin
    select simulated_time into v_time
    from system_time
    limit 1;

    return v_time;
end;
$$ language plpgsql security definer;

grant execute on function get_simulated_time() to anon, authenticated;

/**************************************************************
  Function set_simulated_time()
 **************************************************************/
create or replace function set_simulated_time(new_time timestamp)
    returns void
    set search_path from current as
$$
begin
    delete from system_time;

    if new_time is not null then
        insert into system_time (simulated_time)
        values (new_time);
    end if;
end;
$$ language plpgsql security definer;

grant execute on function set_simulated_time(timestamp) to anon, authenticated;

/**************************************************************
  Function get_my_reservations
 **************************************************************/
create or replace function get_my_reservations()
    returns setof reservation_type
    set search_path from current as $$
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
            res.city::text,
            null::text as restaurant_address,
            null::text as restaurant_phone,
            null::text as full_name_client,
            null::text as email_client,
            null::text as phone_client
        from reservations r
                 join restaurants res on r.restaurant = res.id
        where r.client = current_user_id
        order by r.datetime desc;
end;
$$ language plpgsql stable security definer;

grant execute on function get_my_reservations() to authenticated;

/**************************************************************
  Function get_all_restaurants
 **************************************************************/
create or replace function get_all_restaurants()
    returns setof restaurant_type
    set search_path from current as $$
declare
    current_user_id int := auth.id();
begin
    if current_user_id is null then
        return;
    end if;

    return query
        select r.id,
               r.name::text,
               r.address::text,
               r.city::text,
               r.phone::text,
               r.description,
               r.rating,
               r.price_range,
               r.slot_duration,
               null::json as services_json,
               null::time as start_time,
               null::time as end_time,
               last_res.datetime as last_reservation_date,
               last_res.status::text as last_reservation_status,
               null::boolean as has_pending_res,
               null::int as pending_res_count
        from restaurants r
                 left join lateral (
            select res.datetime, res.status
            from reservations res
            where res.restaurant = r.id
              and res.client = current_user_id
            order by res.datetime desc
            limit 1
            ) as last_res on true
        order by r.name;
end;
$$ language plpgsql stable security definer;

grant execute on function get_all_restaurants() to authenticated;

/**************************************************************
  Function search_restaurants
 **************************************************************/
create or replace function search_restaurants(p_search text default '')
    returns setof restaurant_type
    set search_path from current as $$
declare
    v_client_id int := auth.id();
begin
    return query
        with client_reservations as (
            select distinct on (r.restaurant)
                r.restaurant,
                r.datetime,
                r.status::text
            from reservations r
            where r.client = v_client_id
            order by r.restaurant, r.datetime desc
        ),
             pending_counts as (
                 select r.restaurant, count(*) as total
                 from reservations r
                 where r.client = v_client_id and r.status = 'pending'
                 group by r.restaurant
             ),
             restaurant_services as (
                 select
                     s.restaurant,
                     json_agg(
                             json_build_object(
                                     'day_of_week', s.day_of_week,
                                     'start_time', to_char(s.start_time, 'HH24:MI'),
                                     'end_time', to_char(s.end_time, 'HH24:MI')
                             ) order by s.day_of_week, s.start_time
                     ) as services_list
                 from services s
                 group by s.restaurant
             )
        select
            res.id,
            res.name::text,
            res.address::text,
            res.city::text,
            res.phone::text,
            res.description,
            res.rating,
            res.price_range,
            res.slot_duration,
            coalesce(s_res.services_list, '[]'::json) as services_json,
            null::time as start_time,
            null::time as end_time,
            c_res.datetime as last_reservation_date,
            c_res.status as last_reservation_status,
            (coalesce(p_cnt.total, 0) > 0) as has_pending_res,
            coalesce(p_cnt.total, 0)::int as pending_res_count
        from restaurants res
                 left join client_reservations c_res on res.id = c_res.restaurant
                 left join pending_counts p_cnt on res.id = p_cnt.restaurant
                 left join restaurant_services s_res on res.id = s_res.restaurant
        where
            p_search = ''
           or trim(p_search) = ''
           or res.name ilike '%' || trim(p_search) || '%'
           or res.city ilike '%' || trim(p_search) || '%'
           or res.description ilike '%' || trim(p_search) || '%'
        order by res.name;
end;
$$ language plpgsql stable security definer;

grant execute on function search_restaurants(text) to authenticated;

/**************************************************************
  Function get_available_slots
 **************************************************************/
create or replace function get_available_slots(
    p_restaurant_id int,
    p_date date,
    p_num_guests int,
    p_exclude_reservation_id int default null
) returns setof available_slot_type
    set search_path from current as $$
declare
    v_client_id int := auth.id();
    v_day_of_week int;
    v_slot_duration interval;
    v_rec record;
    v_service_record record;
    v_already_booked boolean;
    v_total_capacity int;
    v_occupied_seats int;
begin
    select (slot_duration || ' minutes')::interval into v_slot_duration
    from restaurants where id = p_restaurant_id;

    v_day_of_week := extract(isodow from p_date);

    select coalesce(sum(t.capacity), 0) into v_total_capacity
    from tables t
    where t.restaurant = p_restaurant_id;

    select coalesce(sum(res.number_of_guests), 0) into v_occupied_seats
    from reservations res
    where res.restaurant = p_restaurant_id
      and res.datetime::date = p_date
      and res.status in ('pending', 'confirmed')
      and (p_exclude_reservation_id is null or res.id != p_exclude_reservation_id);

    select exists (
        select 1 from reservations r
        where r.client = v_client_id
          and r.restaurant = p_restaurant_id
          and r.status in ('pending', 'confirmed')
          and r.datetime::date = p_date
          and (p_exclude_reservation_id is null or r.id != p_exclude_reservation_id)
    ) into v_already_booked;

    for v_service_record in (
        select start_time, end_time from services
        where restaurant = p_restaurant_id and day_of_week = v_day_of_week
    ) loop
            for v_rec in (
                select c::time as slot from generate_series(
                                                    (p_date + v_service_record.start_time),
                                                    (p_date + v_service_record.end_time - v_slot_duration),
                                                    v_slot_duration
                                            ) as c
            ) loop
                    if v_already_booked then
                        return next (v_rec.slot, false, 'ALREADY_BOOKED_TODAY_' || v_total_capacity);
                        continue;
                    end if;

                    if (v_total_capacity - v_occupied_seats) >= p_num_guests then
                        return next (v_rec.slot, true, 'OK_' || v_total_capacity);
                    else
                        return next (v_rec.slot, false, 'NO_CAPACITY_' || v_total_capacity);
                    end if;
                end loop;
        end loop;
end;
$$ language plpgsql stable security definer;

grant execute on function get_available_slots(int, date, int, int) to authenticated;

/**************************************************************
  Function save_reservation
 **************************************************************/
create or replace function save_reservation(
    p_restaurant_id int,
    p_datetime timestamp,
    p_num_guests int,
    p_special_requests text default null
) returns int
    set search_path from current as $$
declare
    v_reservation_id int;
    v_client_id int := auth.id();
    v_day_of_week int;
    v_is_open boolean;
begin
    if v_client_id is null then
        raise exception 'Utilisateur non connecté.';
    end if;

    v_day_of_week := extract(isodow from p_datetime);
    select exists (
        select 1 from services
        where restaurant = p_restaurant_id
          and day_of_week = v_day_of_week
          and p_datetime::time >= start_time
          and p_datetime::time < end_time
    ) into v_is_open;

    if not v_is_open then
        raise exception 'Le restaurant est fermé à cette heure-là.';
    end if;

    insert into reservations (client, restaurant, datetime, number_of_guests, special_requests)
    values (v_client_id, p_restaurant_id, p_datetime, p_num_guests, p_special_requests)
    returning id into v_reservation_id;

    return v_reservation_id;
end;
$$ language plpgsql security definer;

grant execute on function save_reservation to authenticated;

/**************************************************************
  Function edit_reservation
 **************************************************************/
create or replace function edit_reservation(
    p_reservation_id int,
    p_datetime timestamp,
    p_num_guests int,
    p_special_requests text default null
) returns void
    set search_path from current as $$
declare
    v_restaurant_id int;
    v_current_status text;
    v_day_of_week int;
    v_is_open boolean;
begin
    select restaurant, status into v_restaurant_id, v_current_status
    from reservations
    where id = p_reservation_id;

    if v_restaurant_id is null then
        raise exception 'BR-X: Réservation introuvable.';
    end if;

    if v_current_status in ('completed', 'cancelled') then
        raise exception 'BR-11: Une réservation terminée ou annulée ne peut pas être modifiée.';
    end if;

    v_day_of_week := extract(isodow from p_datetime);
    select exists (
        select 1 from services
        where restaurant = v_restaurant_id
          and day_of_week = v_day_of_week
          and p_datetime::time >= start_time
          and p_datetime::time < end_time
    ) into v_is_open;

    if not v_is_open then
        raise exception 'Le restaurant est fermé à cette heure-là.';
    end if;

    if v_current_status = 'confirmed' then
        delete from reservation_tables where reservation = p_reservation_id;
    end if;

    update reservations
    set datetime = p_datetime,
        number_of_guests = p_num_guests,
        special_requests = p_special_requests,
        status = 'pending'
    where id = p_reservation_id;
end;
$$ language plpgsql security definer;

grant execute on function edit_reservation to authenticated;

/**************************************************************
  Function cancel_reservation_by_client
 **************************************************************/
create or replace function cancel_reservation_by_client(p_reservation_id int)
    returns void
    set search_path from current as $$
declare
    v_client_id int := auth.id();
begin
    if not exists (
        select 1 from reservations
        where id = p_reservation_id and client = v_client_id
    ) then
        raise exception 'Action non autorisée ou réservation introuvable.';
    end if;

    delete from reservation_tables where reservation = p_reservation_id;

    update reservations
    set status = 'cancelled'::status_type
    where id = p_reservation_id;
end;
$$ language plpgsql volatile security definer;

grant execute on function cancel_reservation_by_client(int) to authenticated;

/**************************************************************
  Function get_my_restaurants
 **************************************************************/
create or replace function get_my_restaurants()
    returns setof restaurant_type
    set search_path from current as $$
declare
    v_manager_id int := auth.id();
begin
    if v_manager_id is null then
        raise exception 'Utilisateur non connecté.';
    end if;

    return query
        select
            r.id,
            r.name::text,
            r.address::text,
            r.city::text,
            r.phone::text,
            r.description,
            r.rating,
            r.price_range,
            r.slot_duration,
            null::json as services_json,
            null::time as start_time,
            null::time as end_time,
            last_res.datetime as last_reservation_date,
            last_res.status::text as last_reservation_status,
            exists (
                select 1 from reservations res
                where res.restaurant = r.id and res.status = 'pending'
            ) as has_pending_res,
            (
                select count(*)::int
                from reservations res
                where res.restaurant = r.id and res.status = 'pending'
            ) as pending_res_count
        from restaurants r
                 inner join restaurant_managers rm on rm.restaurant = r.id
                 left join lateral (
            select res.datetime, res.status
            from reservations res
            where res.restaurant = r.id
            order by res.datetime desc
            limit 1
            ) as last_res on true
        where rm.manager = v_manager_id
        order by
            (last_res.datetime is null),
            last_res.datetime desc,
            r.name;
end;
$$ language plpgsql stable security definer;

grant execute on function get_my_restaurants() to authenticated;

/**************************************************************
  Function get_restaurant_management_reservations
 **************************************************************/
create or replace function get_restaurant_management_reservations(p_restaurant_id int)
    returns setof reservation_type
    set search_path from current as $$
declare
    v_manager_id int := auth.id();
begin
    if not exists (
        select 1 from restaurant_managers
        where restaurant = p_restaurant_id and manager = v_manager_id
    ) then
        raise exception 'Accès refusé : vous n''êtes pas le manager de ce restaurant.';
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
            res.city::text,
            res.address::text,
            res.phone::text,
            u.full_name::text,
            null::text as email,
            u.phone::text as phone_client
        from reservations r
                 join restaurants res on r.restaurant = res.id
                 join users u on r.client = u.id
        where r.restaurant = p_restaurant_id
        order by
            r.datetime desc,
            r.id desc;
end;
$$ language plpgsql stable security definer;

grant execute on function get_restaurant_management_reservations(int) to authenticated;

/**************************************************************
  Function get_reservation_tables
 **************************************************************/
create or replace function get_reservation_tables(p_reservation_id int)
    returns setof tables
    set search_path from current as $$
begin
    return query
        select t.* from tables t
                            join reservation_tables rt on t.id = rt."table"
        where rt.reservation = p_reservation_id;
end;
$$ language plpgsql stable security definer;

grant execute on function get_reservation_tables(int) to authenticated;

/**************************************************************
  Function get_restaurant_detail
 **************************************************************/
create or replace function get_restaurant_detail(p_reservation_id int)
    returns setof reservation_type
    set search_path from current as $$
declare
    v_user_id int := auth.id();
    v_restaurant_id int;
    v_client_id int;
begin
    select r.restaurant, r.client
    into v_restaurant_id, v_client_id
    from reservations r
    where r.id = p_reservation_id;

    if (v_user_id != v_client_id) and not exists (
        select 1 from restaurant_managers
        where restaurant = v_restaurant_id and manager = v_user_id
    ) then
        raise exception 'Accès refusé : vous n''avez pas les droits pour voir cette réservation.';
    end if;

    return query
        select
            r.id,
            r.client,
            r.restaurant,
            r.datetime,
            r.number_of_guests,
            r.status::text,
            coalesce(r.special_requests, '')::text,
            res.name::text,
            res.city::text,
            res.address::text,
            res.phone::text,
            coalesce(u.full_name, 'Client Anonyme')::text,
            coalesce(u.email, '')::text,
            coalesce(u.phone, '')::text as phone_client
        from reservations r
                 join restaurants res on r.restaurant = res.id
                 join users u on r.client = u.id
        where r.id = p_reservation_id;
end;
$$ language plpgsql stable security definer;

grant execute on function get_restaurant_detail(int) to authenticated;

/**************************************************************
  Function get_tables_with_availability
 **************************************************************/
create or replace function get_tables_with_availability(p_reservation_id int)
    returns setof table_type
    set search_path from current as $$
declare
    v_manager_id int := auth.id();
    v_restaurant_id int;
    v_res_datetime timestamp;
begin
    select restaurant, datetime into v_restaurant_id, v_res_datetime
    from reservations
    where reservations.id = p_reservation_id;

    if not exists (
        select 1 from restaurant_managers
        where restaurant = v_restaurant_id and manager = v_manager_id
    ) then
        raise exception 'Accès refusé : vous n''êtes pas le manager de ce restaurant.';
    end if;

    return query
        select
            t.id,
            t.restaurant,
            t.table_number,
            t.capacity,
            exists (
                select 1
                from reservation_tables rt
                         join reservations r on rt.reservation = r.id
                where rt."table" = t.id
                  and r.id != p_reservation_id
                  and r.status in ('confirmed'::status_type, 'completed'::status_type)
                  and r.datetime::date = v_res_datetime::date
                  and abs(extract(epoch from (r.datetime - v_res_datetime)) / 60) < 120
            ) as is_occupied,
            null::boolean,
            null::int
        from tables t
        where t.restaurant = v_restaurant_id
        order by t.table_number;
end;
$$ language plpgsql stable security definer;

grant execute on function get_tables_with_availability(int) to authenticated;

/**************************************************************
  Function confirm_and_assign_tables
 **************************************************************/
create or replace function confirm_and_assign_tables(p_reservation_id int, p_table_ids int[])
    returns void
    set search_path from current as $$
declare
    v_manager_id int := auth.id();
    v_restaurant_id int;
    v_table_id int;
begin
    select restaurant into v_restaurant_id from reservations where id = p_reservation_id;

    if not exists (
        select 1 from restaurant_managers
        where restaurant = v_restaurant_id and manager = v_manager_id
    ) then
        raise exception 'Accès refusé : vous n''êtes pas le manager de ce restaurant.';
    end if;

    delete from reservation_tables where reservation = p_reservation_id;

    foreach v_table_id in array p_table_ids loop
            insert into reservation_tables (reservation, "table")
            values (p_reservation_id, v_table_id);
        end loop;

    update reservations
    set status = 'confirmed'::status_type
    where id = p_reservation_id;
end;
$$ language plpgsql volatile security definer;

grant execute on function confirm_and_assign_tables(int, int[]) to authenticated;

/**************************************************************
  Function cancel_reservation_by_manager
 **************************************************************/
create or replace function cancel_reservation_by_manager(p_reservation_id int)
    returns void
    set search_path from current as $$
declare
    v_manager_id int := auth.id();
    v_restaurant_id int;
begin
    select restaurant into v_restaurant_id from reservations where id = p_reservation_id;

    if not exists (
        select 1 from restaurant_managers
        where restaurant = v_restaurant_id and manager = v_manager_id
    ) then
        raise exception 'Accès refusé : vous n''êtes pas le manager de ce restaurant.';
    end if;

    delete from reservation_tables where reservation = p_reservation_id;

    update reservations
    set status = 'cancelled'::status_type
    where id = p_reservation_id;
end;
$$ language plpgsql volatile security definer;

grant execute on function cancel_reservation_by_manager(int) to authenticated;

/**************************************************************
  Function complete_reservation
 **************************************************************/
create or replace function complete_reservation(p_reservation_id int)
    returns void
    set search_path from current as $$
declare
    v_manager_id int := auth.id();
    v_restaurant_id int;
begin
    select restaurant into v_restaurant_id from reservations where id = p_reservation_id;

    if not exists (
        select 1 from restaurant_managers
        where restaurant = v_restaurant_id and manager = v_manager_id
    ) then
        raise exception 'Accès refusé : vous n''êtes pas le manager de ce restaurant.';
    end if;

    update reservations
    set status = 'completed'::status_type
    where id = p_reservation_id;
end;
$$ language plpgsql volatile security definer;

grant execute on function complete_reservation(int) to authenticated;

/**************************************************************
  Function get_restaurant_services
 **************************************************************/
create or replace function get_restaurant_services(p_restaurant_id int)
    returns table (
                      service_id int,
                      day_of_week int,
                      start_time time,
                      end_time time,
                      has_active_reservations boolean
                  )
    set search_path from current as $$
begin
    return query
        select
            s.id as service_id,
            s.day_of_week,
            s.start_time,
            s.end_time,
            exists (
                select 1
                from reservations r
                where r.restaurant = p_restaurant_id
                  and r.status not in ('cancelled')
                  and extract(isodow from r.datetime) = s.day_of_week
                  and r.datetime::time >= s.start_time
                  and r.datetime::time < s.end_time
            ) as has_active_reservations
        from services s
        where s.restaurant = p_restaurant_id
        order by s.day_of_week, s.start_time;
end;
$$ language plpgsql stable security definer;

grant execute on function get_restaurant_services(int) to authenticated;

/**************************************************************
  Function get_service
 **************************************************************/
create or replace function get_service(p_service_id int)
    returns table (
                      id int,
                      restaurant int,
                      day_of_week int,
                      start_time time,
                      end_time time
                  )
    set search_path from current as $$
begin
    return query
        select s.id, s.restaurant, s.day_of_week, s.start_time, s.end_time
        from services s
        where s.id = p_service_id;
end;
$$ language plpgsql stable security definer;

grant execute on function get_service(int) to authenticated;

/**************************************************************
  Function delete_service
 **************************************************************/
create or replace function delete_service(p_service_id int)
    returns boolean
    set search_path from current as
$$
declare
    v_manager_id int := auth.id();
    v_restaurant_id int;
    v_day_of_week int;
    v_start_time time;
    v_end_time time;
    v_count int := 0;
begin
    select restaurant, day_of_week, start_time, end_time
    into v_restaurant_id, v_day_of_week, v_start_time, v_end_time
    from services
    where id = p_service_id;

    if not exists (
        select 1 from restaurant_managers
        where restaurant = v_restaurant_id and manager = v_manager_id
    ) then
        raise exception 'Accès refusé : vous n''êtes pas le manager de ce restaurant.';
    end if;

    select count(*)::int into v_count
    from reservations
    where restaurant = v_restaurant_id
      and status in ('pending', 'confirmed')
      and extract(isodow from datetime) = v_day_of_week
      and datetime::time >= v_start_time
      and datetime::time < v_end_time;

    if v_count > 0 then
        return false;
    else
        delete from services where id = p_service_id;
        return true;
    end if;
end;
$$ language plpgsql volatile security definer;

grant execute on function delete_service(int) to authenticated;

/**************************************************************
  Function update_service_check_impact
 **************************************************************/
create or replace function update_service_check_impact(
    p_service_id int,
    p_restaurant_id int,
    p_new_day int,
    p_new_start time,
    p_new_end time,
    p_force boolean default false
)
    returns table (
                      impacted_reservations_count int,
                      is_updated boolean
                  )
    set search_path from current as $$
declare
    v_manager_id int := auth.id();
    v_restaurant_id int := p_restaurant_id;
    v_old_day int;
    v_old_start time;
    v_old_end time;
    v_count int := 0;
begin
    -- 💡 SÉCURITÉ : Déterminer la cible exacte du restaurant ciblé
    if p_service_id is not null and p_service_id > 0 then
        select restaurant, day_of_week, start_time, end_time
        into v_restaurant_id, v_old_day, v_old_start, v_old_end
        from services
        where id = p_service_id;
    end if;

    -- 💡 SÉCURITÉ : Vérification stricte des droits du Manager connecté
    if not exists (
        select 1 from restaurant_managers
        where restaurant = v_restaurant_id and manager = v_manager_id
    ) then
        raise exception 'Accès refusé : vous n''êtes pas le manager de ce restaurant.';
    end if;

    if p_service_id is not null and p_service_id > 0 then
        select count(*)::int into v_count
        from reservations r
        where r.restaurant = v_restaurant_id
          and r.status in ('pending', 'confirmed')
          and extract(isodow from r.datetime) = v_old_day
          and r.datetime::time >= v_old_start
          and r.datetime::time < v_old_end
          and (
            extract(isodow from r.datetime) != p_new_day
                or r.datetime::time < p_new_start
                or r.datetime::time >= p_new_end
            );
    end if;

    if v_count = 0 or p_force = true then
        if p_service_id is not null and p_service_id > 0 then
            update services
            set day_of_week = p_new_day,
                start_time = p_new_start,
                end_time = p_new_end
            where id = p_service_id;
        else
            insert into services (restaurant, day_of_week, start_time, end_time)
            values (v_restaurant_id, p_new_day, p_new_start, p_new_end);
        end if;

        return query select v_count, true;
    else
        return query select v_count, false;
    end if;
end;
$$ language plpgsql volatile security definer;

grant execute on function update_service_check_impact(int, int, int, time, time, boolean) to authenticated;

/**************************************************************
  Function get_restaurant_tables
 **************************************************************/
create or replace function get_restaurant_tables(p_restaurant_id int)
    returns setof table_type
    set search_path from current as $$
declare
    v_manager_id int := auth.id();
begin
    -- 💡 SÉCURITÉ : Seul le manager légitime peut lister le plan des tables du restaurant
    if not exists (
        select 1 from restaurant_managers
        where restaurant = p_restaurant_id and manager = v_manager_id
    ) then
        raise exception 'Accès refusé : vous n''êtes pas autorisé à lister ces tables.';
    end if;

    return query
        select
            t.id,
            t.restaurant,
            t.table_number,
            t.capacity,
            null::boolean,
            null::boolean,
            null::int
        from tables t
        where t.restaurant = p_restaurant_id
        order by t.capacity asc, t.table_number asc;
end;
$$ language plpgsql stable security definer;

grant execute on function get_restaurant_tables(int) to authenticated;

/**************************************************************
  Function get_and_check_table_impact
 **************************************************************/
create or replace function get_and_check_table_impact(
    p_table_id int,
    p_input_number int,
    p_restaurant_id int default null -- 💡 AJOUT DU PARAMÈTRE ICI
)
    returns setof table_type
    set search_path from current as
$$
declare
    v_manager_id int := auth.id();
    v_restaurant_id int := p_restaurant_id;
    v_current_number int := -1;
    v_current_capacity int := 2;
    v_max_reservation_guests int := 1;
    v_is_duplicate boolean := false;
begin
    if p_table_id is not null and p_table_id > 0 then
        select t.restaurant, t.table_number, t.capacity
        into v_restaurant_id, v_current_number, v_current_capacity
        from tables t
        where t.id = p_table_id;
    else
        if v_restaurant_id is null then
            select rm.restaurant into v_restaurant_id
            from restaurant_managers rm
            where rm.manager = v_manager_id
            order by rm.restaurant asc
            limit 1;
        end if;
    end if;

    if not exists (
        select 1 from restaurant_managers
        where restaurant = v_restaurant_id and manager = v_manager_id
    ) then
        raise exception 'Accès refusé.';
    end if;

    select exists (
        select 1 from tables
        where restaurant = v_restaurant_id
          and table_number = p_input_number
          and (p_table_id is null or p_table_id = 0 or id != p_table_id)
    ) into v_is_duplicate;

    if p_table_id is not null and p_table_id > 0 then
        select coalesce(max(r.number_of_guests), 1) into v_max_reservation_guests
        from reservation_tables rt
                 join reservations r on r.id = rt.reservation
        where rt.table = p_table_id
          and r.status in ('pending', 'confirmed')
          and r.number_of_guests <= v_current_capacity;
    end if;

    return query
        select
            p_table_id,
            v_restaurant_id,
            case when p_table_id is not null and p_table_id > 0 and p_input_number = 0 then v_current_number else p_input_number end,
            v_current_capacity,
            false::boolean,
            v_is_duplicate,
            v_max_reservation_guests::integer;
end;
$$ language plpgsql stable security definer;

grant execute on function get_and_check_table_impact(int, int, int) to authenticated;

/**************************************************************
  Function save_table_data
 **************************************************************/

create or replace function save_table_data(
    p_table_id int,
    p_restaurant_id int,
    p_table_number int,
    p_capacity int
)
    returns void
    set search_path from current as
$$
declare
    v_manager_id int := auth.id();
    v_target_restaurant_id int := p_restaurant_id;
begin
    if p_table_id is not null then
        select restaurant into v_target_restaurant_id from tables where id = p_table_id;
    end if;

    if not exists (
        select 1 from restaurant_managers
        where restaurant = v_target_restaurant_id and manager = v_manager_id
    ) then
        raise exception 'Accès refusé : vous n''êtes pas le manager de ce restaurant.';
    end if;

    if p_table_id is not null then
        update tables
        set table_number = p_table_number,
            capacity = p_capacity
        where id = p_table_id;
    else
        insert into tables (restaurant, table_number, capacity)
        values (p_restaurant_id, p_table_number, p_capacity);
    end if;
end;
$$ language plpgsql volatile security definer;

grant execute on function save_table_data(int, int, int, int) to authenticated;