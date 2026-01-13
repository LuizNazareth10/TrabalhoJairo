// =============================
// DB + CLEAN
// =============================
use airbnb;
db.users.drop();
db.listings.drop();
db.bookings.drop();
db.promotions.drop();
db.reviews.drop();

// =============================
// USERS
// =============================
db.users.insertMany([
  { _id:"U1", name:"LuizHost", roles:["host"], createdAt:new Date("2026-01-01") },
  { _id:"U2", name:"AugustoHost", roles:["host"], createdAt:new Date("2026-01-01") },
  { _id:"U3", name:"CarlaHost", roles:["host"], createdAt:new Date("2026-01-02") },
  { _id:"U4", name:"AnaGuest", roles:["guest"], createdAt:new Date("2026-01-02") },
  { _id:"U5", name:"BrunoGuest", roles:["guest"], createdAt:new Date("2026-01-03") },
  { _id:"U6", name:"DaviGuest", roles:["guest"], createdAt:new Date("2026-01-03") }
]);

// =============================
// LISTINGS (embed rooms) + GeoJSON
// =============================
db.listings.insertMany([
  {
    _id:"L1",
    hostId:"U1",
    title:"Studio moderno no Centro (JF)",
    type:"apto",
    city:{name:"Juiz de Fora", state:"MG"},
    neighborhood:"Centro",
    location:{ type:"Point", coordinates:[-43.3507, -21.7603] }, // [lon, lat]
    basePrice:150,
    maxGuests:2,
    amenities:["wifi","cozinha"],
    rooms:[
      { roomId:"R1", name:"Studio inteiro", price:150, capacity:2 },
      { roomId:"R2", name:"Sofá-cama extra", price:60, capacity:1 }
    ],
    appliedPromotions:["P1"]
  },
  {
    _id:"L2",
    hostId:"U2",
    title:"Quarto confortável em São Mateus (JF)",
    type:"casa",
    city:{name:"Juiz de Fora", state:"MG"},
    neighborhood:"São Mateus",
    location:{ type:"Point", coordinates:[-43.3600, -21.7700] },
    basePrice:120,
    maxGuests:2,
    amenities:["wifi","garagem","pet-friendly"],
    rooms:[
      { roomId:"R3", name:"Quarto privativo", price:120, capacity:2 }
    ],
    appliedPromotions:[]
  },
  {
    _id:"L3",
    hostId:"U3",
    title:"Apto vista mar em Copacabana (RJ)",
    type:"apto",
    city:{name:"Rio de Janeiro", state:"RJ"},
    neighborhood:"Copacabana",
    location:{ type:"Point", coordinates:[-43.1822, -22.9711] },
    basePrice:380,
    maxGuests:4,
    amenities:["wifi","ar-condicionado","piscina"],
    rooms:[
      { roomId:"R4", name:"Apto inteiro", price:380, capacity:4 },
      { roomId:"R5", name:"Quarto extra", price:120, capacity:2 }
    ],
    appliedPromotions:["P2"]
  },
  {
    _id:"L4",
    hostId:"U3",
    title:"Loft em Botafogo perto do metrô (RJ)",
    type:"loft",
    city:{name:"Rio de Janeiro", state:"RJ"},
    neighborhood:"Botafogo",
    location:{ type:"Point", coordinates:[-43.1830, -22.9519] },
    basePrice:300,
    maxGuests:3,
    amenities:["wifi","ar-condicionado"],
    rooms:[
      { roomId:"R6", name:"Loft inteiro", price:300, capacity:3 }
    ],
    appliedPromotions:[]
  }
]);

// Índices (geo + texto)
db.listings.createIndex({ location:"2dsphere" });
db.listings.createIndex({ title:"text", neighborhood:"text", "city.name":"text" });

// =============================
// PROMOTIONS
// =============================
db.promotions.insertMany([
  { _id:"P1", title:"10% OFF Centro JF (Jan)", discountPct:10,
    scope:{ city:"Juiz de Fora", neighborhood:"Centro" },
    startDate:new Date("2026-01-01"), endDate:new Date("2026-01-31"),
    rules:{ type:"all-days" }
  },
  { _id:"P2", title:"15% OFF Copa (fim de semana)", discountPct:15,
    scope:{ city:"Rio de Janeiro", neighborhood:"Copacabana" },
    startDate:new Date("2026-01-01"), endDate:new Date("2026-03-31"),
    rules:{ type:"weekend-only" }
  },
  { _id:"P3", title:"20% OFF Rio (baixa temporada)", discountPct:20,
    scope:{ city:"Rio de Janeiro" },
    startDate:new Date("2026-02-01"), endDate:new Date("2026-02-28"),
    rules:{ type:"all-days" }
  }
]);

// =============================
// BOOKINGS
// =============================
db.bookings.insertMany([
  { _id:"B1", userId:"U4", listingId:"L1", roomId:"R1",
    checkIn:new Date("2026-01-10"), checkOut:new Date("2026-01-12"),
    guests:2, totalPrice:270, createdAt:new Date("2026-01-05T10:00:00Z") },

  { _id:"B2", userId:"U5", listingId:"L2", roomId:"R3",
    checkIn:new Date("2026-01-11"), checkOut:new Date("2026-01-14"),
    guests:2, totalPrice:360, createdAt:new Date("2026-01-06T12:00:00Z") },

  { _id:"B3", userId:"U6", listingId:"L3", roomId:"R4",
    checkIn:new Date("2026-01-20"), checkOut:new Date("2026-01-23"),
    guests:3, totalPrice:1140, createdAt:new Date("2026-01-07T09:00:00Z") },

  { _id:"B4", userId:"U4", listingId:"L4", roomId:"R6",
    checkIn:new Date("2026-02-05"), checkOut:new Date("2026-02-08"),
    guests:2, totalPrice:720, createdAt:new Date("2026-01-20T15:00:00Z") },

  { _id:"B5", userId:"U5", listingId:"L1", roomId:"R2",
    checkIn:new Date("2026-01-25"), checkOut:new Date("2026-01-26"),
    guests:1, totalPrice:60, createdAt:new Date("2026-01-22T08:00:00Z") },

  { _id:"B6", userId:"U6", listingId:"L3", roomId:"R5",
    checkIn:new Date("2026-01-21"), checkOut:new Date("2026-01-22"),
    guests:2, totalPrice:120, createdAt:new Date("2026-01-10T11:00:00Z") },

  { _id:"B7", userId:"U4", listingId:"L2", roomId:"R3",
    checkIn:new Date("2026-02-15"), checkOut:new Date("2026-02-18"),
    guests:2, totalPrice:288, createdAt:new Date("2026-02-01T10:30:00Z") },

  { _id:"B8", userId:"U5", listingId:"L1", roomId:"R1",
    checkIn:new Date("2026-01-12"), checkOut:new Date("2026-01-13"),
    guests:2, totalPrice:135, createdAt:new Date("2026-01-08T14:00:00Z") }
]);

db.bookings.createIndex({ listingId:1, roomId:1, checkIn:1, checkOut:1 });

// =============================
// REVIEWS
// =============================
db.reviews.insertMany([
  { _id:"REV1", userId:"U4", listingId:"L1", rating:5, comment:"Excelente localização!", createdAt:new Date("2026-01-13") },
  { _id:"REV2", userId:"U5", listingId:"L2", rating:4, comment:"Bom custo-benefício.", createdAt:new Date("2026-01-15") },
  { _id:"REV3", userId:"U6", listingId:"L3", rating:5, comment:"Vista incrível.", createdAt:new Date("2026-01-24") },
  { _id:"REV4", userId:"U4", listingId:"L4", rating:4, comment:"Ótima localização.", createdAt:new Date("2026-02-10") },
  { _id:"REV5", userId:"U5", listingId:"L1", rating:3, comment:"Ok, mas poderia ser mais silencioso.", createdAt:new Date("2026-01-14") },
  { _id:"REV6", userId:"U6", listingId:"L3", rating:4, comment:"Muito bom.", createdAt:new Date("2026-01-25") }
]);
