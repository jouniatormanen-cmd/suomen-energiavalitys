-- Applied in Supabase on 2027-01-02. Schema backup only; address rows are stored in the private database.
-- Private Porvoo flyer distribution addresses; no property-owner or resident details.
CREATE TABLE public.sev_delivery_addresses (
  id bigint GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
  postal_code text NOT NULL CHECK (postal_code ~ '^[0-9]{5}$'),
  street_name text NOT NULL CHECK (length(btrim(street_name)) BETWEEN 1 AND 160),
  address_number text NOT NULL CHECK (length(btrim(address_number)) BETWEEN 1 AND 24),
  address_label text GENERATED ALWAYS AS (street_name || ' ' || address_number) STORED,
  building_type text NOT NULL DEFAULT 'unknown' CHECK (building_type IN ('unknown','detached','other')),
  delivery_status text NOT NULL DEFAULT 'unreviewed' CHECK (delivery_status IN ('unreviewed','planned','delivered','blocked','excluded')),
  distributed_on date,
  updated_at timestamptz NOT NULL DEFAULT now(),
  CHECK ((delivery_status='delivered' AND distributed_on IS NOT NULL) OR (delivery_status<>'delivered' AND distributed_on IS NULL)),
  UNIQUE(postal_code,street_name,address_number)
);
CREATE INDEX sev_delivery_postal_street_idx ON public.sev_delivery_addresses(postal_code,street_name,id);
CREATE INDEX sev_delivery_status_idx ON public.sev_delivery_addresses(delivery_status);
ALTER TABLE public.sev_delivery_addresses ENABLE ROW LEVEL SECURITY;
REVOKE ALL ON public.sev_delivery_addresses FROM PUBLIC, anon, authenticated;
GRANT SELECT ON public.sev_delivery_addresses TO authenticated;
GRANT UPDATE (delivery_status,building_type,distributed_on,updated_at) ON public.sev_delivery_addresses TO authenticated;
CREATE POLICY sev_delivery_member_select ON public.sev_delivery_addresses FOR SELECT TO authenticated
 USING (EXISTS (SELECT 1 FROM public.sev_members m WHERE m.user_id=(SELECT auth.uid())));
CREATE POLICY sev_delivery_member_update ON public.sev_delivery_addresses FOR UPDATE TO authenticated
 USING (EXISTS (SELECT 1 FROM public.sev_members m WHERE m.user_id=(SELECT auth.uid())))
 WITH CHECK (EXISTS (SELECT 1 FROM public.sev_members m WHERE m.user_id=(SELECT auth.uid())));

ALTER TABLE public.sev_delivery_addresses ADD COLUMN building_type_source text CHECK (building_type_source IS NULL OR building_type_source ~ '^https://');