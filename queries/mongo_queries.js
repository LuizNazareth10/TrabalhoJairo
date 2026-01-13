// QM1) Listings mais próximos (geoNear)
db.listings.aggregate([
  {
    $geoNear: {
      near: { type:"Point", coordinates:[-43.3510, -21.7600] },
      distanceField: "dist_m",
      spherical: true,
      limit: 3
    }
  },
  { $project: { title:1, neighborhood:1, "city.name":1, dist_m:1 } }
]);

// QM2) Busca textual
db.listings.find(
  { $text: { $search: "Copacabana \"vista mar\"" } },
  { score: { $meta:"textScore" }, title:1, neighborhood:1 }
).sort({ score: { $meta:"textScore" }});

// QM3) Filtrar rooms (capacidade >= 2 e preço <= 200) dentro de um listing
db.listings.aggregate([
  { $match: { _id:"L1" } },
  { $project: {
      title:1,
      rooms: {
        $filter: {
          input:"$rooms",
          as:"r",
          cond: { $and:[ { $gte:["$$r.capacity",2] }, { $lte:["$$r.price",200] } ] }
        }
      }
  }}
]);

// QM4) Checar conflito de reserva (overlap) para um roomId
const startD = new Date("2026-01-12");
const endD   = new Date("2026-01-13");
db.bookings.find({
  roomId: "R1",
  checkIn: { $lt: endD },
  checkOut:{ $gt: startD }
});

// QM5) Receita por host (lookup + group)
db.bookings.aggregate([
  { $lookup: { from:"listings", localField:"listingId", foreignField:"_id", as:"listing" } },
  { $unwind: "$listing" },
  { $group: { _id:"$listing.hostId", receita:{ $sum:"$totalPrice" }, reservas:{ $sum:1 } } },
  { $lookup: { from:"users", localField:"_id", foreignField:"_id", as:"host" } },
  { $unwind: "$host" },
  { $project: { hostId:"$_id", hostName:"$host.name", receita:1, reservas:1, _id:0 } },
  { $sort: { receita:-1 } }
]);

// QM6) Ranking por rating médio (mínimo 2 reviews)
db.reviews.aggregate([
  { $group: { _id:"$listingId", n:{ $sum:1 }, ratingAvg:{ $avg:"$rating" } } },
  { $match: { n: { $gte:2 } } },
  { $lookup: { from:"listings", localField:"_id", foreignField:"_id", as:"listing" } },
  { $unwind: "$listing" },
  { $project: { listingId:"$_id", title:"$listing.title", n:1, ratingAvg:{ $round:["$ratingAvg",2] }, _id:0 } },
  { $sort: { ratingAvg:-1, n:-1 } }
]);

// QM7) Aplicar promo por cidade (updateMany)
db.listings.updateMany(
  { "city.name":"Rio de Janeiro" },
  { $addToSet: { appliedPromotions: "P3" } }
);

// QM8) Calcular preço final estimado (basePrice + promo)
db.listings.aggregate([
  { $match: { _id:"L1" } },
  { $lookup: { from:"promotions", localField:"appliedPromotions", foreignField:"_id", as:"promos" } },
  { $project: {
      title:1,
      basePrice:1,
      descontoMax: { $ifNull:[ { $max:"$promos.discountPct" }, 0 ] }
  }},
  { $project: {
      title:1,
      basePrice:1,
      descontoMax:1,
      precoFinal: { $round:[ { $multiply:["$basePrice", { $subtract:[1, { $divide:["$descontoMax",100] }] }] }, 2 ] }
  }}
]);

// QM9) Preço médio por bairro
db.listings.aggregate([
  { $group: { _id:{ city:"$city.name", neighborhood:"$neighborhood" },
              n:{ $sum:1 }, precoMedio:{ $avg:"$basePrice" } } },
  { $project: { _id:0, city:"$_id.city", neighborhood:"$_id.neighborhood", n:1, precoMedio:{ $round:["$precoMedio",2] } } },
  { $sort: { precoMedio:-1 } }
]);

// QM10) Guests recorrentes (>= 2 reservas)
db.bookings.aggregate([
  { $group: { _id:"$userId", reservas:{ $sum:1 }, gasto:{ $sum:"$totalPrice" } } },
  { $match: { reservas: { $gte:2 } } },
  { $lookup: { from:"users", localField:"_id", foreignField:"_id", as:"user" } },
  { $unwind: "$user" },
  { $project: { userId:"$_id", name:"$user.name", reservas:1, gasto:1, _id:0 } },
  { $sort: { gasto:-1 } }
]);
