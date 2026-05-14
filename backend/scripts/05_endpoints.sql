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
returns setof reservations as $$
declare
    current_email text := auth.email();
    current_user_id int;
begin
    select u.id into current_user_id
    from users u
    where u.email = current_email;

    return query
    select *
    from reservations r
    where r.client = current_user_id;
end
$$ language plpgsql stable security definer;

grant execute on function get_my_reservations() to authenticated;