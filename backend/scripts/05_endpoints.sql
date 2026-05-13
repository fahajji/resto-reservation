/**************************************************************
  Function get_my_reservations
 **************************************************************/

create or replace function get_my_reservations()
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

$$ language plpgsql stable security definer;

grant execute on function get_my_reservations() to authenticated;