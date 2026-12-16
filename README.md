# Trofej Gornjeg Milanovca 2026

Next.js + Supabase sajt sa dva odvojena takmičenja: juniorskim i seniorskim. Svaki deo ima zasebne ekipe, grupe, utakmice, rezultate i podešavanja. Ekipe se ručno dodeljuju grupama prema obavljenom žrebu.

Lokacija: Gornji Milanovac, Sportska Hala Breza.

## Objavljivanje nove, odvojene verzije

1. Raspakujte ZIP projekta.
2. Napravite **novi Supabase projekat** samo za Trofej Gornjeg Milanovca. Nemojte koristiti projekat za prethodni turnir.
3. U Supabase SQL Editoru otvorite `supabase/schema.sql` i pokrenite ceo fajl. Šema pravi odvojene podatke za juniore i seniore i podešava admin dozvole.
4. U Supabase Authentication → Users napravite admin korisnika i kopirajte njegov UUID.
5. U SQL Editoru pokrenite upit sa UUID-om korisnika:
   `insert into public.tournament_admins(user_id) values('UUID-ADMIN-KORISNIKA');`
6. U Project Settings → API kopirajte Project URL i anon/publishable key.
7. Napravite **novi prazan GitHub repository** i postavite u njega sadržaj raspakovanog foldera. Ne postavljajte `.env.local`, `service_role` ili secret key.
8. U Vercelu importujte taj repository kao **novi projekat**. Dodajte environment variables:
   - `NEXT_PUBLIC_SUPABASE_URL` = URL novog Supabase projekta
   - `NEXT_PUBLIC_SUPABASE_ANON_KEY` = anon/publishable key novog projekta
9. Kliknite Deploy. Otvorite novu adresu i dodajte `/admin` da biste se prijavili.
10. U admin panelu izaberite Juniorski ili Seniorski turnir. Podesite datum i detalje za svaki deo posebno.
11. U izabranom delu dodajte ekipe. U „Grupe i žreb” ručno izaberite grupu za svaku ekipu, proverite unos i kliknite „Sačuvaj grupe i napravi raspored”. Ponovite za drugi deo.

Raspored se pravi prema ručno unetim grupama. Pravljenje novog rasporeda briše postojeće utakmice samo u trenutno izabranom delu takmičenja. Juniorske i seniorske ekipe i rezultati ostaju odvojeni.

## Lokalno pokretanje

Kopirajte `.env.example` u `.env.local` i unesite vrednosti iz novog Supabase projekta. Zatim pokrenite `npm install` i `npm run dev`.

Nikada ne stavljajte Supabase `service_role` ili secret key u javne environment variables, GitHub ili pregledač.
