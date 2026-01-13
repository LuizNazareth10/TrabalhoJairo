// =============================
// CLEAN (opcional)
// =============================
MATCH (n) DETACH DELETE n;

// =============================
// CONSTRAINTS / INDEXES
// =============================
CREATE CONSTRAINT user_id IF NOT EXISTS FOR (u:User) REQUIRE u.id IS UNIQUE;
CREATE CONSTRAINT listing_id IF NOT EXISTS FOR (l:Listing) REQUIRE l.id IS UNIQUE;
CREATE CONSTRAINT room_id IF NOT EXISTS FOR (r:Room) REQUIRE r.id IS UNIQUE;
CREATE CONSTRAINT booking_id IF NOT EXISTS FOR (b:Booking) REQUIRE b.id IS UNIQUE;
CREATE CONSTRAINT promo_id IF NOT EXISTS FOR (p:Promotion) REQUIRE p.id IS UNIQUE;

CREATE INDEX listing_location IF NOT EXISTS FOR (l:Listing) ON (l.location);
CREATE INDEX booking_dates IF NOT EXISTS FOR (b:Booking) ON (b.checkIn, b.checkOut);

// =============================
// CITIES / NEIGHBORHOODS
// =============================
MERGE (cjf:City {name:"Juiz de Fora", state:"MG"});
MERGE (crj:City {name:"Rio de Janeiro", state:"RJ"});

MERGE (nCentro:Neighborhood {name:"Centro"})-[:IN_CITY]->(cjf);
MERGE (nSaoMateus:Neighborhood {name:"São Mateus"})-[:IN_CITY]->(cjf);
MERGE (nCopa:Neighborhood {name:"Copacabana"})-[:IN_CITY]->(crj);
MERGE (nBota:Neighborhood {name:"Botafogo"})-[:IN_CITY]->(crj);

// =============================
// AMENITIES
// =============================
UNWIND ["wifi","ar-condicionado","garagem","cozinha","pet-friendly","piscina"] AS am
MERGE (:Amenity {name: am});

// =============================
// USERS
// =============================
CREATE (u1:User {id:"U1", name:"LuizHost", roles:["host"], createdAt: date("2026-01-01")});
CREATE (u2:User {id:"U2", name:"AugustoHost", roles:["host"], createdAt: date("2026-01-01")});
CREATE (u3:User {id:"U3", name:"CarlaHost", roles:["host"], createdAt: date("2026-01-02")});

CREATE (u4:User {id:"U4", name:"AnaGuest", roles:["guest"], createdAt: date("2026-01-02")});
CREATE (u5:User {id:"U5", name:"BrunoGuest", roles:["guest"], createdAt: date("2026-01-03")});
CREATE (u6:User {id:"U6", name:"DaviGuest", roles:["guest"], createdAt: date("2026-01-03")});

// =============================
// LISTINGS + ROOMS + LOCATION
// (latitude/longitude aproximadas para fins didáticos)
// =============================
CREATE (l1:Listing {id:"L1", title:"Studio moderno no Centro (JF)", type:"apto",
  location: point({latitude:-21.7603, longitude:-43.3507}), basePrice:150, maxGuests:2})
CREATE (l2:Listing {id:"L2", title:"Quarto confortável em São Mateus (JF)", type:"casa",
  location: point({latitude:-21.7700, longitude:-43.3600}), basePrice:120, maxGuests:2})
CREATE (l3:Listing {id:"L3", title:"Apto vista mar em Copacabana (RJ)", type:"apto",
  location: point({latitude:-22.9711, longitude:-43.1822}), basePrice:380, maxGuests:4})
CREATE (l4:Listing {id:"L4", title:"Loft em Botafogo perto do metrô (RJ)", type:"loft",
  location: point({latitude:-22.9519, longitude:-43.1830}), basePrice:300, maxGuests:3});

MATCH (l1:Listing {id:"L1"}) MERGE (l1)-[:IN_NEIGHBORHOOD]->(nCentro);
MATCH (l2:Listing {id:"L2"}) MERGE (l2)-[:IN_NEIGHBORHOOD]->(nSaoMateus);
MATCH (l3:Listing {id:"L3"}) MERGE (l3)-[:IN_NEIGHBORHOOD]->(nCopa);
MATCH (l4:Listing {id:"L4"}) MERGE (l4)-[:IN_NEIGHBORHOOD]->(nBota);

// HOSTS
MATCH (u1:User {id:"U1"}),(l1:Listing {id:"L1"}) MERGE (u1)-[:HOSTS]->(l1);
MATCH (u2:User {id:"U2"}),(l2:Listing {id:"L2"}) MERGE (u2)-[:HOSTS]->(l2);
MATCH (u3:User {id:"U3"}),(l3:Listing {id:"L3"}) MERGE (u3)-[:HOSTS]->(l3);
MATCH (u3:User {id:"U3"}),(l4:Listing {id:"L4"}) MERGE (u3)-[:HOSTS]->(l4);

// ROOMS (6)
MATCH (l1:Listing {id:"L1"})
CREATE (r1:Room {id:"R1", name:"Studio inteiro", price:150, capacity:2}),
       (r2:Room {id:"R2", name:"Sofá-cama extra", price:60, capacity:1})
MERGE (l1)-[:HAS_ROOM]->(r1)
MERGE (l1)-[:HAS_ROOM]->(r2);

MATCH (l2:Listing {id:"L2"})
CREATE (r3:Room {id:"R3", name:"Quarto privativo", price:120, capacity:2})
MERGE (l2)-[:HAS_ROOM]->(r3);

MATCH (l3:Listing {id:"L3"})
CREATE (r4:Room {id:"R4", name:"Apto inteiro", price:380, capacity:4}),
       (r5:Room {id:"R5", name:"Quarto extra", price:120, capacity:2})
MERGE (l3)-[:HAS_ROOM]->(r4)
MERGE (l3)-[:HAS_ROOM]->(r5);

MATCH (l4:Listing {id:"L4"})
CREATE (r6:Room {id:"R6", name:"Loft inteiro", price:300, capacity:3})
MERGE (l4)-[:HAS_ROOM]->(r6);

// AMENITIES por listing
MATCH (l1:Listing {id:"L1"}), (a1:Amenity {name:"wifi"}), (a2:Amenity {name:"cozinha"})
MERGE (l1)-[:HAS_AMENITY]->(a1) MERGE (l1)-[:HAS_AMENITY]->(a2);

MATCH (l2:Listing {id:"L2"}), (a1:Amenity {name:"wifi"}), (a2:Amenity {name:"garagem"}), (a3:Amenity {name:"pet-friendly"})
MERGE (l2)-[:HAS_AMENITY]->(a1) MERGE (l2)-[:HAS_AMENITY]->(a2) MERGE (l2)-[:HAS_AMENITY]->(a3);

MATCH (l3:Listing {id:"L3"}), (a1:Amenity {name:"wifi"}), (a2:Amenity {name:"ar-condicionado"}), (a3:Amenity {name:"piscina"})
MERGE (l3)-[:HAS_AMENITY]->(a1) MERGE (l3)-[:HAS_AMENITY]->(a2) MERGE (l3)-[:HAS_AMENITY]->(a3);

MATCH (l4:Listing {id:"L4"}), (a1:Amenity {name:"wifi"}), (a2:Amenity {name:"ar-condicionado"})
MERGE (l4)-[:HAS_AMENITY]->(a1) MERGE (l4)-[:HAS_AMENITY]->(a2);

// =============================
// PROMOTIONS
// =============================
CREATE (p1:Promotion {id:"P1", title:"10% OFF Centro JF (Jan)", discountPct:10,
  startDate: date("2026-01-01"), endDate: date("2026-01-31"), rules:"all-days"})
CREATE (p2:Promotion {id:"P2", title:"15% OFF Copa (fim de semana)", discountPct:15,
  startDate: date("2026-01-01"), endDate: date("2026-03-31"), rules:"weekend-only"})
CREATE (p3:Promotion {id:"P3", title:"20% OFF Rio (baixa temporada)", discountPct:20,
  startDate: date("2026-02-01"), endDate: date("2026-02-28"), rules:"all-days"});

MATCH (p1:Promotion {id:"P1"}),(n:Neighborhood {name:"Centro"}) MERGE (p1)-[:APPLIES_TO_NEIGHBORHOOD]->(n);
MATCH (p2:Promotion {id:"P2"}),(n:Neighborhood {name:"Copacabana"}) MERGE (p2)-[:APPLIES_TO_NEIGHBORHOOD]->(n);
MATCH (p3:Promotion {id:"P3"}),(c:City {name:"Rio de Janeiro"}) MERGE (p3)-[:APPLIES_TO_CITY]->(c);

// promo aplicada explicitamente a listings
MATCH (p1:Promotion {id:"P1"}),(l1:Listing {id:"L1"}) MERGE (p1)-[:APPLIED_TO]->(l1);
MATCH (p2:Promotion {id:"P2"}),(l3:Listing {id:"L3"}) MERGE (p2)-[:APPLIED_TO]->(l3);

// =============================
// BOOKINGS (8)
// =============================
MATCH (g:User {id:"U4"}), (r:Room {id:"R1"})
CREATE (b1:Booking {id:"B1", checkIn: date("2026-01-10"), checkOut: date("2026-01-12"),
  guests:2, totalPrice:270, createdAt: datetime("2026-01-05T10:00:00")})
MERGE (g)-[:MADE_BOOKING]->(b1) MERGE (b1)-[:FOR_ROOM]->(r);

MATCH (g:User {id:"U5"}), (r:Room {id:"R3"})
CREATE (b2:Booking {id:"B2", checkIn: date("2026-01-11"), checkOut: date("2026-01-14"),
  guests:2, totalPrice:360, createdAt: datetime("2026-01-06T12:00:00")})
MERGE (g)-[:MADE_BOOKING]->(b2) MERGE (b2)-[:FOR_ROOM]->(r);

MATCH (g:User {id:"U6"}), (r:Room {id:"R4"})
CREATE (b3:Booking {id:"B3", checkIn: date("2026-01-20"), checkOut: date("2026-01-23"),
  guests:3, totalPrice:1140, createdAt: datetime("2026-01-07T09:00:00")})
MERGE (g)-[:MADE_BOOKING]->(b3) MERGE (b3)-[:FOR_ROOM]->(r);

MATCH (g:User {id:"U4"}), (r:Room {id:"R6"})
CREATE (b4:Booking {id:"B4", checkIn: date("2026-02-05"), checkOut: date("2026-02-08"),
  guests:2, totalPrice:720, createdAt: datetime("2026-01-20T15:00:00")})
MERGE (g)-[:MADE_BOOKING]->(b4) MERGE (b4)-[:FOR_ROOM]->(r);

MATCH (g:User {id:"U5"}), (r:Room {id:"R2"})
CREATE (b5:Booking {id:"B5", checkIn: date("2026-01-25"), checkOut: date("2026-01-26"),
  guests:1, totalPrice:60, createdAt: datetime("2026-01-22T08:00:00")})
MERGE (g)-[:MADE_BOOKING]->(b5) MERGE (b5)-[:FOR_ROOM]->(r);

MATCH (g:User {id:"U6"}), (r:Room {id:"R5"})
CREATE (b6:Booking {id:"B6", checkIn: date("2026-01-21"), checkOut: date("2026-01-22"),
  guests:2, totalPrice:120, createdAt: datetime("2026-01-10T11:00:00")})
MERGE (g)-[:MADE_BOOKING]->(b6) MERGE (b6)-[:FOR_ROOM]->(r);

MATCH (g:User {id:"U4"}), (r:Room {id:"R3"})
CREATE (b7:Booking {id:"B7", checkIn: date("2026-02-15"), checkOut: date("2026-02-18"),
  guests:2, totalPrice:288, createdAt: datetime("2026-02-01T10:30:00")})
MERGE (g)-[:MADE_BOOKING]->(b7) MERGE (b7)-[:FOR_ROOM]->(r);

MATCH (g:User {id:"U5"}), (r:Room {id:"R1"})
CREATE (b8:Booking {id:"B8", checkIn: date("2026-01-12"), checkOut: date("2026-01-13"),
  guests:2, totalPrice:135, createdAt: datetime("2026-01-08T14:00:00")})
MERGE (g)-[:MADE_BOOKING]->(b8) MERGE (b8)-[:FOR_ROOM]->(r);

// =============================
// REVIEWS (6)
// =============================
MATCH (g:User {id:"U4"}),(l:Listing {id:"L1"})
CREATE (rev1:Review {id:"REV1", rating:5, comment:"Excelente localização!", createdAt: date("2026-01-13")})
MERGE (g)-[:WROTE]->(rev1) MERGE (rev1)-[:ABOUT_LISTING]->(l);

MATCH (g:User {id:"U5"}),(l:Listing {id:"L2"})
CREATE (rev2:Review {id:"REV2", rating:4, comment:"Bom custo-benefício.", createdAt: date("2026-01-15")})
MERGE (g)-[:WROTE]->(rev2) MERGE (rev2)-[:ABOUT_LISTING]->(l);

MATCH (g:User {id:"U6"}),(l:Listing {id:"L3"})
CREATE (rev3:Review {id:"REV3", rating:5, comment:"Vista incrível.", createdAt: date("2026-01-24")})
MERGE (g)-[:WROTE]->(rev3) MERGE (rev3)-[:ABOUT_LISTING]->(l);

MATCH (g:User {id:"U4"}),(l:Listing {id:"L4"})
CREATE (rev4:Review {id:"REV4", rating:4, comment:"Ótima localização.", createdAt: date("2026-02-10")})
MERGE (g)-[:WROTE]->(rev4) MERGE (rev4)-[:ABOUT_LISTING]->(l);

MATCH (g:User {id:"U5"}),(l:Listing {id:"L1"})
CREATE (rev5:Review {id:"REV5", rating:3, comment:"Ok, mas poderia ser mais silencioso.", createdAt: date("2026-01-14")})
MERGE (g)-[:WROTE]->(rev5) MERGE (rev5)-[:ABOUT_LISTING]->(l);

MATCH (g:User {id:"U6"}),(l:Listing {id:"L3"})
CREATE (rev6:Review {id:"REV6", rating:4, comment:"Muito bom.", createdAt: date("2026-01-25")})
MERGE (g)-[:WROTE]->(rev6) MERGE (rev6)-[:ABOUT_LISTING]->(l);
