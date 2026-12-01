-- רחוב טוב במספרים: מדרכות מהסקר העירוני לכל רחוב (01.12.2026).
-- המדידה עצמה משותפת לכל האפליקציות: gis_sidewalk_measure (20261201_gis_street_sidewalk.sql).
-- כאן היא רצה על קו הרחוב של האפליקציה (האשכול שבתוך הרובע), ונשמרת ב-m.sw:
-- status (measured / partial / not_surveyed), coverage, width (רוחב מדרכות כולל, שני הצדדים), row (זכות הדרך), share.
-- זכות הדרך נמצאת לפי מיקום ולא לפי סמל רחוב, כי סמלי הרחוב באפליקציה ובשכבה העירונית לא תמיד זהים.
create or replace function public.rn_sidewalks()
returns int language plpgsql security definer set search_path = public, extensions as $$
declare n int;
begin
  update rn_street_metrics r
  set m = (r.m - 'sw') || jsonb_build_object('sw', gis_sidewalk_measure(
    ST_SetSRID(ST_GeomFromGeoJSON(jsonb_build_object('type', 'MultiLineString', 'coordinates', r.line)::text), 4326), null))
  where r.line is not null and jsonb_array_length(r.line) > 0;
  get diagnostics n = row_count;
  return n;
end $$;
revoke execute on function public.rn_sidewalks() from anon, authenticated, public;

select public.rn_sidewalks();
