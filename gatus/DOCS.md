# Home Assistant App: Gatus

## Installation

1. Navigate in your Home Assistant front-end to **Settings** -> **Apps** -> **Install app**.
2. Add the repository `https://github.com/mreditor97/homeassistant-apps` from the menu in the top right, if you
   haven't already.
3. Find the "Gatus" app and click it.
4. Click on the "INSTALL" button.

## How to use

1. Add the services to check under **Endpoints** on the app's **Configuration** tab, or in the Gatus files (below).
2. Start the app.
3. Turn on **Show in sidebar** on the app page, and open **Gatus** from the sidebar.

## Configuration

Simple checks and the dashboard texts are set on the app's **Configuration** tab. Anything more (other kinds of check,
other alert services, maintenance windows and so on) goes in Gatus's own files. Both can be used together.

```yaml
endpoints:
  - name: Router # Name shown on the dashboard
    url: http://192.168.1.1 # https://..., http://... or tcp://host:port
    group: Network # Group shown on the dashboard (optional)
    interval: 30s # How often to check, default 60s (optional)
    conditions: "[STATUS] == 200 && [RESPONSE_TIME] < 500" # (optional, see below)
    alert: true # Fire a gatus_alert event in Home Assistant (optional)
homeassistant_alerts: true # Let endpoints alert Home Assistant
ui:
  title: Gatus # Browser tab title (optional)
  header: Gatus # Text at the top of the dashboard (optional)
  dashboard_heading: Health Dashboard # (optional)
  dashboard_subheading: Monitor the health of your endpoints # (optional)
log_level: INFO # DEBUG, INFO, WARN, ERROR or FATAL
```

`conditions` are [Gatus conditions][gatus-conditions] joined with `&&`. Left empty, an `http(s)` URL has to answer
`200` and any other URL has to connect.

A `$` in an option is kept as it is.

### Alerts in Home Assistant

With `homeassistant_alerts` on, an endpoint with `alert: true` fires a `gatus_alert` event in Home Assistant when it
goes down (after 3 failed checks in a row) and when it comes back. The app sends it through the Supervisor, so no
token is needed. Use it in an automation:

```yaml
triggers:
  - trigger: event
    event_type: gatus_alert
actions:
  - action: notify.notify
    data:
      title: "Gatus: {{ trigger.event.data.event_data.endpoint }}"
      message: "{{ trigger.event.data.event_data.status }}"
```

In the Gatus files, add `alerts: [{type: homeassistant, send-on-resolved: true}]` to an endpoint for the same.

### Gatus files

The Gatus files are in the app's configuration folder. Reach it with the Samba share, Studio Code Server or File editor
app, in the `app_configs` folder (`addon_configs` on Home Assistant versions from before the add-on to app rename), in
the folder ending in `_gatus`. Inside the app it is `/config`.

Every `*.yaml` and `*.yml` file in the folder, and in folders inside it, is read and merged, so you can split endpoints
over several files. Gatus checks for changes every 30 seconds and applies them without a restart. If a change is
invalid, the log says why and Gatus keeps running with the last configuration that worked. See the
[Gatus documentation][gatus-config] for every option.

On the first start the app writes an example `config.yaml` that checks Home Assistant itself:

```yaml
endpoints:
  - name: Home Assistant
    group: Home Assistant
    url: http://homeassistant:8123/manifest.json
    interval: 1m
    conditions:
      - "[STATUS] == 200"
      - "[RESPONSE_TIME] < 1000"
    alerts:
      - type: homeassistant
        send-on-resolved: true
```

It is only written when the folder has no YAML files of yours, so your changes are never overwritten. To get it back,
remove every `*.yaml` and `*.yml` file in the folder, including in folders inside it.

If your Home Assistant serves HTTPS itself (an `ssl_certificate` in its `http` configuration), change the example's
URL to `https://homeassistant:8123/manifest.json` and add `client: { insecure: true }` to it, as the certificate
won't be for the name `homeassistant`.

The app writes `app-options.yaml` in the folder on every start, from the Configuration tab. Don't edit it: change the
options instead. A setting can only be in one place, so leave these out of your files, or Gatus refuses the
configuration:

- `storage`: the app keeps results in SQLite at `/data/gatus.db`, which is kept across restarts and app updates and
  included in backups.
- `skip-invalid-config-update`: the app turns it on, so an invalid edit doesn't stop Gatus.
- `alerting.homeassistant`, while `homeassistant_alerts` is on.
- Any `ui` setting you set on the Configuration tab.
- `web`: the app has Gatus listen on `127.0.0.1:8081`, where only the sidebar panel and the status page port reach it.
- `security`: see [Status page on its own port](#status-page-on-its-own-port).

The Home Assistant `/ssl` folder is mounted read-only at `/ssl`, for example for an endpoint's client certificate.

### Secrets

In the Gatus files, `${NAME}` is replaced with an environment variable, not with Home Assistant's `secrets.yaml`.
Write a literal `$` as `$$`.

## Sidebar panel

The dashboard opens from the sidebar through Home Assistant Ingress, so it uses your Home Assistant login and nothing
else. The status page login below doesn't apply to it.

The badge links on an endpoint's page point to the sidebar panel's address, so they only work for someone logged in to
Home Assistant. For badges to embed elsewhere, use the status page on its own port (below).

If the panel shows that it couldn't start, the app log says why. Gatus keeps monitoring and alerting meanwhile.

## Status page on its own port

To open the status page outside Home Assistant, for example on a wall display or for a public status page, set a host
port for `8080/tcp` under **Network** on the app's **Configuration** tab. It is then at
`http://<home assistant>:<port>`.

Choose its login under **Status page login** (`auth`):

- `none`: no login. The log warns about it. Only for a port that isn't reachable from outside your network.
- `basic`: a username and password, asked for by the browser.
- `oidc`: sign in with an OpenID Connect provider, such as Authentik, Authelia, Keycloak, Pocket ID or Google.

With any login, some addresses stay public, as with Gatus's own login:

- the health check (`/health`) and Gatus's metrics (`/metrics`, only if you turn on `metrics` in your Gatus files),
  for `GET` only;
- the badges and charts made for embedding, for `GET` only;
- results pushed to [external endpoints][gatus-external] (`POST /api/v1/endpoints/<key>/external`), which Gatus checks
  against the endpoint's own token.

Everything else, including the dashboard and its data, needs the login. If the login options are incomplete,
the port answers `503` and the log says what is missing; it never serves the status page without the login.

Set the login here rather than in Gatus's own `security` options. Those would apply to the sidebar panel too, so leave
`security` out of your Gatus files.

For anything reachable from the internet, put a reverse proxy with HTTPS in front of the port (for example the NGINX
Proxy Manager app, or Authentik's own). Basic login sends the password with every request, so only use it over HTTPS.

### Basic login

```yaml
auth:
  method: basic
  username: sam
  password: a long password
```

### OIDC login, for example with Authentik

```yaml
auth:
  method: oidc
  issuer_url: https://authentik.example.com/application/o/gatus/
  client_id: <client ID>
  client_secret: <client secret>
  external_url: https://status.example.com # Where people open the status page
  allowed_groups: Gatus users # Optional: only these groups, separated by commas
  allowed_email_domains: example.com # Optional: only these email domains, separated by commas
  scope: openid email profile offline_access # Optional, this is the default
```

In Authentik:

1. Create an OAuth2/OpenID Connect provider, as a confidential client.
2. Add `external_url` followed by `/oauth2/callback` to its **Redirect URIs**, for example
   `https://status.example.com/oauth2/callback`.
3. Create an application that uses the provider. `issuer_url` is
   `https://<authentik>/application/o/<application slug>/`, including the `/` at the end.
4. Make sure the provider's **Scopes** include `offline_access`, next to `openid`, `email` and `profile`. Without it
   Authentik gives no refresh token, and people have to sign in again whenever the access token expires.
5. Copy the provider's client ID and client secret into the app options.

Other providers work the same way: create a confidential OIDC client with that redirect URI, and use its issuer URL.

`external_url` has to be the address people open the status page at, because the provider sends them back there after
they sign in. With `https://` the sign-in cookie is only sent over HTTPS. `allowed_groups` needs the provider to send
a `groups` claim. Authentik includes group membership in its `profile` scope.

The app signs people in with [oauth2-proxy][oauth2-proxy], which nginx asks about every request. Every minute it renews
the session with the provider's refresh token, so a disabled account or an ended session in the provider usually stops
working within about a minute. A session lasts at most 7 days, and survives app restarts. To sign out, open
`/oauth2/sign_out`.

If the provider refuses the sign-in with an invalid scope error, it doesn't support `offline_access` (Google, for
example). Set `scope` without it; people then sign in again when the provider's access token expires.

The provider has to use a certificate that is trusted publicly, such as one from Let's Encrypt. Providers with a
self-signed or private certificate aren't supported.

## Support

Report problems in the [issue tracker][issue] on GitHub.

[gatus-config]: https://github.com/TwiN/gatus#configuration
[gatus-conditions]: https://github.com/TwiN/gatus#conditions
[gatus-external]: https://github.com/TwiN/gatus#external-endpoints
[issue]: https://github.com/mreditor97/app-gatus/issues
[oauth2-proxy]: https://oauth2-proxy.github.io/oauth2-proxy/
