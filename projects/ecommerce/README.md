# POORIA Supply — storefront and order desk

A small shop: catalogue with categories, session-backed cart, server-side
pricing, discount codes, stock reservation at checkout, customer order history
and a staff order desk.

| | |
|---|---|
| Port | `8084` |
| Tests | `por test projects/ecommerce/tests` — 11 scenarios |

## Quick start

```bash
por run projects/ecommerce/src/main.pooria
open http://localhost:8084/
```

| Account | Scopes |
|---|---|
| `customer@example.com` / `PooriaDemo2026` | `shop:buy` |
| `admin@example.com` / `PooriaDemo2026` | `shop:buy shop:admin` |

Demo catalogue: bytecode mug (£12), compiler tee (£24), printed spec (£38),
sticker pack (£5). Discount codes: `POORIA10` (10%), `SHIPFREE` (5%).

## Rules the code enforces

* Money is integer pence everywhere; formatting happens at the edge.
* Prices are read from the product record at checkout, so a tampered form
  cannot change what a customer pays.
* Adding more than the available stock is refused with a message.
* Checkout validates every line first, then decrements stock, then writes the
  order; it refuses if any shelf is short and leaves the cart intact for a
  retry.
* Only `shop:admin` can reach the order desk or change an order's status.

## Tests

Catalogue rendering, session requirement, cart totals, stock guard, discount
arithmetic (£24 → £21.60), checkout effects (stock, cart, order, stored total),
empty-cart refusal, oversell protection, scope denial, status change and the
"server-side pricing" assertion.

## Known limitations

* No payment provider: checkout places an order and stops there.
* Stock reservation is not atomic across processes. POORIA 0.1 loses records
  written after a DB transaction (see `docs/GAP-AUDIT.md`), so the sequence is
  explicit rather than transactional; a crash between steps can reserve stock
  without an order. The README would rather say that than pretend.
* One currency, no tax rules, no shipping cost model.
