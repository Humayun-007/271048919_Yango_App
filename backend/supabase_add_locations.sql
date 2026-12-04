-- Add-only migration. Existing records and IDs are preserved.
begin;
insert into public.locations (name, city) values
  ('Lahore Fort', 'Lahore'),
  ('Badshahi Mosque', 'Lahore'),
  ('Minar-e-Pakistan', 'Lahore'),
  ('Shalimar Gardens', 'Lahore'),
  ('Lahore Museum', 'Lahore'),
  ('Lahore Zoo', 'Lahore'),
  ('Jilani Park', 'Lahore'),
  ('Bagh-e-Jinnah', 'Lahore'),
  ('Greater Iqbal Park', 'Lahore'),
  ('Gulshan-e-Iqbal Park', 'Lahore'),
  ('Model Town Park', 'Lahore'),
  ('Amanah Mall', 'Lahore'),
  ('Fortress Square Mall', 'Lahore'),
  ('Mall of Lahore', 'Lahore'),
  ('Xinhua Mall', 'Lahore'),
  ('Alhamra Art Centre', 'Lahore'),
  ('Samanabad', 'Lahore'),
  ('Wapda Town', 'Lahore'),
  ('Lahore Expo Centre', 'Lahore')
on conflict (name) do nothing;
commit;

select id, name, city from public.locations order by name;
