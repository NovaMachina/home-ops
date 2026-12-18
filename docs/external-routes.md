# External route audit

Routes attached to the `external` Gateway (public via Cloudflare tunnel). Anything not listed here should use `internal` only.

| App | Hostname | Reason it is public |
|---|---|---|
| flux webhook | `flux-webhook.<domain>` | GitHub must reach `/hook/` to trigger reconcile. Path-restricted to `/hook/`. |
| home-assistant | `hass.<domain>` | Companion app / remote access. |
| jellyfin | `jellyfin.<domain>` | Remote streaming for family. |
| jellyseerr | `jellyseerr.<domain>`, `requests.<domain>` | Media requests from users outside the LAN. |
| keycloak | `sso.<domain>` | SSO login for the other public apps. Admin (`sso-admin`) is internal only. |
| forgejo | `forgejo.<domain>` | Remote git access. |
| garage | `s3.<domain>` | S3 endpoint for off-site clients (see #842). |
| immich | `immich.<domain>` | Phone photo backup away from home. |

Moved to internal-only: **frigate** (camera NVR, no need for public access).

Reasons above are the assumed rationale; remove an entry's `external` parentRef if it no longer applies.
