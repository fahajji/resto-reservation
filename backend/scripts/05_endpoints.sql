/**************************************************************
  Function get_my_reservations
 **************************************************************/

create or replace function get_my_reservations()
    returns setof reservations as
$$
declare
    current_email text := auth.email();
    current_user_id int;
begin
    if current_email is null then
        raise exception 'JWT manquant ou invalide';
    end if;

    select u.id into current_user_id
    from users u
    where u.email = current_email;

    if current_user_id is null then
        raise exception 'Utilisateur introuvable pour l''email: %', current_email;
    end if;

    select *
    from reservations r
    where r.client = current_user_id;

end;
$$ language plpgsql stable security definer;

grant execute on function get_my_reservations() to authenticated;