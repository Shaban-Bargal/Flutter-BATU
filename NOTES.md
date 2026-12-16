# FreshCart Flutter — Ocean design, web-parity catalogue, cleaned structure

Drop-in over the project root, keeping relative paths under `lib/` and `test/`.
This supersedes `freshcart-ocean-db-images-3f8c1a.zip`.

## 1. Aligned with the GreenCart web store

Read from the live site and `github.com/Shaban-Bargal/e-commerce-website`
(`client/src/assets/assets.js`, `ProductCard.jsx`, `ProductCategory.jsx`,
`.env`):

- **Same categories, same order, same labels.** One table,
  `lib/data/store_categories.dart`, now drives everything: Vegetables →
  "Organic veggies", Fruits → "Fresh Fruits", Drinks → "Cold Drinks",
  Instant → "Instant Food", Dairy → "Dairy Products", Bakery → "Bakery &
  Breads", Grains → "Grains & Cereals". That settles the Spices question: the
  web store has no Spices category either.
- **Two new category screens**: Dairy and Instant. Seven routes now
  (`/fruits`, `/vegetables`, `/drinks`, `/instant`, `/dairy`, `/bakery`,
  `/grains`). `/spices` is gone; `spices_screen.dart` became
  `grains_screen.dart` with class `GrainsScreen`.
- **Same price presentation.** The card shows the offer price with the list
  price struck through (`$110 ~~$120~~`), exactly as the web card does. The
  basket and the saved list use the offer price too, so the totals agree with
  the cards. `ProductModel.effectivePrice` is the single place that decides.
- **Same currency.** The web store's `VITE_CURRENCY` is `$` and it renders
  `$`, so the app keeps `$`. Nothing to change.
- **Same products.** Both read the same backend endpoint; nothing is seeded.

## 2. Structure cleanup

- Deleted `lib/programing.code-workspace` (a C++ VS Code workspace file) and the
  three empty files `lib/utils/{colors,constants,methods}.dart`.
- `lib/logic/cubit/cubit/` is gone; the favourite cubit and state sit beside the
  other two.
- `lib/screens/All Products/` → `lib/screens/all_products/`,
  `lib/screens/favorite/Favorite_screen.dart` → `favorite_screen.dart`,
  `lib/screens/products_file/` → `lib/screens/categories/`.
- `lib/model.dart` → `lib/data/product_model.dart`, `lib/api_service.dart` →
  `lib/data/api_service.dart`. Every import updated.
- `test/widget_test.dart`: the default counter test (which failed) is replaced
  with three real tests on the model: API mapping, no-offer fallback, and the
  copy-on-add contract. `flutter test` passes.
- `favorite_cubit.dart` now imports `flutter_bloc` instead of the undeclared
  `bloc` package.
- `pubspec.yaml`: the 27 individual image entries and the eight `photo/`
  directories are removed. Nothing in `lib/` referenced them; the Ocean design
  reads every photo from the API. The image files themselves are untouched in
  the repo, so delete them whenever you like.
- `api_service.dart` no longer `print`s the error before throwing.

## 3. Basket bug fixed

`CartCubit.addToCart` used to put the catalogue's own `ProductModel` into the
basket and then mutate its `quantity`, so changing a quantity in the basket
changed the product in the home grid, the category screens and search results.
It now stores `product.copyWith(quantity: ...)` and every later quantity change
also copies (`decreaseQuantity`). `ProductModel.copyWith` is new, and a test
covers it.

## 4. Images

Unchanged rule: every photograph comes from the product database through the
API. The home rail, the category tiles and the category banners use each
category's own first product photo; a category with no photo falls back to the
brand gradient, never to a bundled asset.

## 5. Where the web store and this app still differ (deliberate)

- The web product card shows a **5-star rating with a hard-coded 4**. The
  database has no rating field, so the app shows none rather than invent stars.
- The web store has **product detail, cart, address, orders and a seller
  dashboard**; the Flutter app has the shopper screens it always had (login,
  register, home, all categories, seven category screens, basket, saved,
  profile). No new screens were invented.
- The web home has a best-seller row, promo banners, a newsletter and a footer.
  The Flutter home keeps its hero, category rail, popular grid and bottom nav.
- Web category tiles use bespoke category artwork from `client/src/assets`
  (outside the database); the Flutter tiles use real product photos instead,
  per the "database images only" rule.

## 6. Verified

- `flutter analyze`: no errors, no warnings. The only notices left are
  info-level: Flutter 3.50 deprecating `package:flutter/material.dart` in favour
  of `package:material_ui/material_ui.dart` (project-wide, pre-existing; the
  migration needs a dependency change and a separate pass).
- `flutter test`: 3/3 pass.
- `flutter build web --release` succeeds on the real `lib/main.dart`.
- Re-rendered at 390x844 against the live API and checked by eye: home (top and
  scrolled), all categories, fruits, dairy, instant, basket, saved.
