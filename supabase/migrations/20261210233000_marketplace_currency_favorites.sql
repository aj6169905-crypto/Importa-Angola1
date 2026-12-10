-- IMPORTA ANGOLA: structured supplier pricing and user favourites.
-- Additive migration: preserves legacy price_text/currency values and existing rows.

ALTER TABLE public.supplier_products
  ADD COLUMN IF NOT EXISTS price_amount numeric(18,4),
  ADD COLUMN IF NOT EXISTS price_updated_at timestamptz;

ALTER TABLE public.supplier_products
  DROP CONSTRAINT IF EXISTS supplier_products_price_amount_nonnegative;
ALTER TABLE public.supplier_products
  ADD CONSTRAINT supplier_products_price_amount_nonnegative
  CHECK (price_amount IS NULL OR price_amount >= 0);

CREATE TABLE IF NOT EXISTS public.user_favorites (
  id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  user_id uuid NOT NULL REFERENCES auth.users(id) ON DELETE CASCADE,
  supplier_id uuid REFERENCES public.suppliers(id) ON DELETE CASCADE,
  supplier_product_id uuid REFERENCES public.supplier_products(id) ON DELETE CASCADE,
  academy_product_id uuid REFERENCES public.academy_products(id) ON DELETE CASCADE,
  created_at timestamptz NOT NULL DEFAULT now(),
  CONSTRAINT user_favorites_exactly_one_target CHECK (
    num_nonnulls(supplier_id, supplier_product_id, academy_product_id) = 1
  )
);

CREATE UNIQUE INDEX IF NOT EXISTS user_favorites_supplier_unique
  ON public.user_favorites(user_id, supplier_id) WHERE supplier_id IS NOT NULL;
CREATE UNIQUE INDEX IF NOT EXISTS user_favorites_supplier_product_unique
  ON public.user_favorites(user_id, supplier_product_id) WHERE supplier_product_id IS NOT NULL;
CREATE UNIQUE INDEX IF NOT EXISTS user_favorites_academy_product_unique
  ON public.user_favorites(user_id, academy_product_id) WHERE academy_product_id IS NOT NULL;
CREATE INDEX IF NOT EXISTS user_favorites_user_created_idx
  ON public.user_favorites(user_id, created_at DESC);

ALTER TABLE public.user_favorites ENABLE ROW LEVEL SECURITY;

DROP POLICY IF EXISTS "Users read own favorites" ON public.user_favorites;
CREATE POLICY "Users read own favorites"
  ON public.user_favorites FOR SELECT TO authenticated
  USING (user_id = (SELECT auth.uid()));

DROP POLICY IF EXISTS "Users add own favorites" ON public.user_favorites;
CREATE POLICY "Users add own favorites"
  ON public.user_favorites FOR INSERT TO authenticated
  WITH CHECK (
    user_id = (SELECT auth.uid())
    AND (
      (supplier_id IS NOT NULL AND EXISTS (
        SELECT 1 FROM public.suppliers s
        WHERE s.id = supplier_id AND s.is_active = true
          AND s.is_verified = true AND s.approval_status = 'approved'
      ))
      OR
      (supplier_product_id IS NOT NULL AND EXISTS (
        SELECT 1 FROM public.supplier_products p
        JOIN public.suppliers s ON s.id = p.supplier_id
        WHERE p.id = supplier_product_id AND p.is_active = true
          AND p.approval_status = 'approved' AND s.is_active = true
          AND s.is_verified = true AND s.approval_status = 'approved'
      ))
      OR
      (academy_product_id IS NOT NULL AND EXISTS (
        SELECT 1 FROM public.academy_products a
        WHERE a.id = academy_product_id AND a.status = 'published'
      ))
    )
  );

DROP POLICY IF EXISTS "Users remove own favorites" ON public.user_favorites;
CREATE POLICY "Users remove own favorites"
  ON public.user_favorites FOR DELETE TO authenticated
  USING (user_id = (SELECT auth.uid()));

REVOKE ALL ON TABLE public.user_favorites FROM anon, public;
GRANT SELECT, INSERT, DELETE ON TABLE public.user_favorites TO authenticated;

COMMENT ON TABLE public.user_favorites IS
  'User-owned bookmarks for approved suppliers, supplier products and published Academy products.';
COMMENT ON COLUMN public.supplier_products.price_amount IS
  'Numeric supplier price in the ISO 4217 currency stored in supplier_products.currency; NULL when price is quote-only.';
