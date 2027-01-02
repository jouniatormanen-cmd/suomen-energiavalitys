-- Applied to SEV Supabase on 2027-01-02. Schema backup only; property data stays in the private database.
-- Private, source-backed property mapping, not a personal customer register.
CREATE TABLE public.sev_property_candidates (
 id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
 municipality text NOT NULL,
 neighbourhood text NOT NULL,
 property_type text NOT NULL DEFAULT 'Omakotitalo',
 living_area_m2 numeric(8,2) CHECK(living_area_m2>0),
 build_year integer CHECK(build_year BETWEEN 1700 AND 2100),
 source_kind text NOT NULL DEFAULT 'Julkinen myynti-ilmoitus',
 source_url text NOT NULL UNIQUE CHECK(source_url ~ '^https://'),
 source_checked_on date NOT NULL,
 technical_note text,
 review_status text NOT NULL DEFAULT 'new' CHECK(review_status IN ('new','reviewed','excluded')),
 created_at timestamptz NOT NULL DEFAULT now()
);
ALTER TABLE public.sev_property_candidates ENABLE ROW LEVEL SECURITY;
REVOKE ALL ON public.sev_property_candidates FROM PUBLIC, anon, authenticated;
GRANT SELECT ON public.sev_property_candidates TO authenticated;
GRANT UPDATE (review_status) ON public.sev_property_candidates TO authenticated;
CREATE POLICY sev_property_candidates_member_read ON public.sev_property_candidates FOR SELECT TO authenticated
 USING (EXISTS (SELECT 1 FROM public.sev_members m WHERE m.user_id=(SELECT auth.uid())));
CREATE POLICY sev_property_candidates_admin_review ON public.sev_property_candidates FOR UPDATE TO authenticated
 USING (EXISTS (SELECT 1 FROM public.sev_members m WHERE m.user_id=(SELECT auth.uid()) AND m.role='admin'))
 WITH CHECK (EXISTS (SELECT 1 FROM public.sev_members m WHERE m.user_id=(SELECT auth.uid()) AND m.role='admin'));
CREATE INDEX sev_property_candidates_municipality_idx ON public.sev_property_candidates(municipality,neighbourhood);
