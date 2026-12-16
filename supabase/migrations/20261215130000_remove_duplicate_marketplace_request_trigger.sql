-- Remove the temporary duplicate trigger. The pre-existing marketplace_request_enqueue trigger
-- already routes Marketplace import requests into the automation event inbox and review cases.
drop trigger if exists trg_marketplace_import_request_queue on public.marketplace_import_requests;
drop function if exists public.enqueue_marketplace_import_request();
