-- Applied to SEV Supabase project on 2027-01-02. Schema backup; do not re-run against an already migrated database.

CREATE TABLE public.sev_consumer_areas (
  id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  region text NOT NULL DEFAULT 'Etelä-Suomi',
  municipality text NOT NULL,
  name text NOT NULL,
  source_url text NOT NULL,
  source_checked_on date NOT NULL,
  campaign_status text NOT NULL DEFAULT 'planned' CHECK (campaign_status IN ('planned','active','done')),
  estimated_homes integer CHECK (estimated_homes IS NULL OR estimated_homes >= 0),
  estimate_source text,
  CHECK (estimated_homes IS NULL OR nullif(btrim(estimate_source),'') IS NOT NULL),
  UNIQUE (municipality,name)
);
CREATE TABLE public.sev_consumer_leads (
  id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  owner_id uuid NOT NULL DEFAULT auth.uid() REFERENCES auth.users(id) ON DELETE CASCADE,
  area_id uuid NOT NULL REFERENCES public.sev_consumer_areas(id) ON DELETE RESTRICT,
  name text NOT NULL CHECK (char_length(btrim(name)) BETWEEN 2 AND 160),
  phone text CHECK (char_length(phone) <= 80),
  email text CHECK (char_length(email) <= 200),
  postcode text CHECK (postcode IS NULL OR postcode ~ '^[0-9]{5}$'),
  property_type text NOT NULL CHECK (property_type IN ('detached','holiday','other')),
  interest text NOT NULL CHECK (interest IN ('solar','battery','both','other','unknown')),
  source text NOT NULL CHECK (source IN ('inquiry','campaign_reply','conversation','referral_optin','existing_customer')),
  source_detail text CHECK (char_length(source_detail) <= 500),
  electronic_consent boolean NOT NULL DEFAULT false,
  consent_evidence text CHECK (char_length(consent_evidence) <= 500),
  consent_at timestamptz,
  no_marketing boolean NOT NULL DEFAULT false,
  stage text NOT NULL DEFAULT 'new' CHECK (stage IN ('new','contacted','offer','won','closed')),
  follow_up_on date,
  notes text CHECK (char_length(notes) <= 1500),
  created_at timestamptz NOT NULL DEFAULT now(),
  updated_at timestamptz NOT NULL DEFAULT now(),
  CHECK (nullif(btrim(phone),'') IS NOT NULL OR nullif(btrim(email),'') IS NOT NULL),
  CHECK (NOT electronic_consent OR (NOT no_marketing AND nullif(btrim(consent_evidence),'') IS NOT NULL AND consent_at IS NOT NULL))
);
CREATE INDEX sev_consumer_leads_owner_idx ON public.sev_consumer_leads(owner_id);
CREATE INDEX sev_consumer_leads_area_idx ON public.sev_consumer_leads(area_id);
ALTER TABLE public.sev_consumer_areas ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.sev_consumer_leads ENABLE ROW LEVEL SECURITY;
REVOKE ALL ON public.sev_consumer_areas,public.sev_consumer_leads FROM anon,PUBLIC,authenticated;
GRANT SELECT, INSERT, UPDATE ON public.sev_consumer_areas TO authenticated;
GRANT SELECT, INSERT, UPDATE, DELETE ON public.sev_consumer_leads TO authenticated;
CREATE POLICY sev_consumer_areas_member_read ON public.sev_consumer_areas FOR SELECT TO authenticated
 USING (EXISTS (SELECT 1 FROM public.sev_members m WHERE m.user_id=(SELECT auth.uid())));
CREATE POLICY sev_consumer_areas_admin_insert ON public.sev_consumer_areas FOR INSERT TO authenticated
 WITH CHECK (EXISTS (SELECT 1 FROM public.sev_members m WHERE m.user_id=(SELECT auth.uid()) AND m.role='admin'));
CREATE POLICY sev_consumer_areas_admin_update ON public.sev_consumer_areas FOR UPDATE TO authenticated
 USING (EXISTS (SELECT 1 FROM public.sev_members m WHERE m.user_id=(SELECT auth.uid()) AND m.role='admin'))
 WITH CHECK (EXISTS (SELECT 1 FROM public.sev_members m WHERE m.user_id=(SELECT auth.uid()) AND m.role='admin'));
CREATE POLICY sev_consumer_leads_read ON public.sev_consumer_leads FOR SELECT TO authenticated
 USING (EXISTS (SELECT 1 FROM public.sev_members m WHERE m.user_id=(SELECT auth.uid()) AND (owner_id=(SELECT auth.uid()) OR m.role='admin')));
CREATE POLICY sev_consumer_leads_insert ON public.sev_consumer_leads FOR INSERT TO authenticated
 WITH CHECK (owner_id=(SELECT auth.uid()) AND EXISTS (SELECT 1 FROM public.sev_members m WHERE m.user_id=(SELECT auth.uid())));
CREATE POLICY sev_consumer_leads_update ON public.sev_consumer_leads FOR UPDATE TO authenticated
 USING (EXISTS (SELECT 1 FROM public.sev_members m WHERE m.user_id=(SELECT auth.uid()) AND (owner_id=(SELECT auth.uid()) OR m.role='admin')))
 WITH CHECK (EXISTS (SELECT 1 FROM public.sev_members m WHERE m.user_id=(SELECT auth.uid()) AND (owner_id=(SELECT auth.uid()) OR m.role='admin')));
CREATE POLICY sev_consumer_leads_delete ON public.sev_consumer_leads FOR DELETE TO authenticated
 USING (EXISTS (SELECT 1 FROM public.sev_members m WHERE m.user_id=(SELECT auth.uid()) AND (owner_id=(SELECT auth.uid()) OR m.role='admin')));
INSERT INTO public.sev_consumer_areas (municipality,name,source_url,source_checked_on)
 SELECT 'Porvoo',n,'https://www.porvoo.fi/app/uploads/2025/11/Selvitys-omakotitaloalueiden-taydennysrakentamisesta.pdf',DATE '2027-01-02'
 FROM unnest(ARRAY['Huhtinen','Peippola','Kevätkumpu','Hamari','Tolkkinen','Tarkkinen','Järnböle','Joonaanmäki','Eestinmäki','Lehtimäki']) n;
