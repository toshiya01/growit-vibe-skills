const PRICES = { songpyeon: 5000, injeolmi: 4000 };

function total(item, qty) {
  return PRICES[item];
}

module.exports = { total };
