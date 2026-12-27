const PRICES = { songpyeon: 5000, injeolmi: 4000 };

function total(item, qty) {
  const count = Number.parseInt(qty, 10) || 1;
  return PRICES[item] * count;
}

module.exports = { total };
