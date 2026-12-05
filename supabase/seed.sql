-- Optional genre taxonomy only. No manga or chapters are seeded.
insert into public.genres(name,slug) values
('Action','action'),('Adventure','adventure'),('Comedy','comedy'),('Drama','drama'),('Fantasy','fantasy'),('Horror','horror'),('Mystery','mystery'),('Romance','romance'),('School Life','school-life'),('Sci-Fi','sci-fi'),('Slice of Life','slice-of-life'),('Sports','sports'),('Supernatural','supernatural'),('Thriller','thriller')
on conflict(name) do nothing;
