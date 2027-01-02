-- Applied in Supabase on 2027-01-02. Schema backup only. Stops and addresses remain in the private database.
CREATE TABLE public.sev_delivery_campaign_routes (
  code text PRIMARY KEY CHECK (length(code) BETWEEN 1 AND 40),
  campaign_name text NOT NULL,
  route_number integer NOT NULL CHECK (route_number BETWEEN 1 AND 100),
  title text NOT NULL,
  postal_code text NOT NULL CHECK (postal_code ~ '^[0-9]{5}$'),
  first_street text NOT NULL,
  last_street text NOT NULL,
  direct_route_m integer NOT NULL CHECK (direct_route_m >= 0),
  target_count integer NOT NULL DEFAULT 100 CHECK (target_count>0),
  reserve_count integer NOT NULL DEFAULT 10 CHECK (reserve_count>=0),
  created_at timestamptz NOT NULL DEFAULT now(),
  UNIQUE(campaign_name,route_number)
);
CREATE TABLE public.sev_delivery_campaign_stops (
  route_code text NOT NULL REFERENCES public.sev_delivery_campaign_routes(code) ON DELETE RESTRICT,
  address_id bigint NOT NULL REFERENCES public.sev_delivery_addresses(id) ON DELETE RESTRICT,
  stop_order integer NOT NULL CHECK (stop_order>0),
  is_reserve boolean NOT NULL DEFAULT false,
  PRIMARY KEY(route_code,stop_order),
  UNIQUE(route_code,address_id)
);
ALTER TABLE public.sev_delivery_campaign_routes ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.sev_delivery_campaign_stops ENABLE ROW LEVEL SECURITY;
REVOKE ALL ON public.sev_delivery_campaign_routes,public.sev_delivery_campaign_stops FROM PUBLIC,anon,authenticated;
GRANT SELECT ON public.sev_delivery_campaign_routes,public.sev_delivery_campaign_stops TO authenticated;
CREATE POLICY sev_campaign_route_member_read ON public.sev_delivery_campaign_routes FOR SELECT TO authenticated
 USING (EXISTS (SELECT 1 FROM public.sev_members m WHERE m.user_id=(SELECT auth.uid())));
CREATE POLICY sev_campaign_stop_member_read ON public.sev_delivery_campaign_stops FOR SELECT TO authenticated
 USING (EXISTS (SELECT 1 FROM public.sev_members m WHERE m.user_id=(SELECT auth.uid())));
CREATE INDEX sev_delivery_campaign_stops_address_idx ON public.sev_delivery_campaign_stops(address_id);
