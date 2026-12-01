-- Memory bank round 2: the bank UI has five categories (person/place/event/
-- thing/date), and items carry a relationship (people) or a date (events,
-- dates) that the prototype folded into a display-only "meta" string. Store
-- them as columns so display can localize instead.
alter table public.memory_items
  drop constraint if exists memory_items_category_check;
alter table public.memory_items
  add constraint memory_items_category_check
  check (category in ('person', 'place', 'event', 'thing', 'date'));

alter table public.memory_items
  add column if not exists relationship text,
  add column if not exists item_date date;
