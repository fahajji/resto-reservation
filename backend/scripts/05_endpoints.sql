drop type if exists status_type;
create type status_type as enum ('pending', 'confirmed', 'cancelled', 'completed');

create type reservation_type as (
                                id int,
                                client int,
                                restaurant int,
                                datetime timestamp,
                                number_of_guests int,
                                status status_type,
                                special_requests text
                                );


/**************************************************************
  Function get_my_reservations
 **************************************************************/

create or replace function get_my_reservations()
    returns reservation_type as $$

declare
    current_email text := auth.email();
    current_user_id int;
begin
    select u.id into current_user_id
    from users u
    where u.email = current_email;

    select *
    from reservations r
    where r.client = current_user_id;
end

$$ language plpgsql stable security definer;

grant execute on function get_my_reservations() to authenticated;