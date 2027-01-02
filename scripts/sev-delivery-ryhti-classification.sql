-- Applied in Supabase on 2027-01-02. Schema backup only. Classifications remain in the private database.
ALTER TABLE public.sev_delivery_addresses
 ADD COLUMN ryhti_one_dwelling boolean,
 ADD COLUMN ryhti_classified_on date;
CREATE INDEX sev_delivery_ryhti_one_dwelling_idx ON public.sev_delivery_addresses (ryhti_one_dwelling) WHERE ryhti_one_dwelling IS TRUE;
