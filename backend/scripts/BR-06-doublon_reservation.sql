create or replace function check_table_double_booking()
    returns trigger as $$
declare
    v_res_datetime timestamp;
    v_res_status status_type; -- Utilise ton type énuméré si applicable
    v_res_restaurant int;
    v_conflict_exists boolean;
begin
    -- 1. On récupère les infos de la réservation qu'on essaie de lier à la table
    select datetime, status, restaurant
    into v_res_datetime, v_res_status, v_res_restaurant
    from reservations
    where id = new.reservation;

    -- 💡 CORRECTION : Si la réservation est 'pending', on autorise l'association de la table.
    -- La vérification du conflit ne s'applique que si elle est 'confirmed' ou 'completed'.
    if v_res_status not in ('confirmed', 'completed') then
        return new;
    end if;

    -- 2. On vérifie s'il existe un conflit sur la même table physique
    -- pour la même date civile et le même service du restaurant
    select exists (
        select 1
        from reservation_tables rt
                 join reservations r on rt.reservation = r.id
        where rt."table" = new."table"
          and rt.reservation != new.reservation
          and r.status in ('confirmed', 'completed')
          and date(r.datetime) = date(v_res_datetime)
          -- Vérification du même service (chevauchement avec les services du restaurant)
          and exists (
            select 1
            from services s
            where s.restaurant = v_res_restaurant
              and s.day_of_week = extract(isodow from v_res_datetime)
              and v_res_datetime::time >= s.start_time
              and v_res_datetime::time <= s.end_time
              and r.datetime::time >= s.start_time
              and r.datetime::time <= s.end_time
        )
    ) into v_conflict_exists;

    if v_conflict_exists then
        raise exception 'BR-06 : la table % est déjà occupée pour ce service.', new."table";
    end if;

    return new;
end;
$$ language plpgsql;