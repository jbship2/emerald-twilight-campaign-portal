-- Pin the reference-only 5e.tools source record to the latest release audited for this integration.
update public.rules_sources
set version_label='v2.42.1 (released 2026-12-25)',
    source_url='https://github.com/5etools-mirror-3/5etools-src/releases/tag/v2.42.1',
    notes='Reference-only. Audited release v2.42.1. Use for navigation, research, and cross-checking. Do not ingest or redistribute non-SRD book-derived datasets or text. The MIT license applies to the software source, not automatically to every rules-data record.'
where source_key='5e-tools-reference';
