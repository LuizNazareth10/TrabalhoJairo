// QG1) 3 listings mais próximos de uma coordenada
WITH point({latitude:-21.7600, longitude:-43.3510}) AS userPos
MATCH (l:Listing)
RETURN l.id, l.title, point.distance(l.location, userPos) AS dist_m
ORDER BY dist_m ASC
LIMIT 3;

// QG2) Rooms disponíveis em um intervalo [startD, endD)
WITH date("2026-01-12") AS startD, date("2026-01-13") AS endD
MATCH (r:Room)<-[:HAS_ROOM]-(l:Listing)
WHERE NOT EXISTS {
  MATCH (b:Booking)-[:FOR_ROOM]->(r)
  WHERE b.checkIn < endD AND b.checkOut > startD
}
RETURN l.id AS listing, r.id AS room, r.price
ORDER BY r.price;

// QG3) Preço efetivo com promo aplicada no listing
MATCH (l:Listing {id:"L1"})-[:HAS_ROOM]->(r:Room {id:"R1"})
OPTIONAL MATCH (p:Promotion)-[:APPLIED_TO]->(l)
WITH l, r, coalesce(p.discountPct,0) AS disc
RETURN l.id, r.id, r.price AS base, disc AS desconto_pct,
       round(r.price * (1 - disc/100.0), 2) AS preco_final;

// QG4) Top listings por avaliação média (mínimo 2 reviews)
MATCH (rev:Review)-[:ABOUT_LISTING]->(l:Listing)
WITH l, count(rev) AS n, avg(rev.rating) AS media
WHERE n >= 2
RETURN l.id, l.title, n, round(media,2) AS rating_medio
ORDER BY rating_medio DESC, n DESC;

// QG5) Receita total por host
MATCH (h:User)-[:HOSTS]->(:Listing)-[:HAS_ROOM]->(r:Room)
MATCH (b:Booking)-[:FOR_ROOM]->(r)
RETURN h.id, h.name, sum(b.totalPrice) AS receita_total
ORDER BY receita_total DESC;

// QG6) Histórico completo de um guest (booking -> room -> listing -> cidade)
MATCH (g:User {id:"U4"})-[:MADE_BOOKING]->(b:Booking)-[:FOR_ROOM]->(r:Room)<-[:HAS_ROOM]-(l:Listing)
MATCH (l)-[:IN_NEIGHBORHOOD]->(n:Neighborhood)-[:IN_CITY]->(c:City)
RETURN b.id, b.checkIn, b.checkOut, l.title, n.name AS bairro, c.name AS cidade
ORDER BY b.checkIn;

// QG7) Listings que possuem wifi e ar-condicionado
MATCH (l:Listing)-[:HAS_AMENITY]->(a:Amenity)
WITH l, collect(a.name) AS ams
WHERE "wifi" IN ams AND "ar-condicionado" IN ams
RETURN l.id, l.title, ams;

// QG8) Promoções ativas em uma data, por bairro/cidade
WITH date("2026-02-10") AS d
MATCH (p:Promotion)
WHERE p.startDate <= d AND p.endDate >= d
OPTIONAL MATCH (p)-[:APPLIES_TO_NEIGHBORHOOD]->(n:Neighborhood)
OPTIONAL MATCH (p)-[:APPLIES_TO_CITY]->(c:City)
RETURN p.id, p.title, p.discountPct,
       coalesce(n.name,"(cidade)") AS escopo_bairro, c.name AS escopo_cidade;

// QG9) Guests com preferência similar ao U4 (amenity em comum)
MATCH (g1:User {id:"U4"})-[:MADE_BOOKING]->(:Booking)-[:FOR_ROOM]->(:Room)<-[:HAS_ROOM]-(l1:Listing)-[:HAS_AMENITY]->(a:Amenity)
MATCH (g2:User)-[:MADE_BOOKING]->(:Booking)-[:FOR_ROOM]->(:Room)<-[:HAS_ROOM]-(l2:Listing)-[:HAS_AMENITY]->(a)
WHERE g2.id <> g1.id
RETURN g2.id, g2.name, a.name AS amenity_comum, count(*) AS forca
ORDER BY forca DESC;

// QG10) Preço médio por bairro + quantidade de rooms
MATCH (l:Listing)-[:IN_NEIGHBORHOOD]->(n:Neighborhood)
MATCH (l)-[:HAS_ROOM]->(r:Room)
RETURN n.name AS bairro, count(r) AS qtd_rooms, round(avg(r.price),2) AS preco_medio
ORDER BY preco_medio DESC;
